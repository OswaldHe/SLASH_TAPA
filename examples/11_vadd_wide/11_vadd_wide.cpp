// VRT host for the TAPA VecAdd kernel.
//
// V80/VRT port of vadd-host.cpp. The kernel's generated AXI4-Lite slave
// (rtl/VecAdd_control_s_axi.v) implements the HLS ap_ctrl_hs block-level control
// protocol, so this host drives it with that protocol instead of the raw
// COMMAND/STATUS contract used by 08_hbm_topk. The host:
//   * allocates a/b/c on the HBM channels the kernel's m_axi_a/b/c ports use
//   * fills and syncs the inputs to the device
//   * writes the buffer physical addresses and the 256-bit beat count into the
//     arg registers
//   * enables the ap_done interrupt (GIE + IER)
//   * pulses ap_start (control word bit 0) and waits for the ap_done interrupt
//     (ISR bit 0), then acknowledges it
//   * syncs c back and validates c[i] == 3*i
//
// ap_ctrl_hs handshake (AMD UG1399, "Block-Level Control Protocols"): writing
// ap_start=1 drops ap_idle and runs the kernel; on completion ap_ready/ap_done
// pulse and ap_idle returns high. With IER[0]=1 and GIE=1, ap_done also latches
// ISR[0] and raises the interrupt line (control word bit 9), which is what the
// host polls for completion here. The argument registers are driven raw rather
// than through Kernel::start()/wait() so the protocol stays explicit.

#include "vecadd_regs.hpp"
#include "vrt_ap_ctrl_hs.hpp"

#include <cstdint>
#include <cstdlib>
#include <exception>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <string>

#include <vrt/buffer.hpp>

namespace {

constexpr std::uint64_t kMinVrtBufferBytes = 4ull * 1024ull;
static_assert(kMinVrtBufferBytes % sizeof(float) == 0);
static_assert(vecadd_regs::kBytesPerBeat == 32);
static_assert(kMinVrtBufferBytes % vecadd_regs::kBytesPerBeat == 0);
constexpr std::uint64_t kMinVrtBufferBeats = kMinVrtBufferBytes / vecadd_regs::kBytesPerBeat;
constexpr std::uint64_t kDefaultLogicalFloats = 1024ull * 1024ull;
constexpr std::uint64_t kDefaultBeats = kDefaultLogicalFloats / vecadd_regs::kFloatsPerBeat;

// On a stall, syncs c back and counts how many outputs already hold the expected
// a[i]+b[i] == 3*i result, which localizes where in the data path the kernel
// froze: 0 correct => it never produced output (stuck reading a/b or in the
// adder); a partial prefix => the write master stalled mid-stream. (Index 0 is
// ambiguous since 3*0 equals the zero-initialized buffer, so it is ignored.)
void reportDataPathProgress(vrt::Buffer<float>& c, std::uint64_t activeFloats) {
    c.sync(vrt::SyncType::DEVICE_TO_HOST);
    std::uint64_t correct = 0;
    std::uint64_t firstBad = activeFloats;
    for (std::uint64_t i = 1; i < activeFloats; ++i) {
        if (static_cast<std::uint64_t>(c[i]) == i * 3) {
            ++correct;
        } else if (firstBad == activeFloats) {
            firstBad = i;
        }
    }
    std::cerr << "  data-path progress: " << correct << "/"
              << (activeFloats > 0 ? activeFloats - 1 : 0)
              << " outputs already correct";
    if (firstBad != activeFloats) {
        std::cerr << ", first wrong/unwritten at index " << firstBad << " (c=" << c[firstBad]
                  << ", expected " << (firstBad * 3) << ")";
    }
    std::cerr << "\n";
}

int runVecAdd(const std::string& bdf, const std::string& vbinPath, std::uint64_t numBeats) {
    if (numBeats > std::numeric_limits<std::uint64_t>::max() / vecadd_regs::kFloatsPerBeat) {
        throw std::overflow_error("beat count is too large");
    }
    const std::uint64_t activeFloats = numBeats * vecadd_regs::kFloatsPerBeat;

    std::cout << "TAPA VecAdd hardware run\n";
    std::cout << "  device: " << bdf << "\n";
    std::cout << "  vbin:   " << vbinPath << "\n";
    std::cout << "  n:      " << numBeats << " beats (" << activeFloats << " floats)\n";

    vrt_ap_ctrl_hs::Invoker invoker(bdf, vbinPath, vecadd_regs::kKernelName);
    auto& device = invoker.device();

    // a and b feed the two read masters; c collects the write master. Each buffer
    // lives on the HBM channel its AXI port is bound to in config.cfg.
    // The RTL issues one AXI beat per loop iteration, and each beat is a
    // tapa::vec_t<float, 8> carried on a 256-bit HBM data bus.
    const std::uint64_t allocBeats = numBeats < kMinVrtBufferBeats ? kMinVrtBufferBeats : numBeats;
    const std::uint64_t allocFloats = allocBeats * vecadd_regs::kFloatsPerBeat;
    vrt::Buffer<float> a(device, allocFloats, vrt::MemoryRangeType::HBM, vecadd_regs::kHbmPortA);
    vrt::Buffer<float> b(device, allocFloats, vrt::MemoryRangeType::HBM, vecadd_regs::kHbmPortB);
    vrt::Buffer<float> c(device, allocFloats, vrt::MemoryRangeType::HBM, vecadd_regs::kHbmPortC);

    for (std::uint64_t i = 0; i < allocFloats; ++i) {
        const bool activeElement = i < activeFloats;
        a[i] = activeElement ? static_cast<float>(i) : 0.0f;
        b[i] = activeElement ? static_cast<float>(i) * 2.0f : 0.0f;
        c[i] = 0.0f;
    }
    a.sync(vrt::SyncType::HOST_TO_DEVICE);
    b.sync(vrt::SyncType::HOST_TO_DEVICE);
    c.sync(vrt::SyncType::HOST_TO_DEVICE);

    const std::uint64_t logicalBytes = numBeats * vecadd_regs::kBytesPerBeat;
    const std::uint64_t allocBytes = allocBeats * vecadd_regs::kBytesPerBeat;
    std::cout << "  inputs synced to device (" << logicalBytes << " logical bytes, "
              << allocBytes << " allocated bytes per buffer";
    if (allocBeats != numBeats) {
        std::cout << "; padded tail zeroed";
    }
    std::cout << ")\n";
    std::cout << std::hex << std::showbase;
    std::cout << "  buffers: a=" << a.getPhysAddr() << " b=" << b.getPhysAddr()
              << " c=" << c.getPhysAddr() << " (each spans " << allocBytes << " bytes)\n";
    std::cout << std::dec << std::noshowbase;

    const vrt_ap_ctrl_hs::InvokeResult invocation = invoker.invoke({
        vrt_ap_ctrl_hs::arg64("a", vecadd_regs::kArgALo, a.getPhysAddr()),
        vrt_ap_ctrl_hs::arg64("b", vecadd_regs::kArgBLo, b.getPhysAddr()),
        vrt_ap_ctrl_hs::arg64("c", vecadd_regs::kArgCLo, c.getPhysAddr()),
        vrt_ap_ctrl_hs::arg("n", vecadd_regs::kArgNLo, numBeats),
    });
    const vrt_ap_ctrl_hs::WaitResult& w = invocation.wait;
    if (!w.done) {
        std::cerr << "  observed: left idle=" << (w.sawActive ? "yes" : "no")
                  << ", ap_ready seen=" << (w.sawReady ? "yes" : "no") << "\n";
        if (!w.sawActive) {
            std::cerr << "  -> kernel never left idle: ap_start was not accepted "
                         "(AXI-Lite control path), not an HBM stall.\n";
        } else if (!w.sawReady) {
            std::cerr << "  -> launched but ap_ready never pulsed: stalled while consuming inputs "
                         "(m_axi_a / m_axi_b read from HBM never returned).\n";
        } else {
            std::cerr << "  -> inputs consumed but ap_done never fired: stalled draining outputs "
                         "(m_axi_c write to HBM, or the adder/FIFO, never finished).\n";
        }
        reportDataPathProgress(c, activeFloats);
        invoker.cleanup();
        return 1;
    }

    c.sync(vrt::SyncType::DEVICE_TO_HOST);

    std::uint64_t numErrors = 0;
    constexpr std::uint64_t kThreshold = 10;  // only report up to these errors
    for (std::uint64_t i = 0; i < activeFloats; ++i) {
        const std::uint64_t expected = i * 3;
        const auto actual = static_cast<std::uint64_t>(c[i]);
        if (actual != expected) {
            if (numErrors < kThreshold) {
                std::cerr << "  expected: " << expected << ", actual: " << actual << "\n";
            } else if (numErrors == kThreshold) {
                std::cerr << "  ...\n";
            }
            ++numErrors;
        }
    }

    invoker.cleanup();

    if (numErrors == 0) {
        std::cout << "PASS!\n";
        return 0;
    }
    if (numErrors > kThreshold) {
        std::cerr << " (+" << (numErrors - kThreshold) << " more errors)\n";
    }
    std::cerr << "FAIL!\n";
    return 1;
}

}  // namespace

int main(int argc, char* argv[]) {
    if (argc < 3 || argc > 4) {
        std::cerr << "Usage: " << argv[0] << " <BDF> <vbin> [num_256b_beats]\n";
        return 1;
    }
    try {
        const std::string bdf = argv[1];
        const std::string vbin = argv[2];
        const std::uint64_t numBeats =
            argc == 4 ? std::strtoull(argv[3], nullptr, 0) : kDefaultBeats;
        if (numBeats == 0) {
            std::cerr << "num_256b_beats must be positive\n";
            return 1;
        }
        return runVecAdd(bdf, vbin, numBeats);
    } catch (const std::exception& e) {
        std::cerr << "Exception: " << e.what() << "\n";
        return 1;
    }
}
