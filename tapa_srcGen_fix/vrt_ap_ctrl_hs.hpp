#pragma once

#include <chrono>
#include <cstdint>
#include <cstring>
#include <initializer_list>
#include <iostream>
#include <ios>
#include <ostream>
#include <stdexcept>
#include <string>
#include <thread>
#include <type_traits>
#include <utility>
#include <vector>

#include <vrt/device.hpp>
#include <vrt/kernel.hpp>

namespace vrt_ap_ctrl_hs {

namespace detail {

class StreamFlagsGuard {
  public:
    explicit StreamFlagsGuard(std::ostream& os) : os_(os), flags_(os.flags()) {}
    ~StreamFlagsGuard() { os_.flags(flags_); }

  private:
    std::ostream& os_;
    std::ios_base::fmtflags flags_;
};

inline std::ostream& streamOrDefault(std::ostream* os, std::ostream& fallback) {
    return os == nullptr ? fallback : *os;
}

inline std::uint64_t maskToBitWidth(std::uint64_t value, std::uint32_t bitWidth) {
    if (bitWidth == 0 || bitWidth > 64) {
        throw std::invalid_argument("AXI-Lite argument bit width must be in the range [1, 64]");
    }
    return bitWidth == 64 ? value : value & ((1ull << bitWidth) - 1);
}

inline std::uint32_t registerWordCount(std::uint32_t bitWidth) {
    if (bitWidth == 0 || bitWidth > 64) {
        throw std::invalid_argument("AXI-Lite argument bit width must be in the range [1, 64]");
    }
    return bitWidth <= 32 ? 1 : 2;
}

}  // namespace detail

inline constexpr std::uint32_t kApCtrl = 0x00;
inline constexpr std::uint32_t kGie = 0x04;
inline constexpr std::uint32_t kIer = 0x08;
inline constexpr std::uint32_t kIsr = 0x0c;

inline constexpr std::uint32_t kApStart = 1u << 0;
inline constexpr std::uint32_t kApDone = 1u << 1;
inline constexpr std::uint32_t kApIdle = 1u << 2;
inline constexpr std::uint32_t kApReady = 1u << 3;
inline constexpr std::uint32_t kAutoRestart = 1u << 7;
inline constexpr std::uint32_t kApInterrupt = 1u << 9;

inline constexpr std::uint32_t kGieEnable = 1u << 0;
inline constexpr std::uint32_t kIerApDone = 1u << 0;
inline constexpr std::uint32_t kIsrApDone = 1u << 0;

inline constexpr std::chrono::seconds kDefaultPollTimeout{10};
inline constexpr std::chrono::microseconds kDefaultPollDelay{50};

inline void writeReg(vrt::Kernel& kernel,
                     std::uint32_t loOffset,
                     std::uint64_t value,
                     std::uint32_t bitWidth) {
    const std::uint64_t maskedValue = detail::maskToBitWidth(value, bitWidth);
    const std::uint32_t words = detail::registerWordCount(bitWidth);
    for (std::uint32_t word = 0; word < words; ++word) {
        kernel.write(loOffset + word * 4, static_cast<std::uint32_t>(maskedValue >> (word * 32)));
    }
}

inline std::uint64_t readReg(vrt::Kernel& kernel, std::uint32_t loOffset, std::uint32_t bitWidth) {
    const std::uint32_t words = detail::registerWordCount(bitWidth);
    std::uint64_t value = 0;
    for (std::uint32_t word = 0; word < words; ++word) {
        value |= static_cast<std::uint64_t>(kernel.read(loOffset + word * 4)) << (word * 32);
    }
    return detail::maskToBitWidth(value, bitWidth);
}

// 64-bit arguments such as memory addresses are spread across a lo/hi register pair.
inline void writeReg64(vrt::Kernel& kernel, std::uint32_t loOffset, std::uint64_t value) {
    writeReg(kernel, loOffset, value, 64);
}

inline std::uint64_t readReg64(vrt::Kernel& kernel, std::uint32_t loOffset) {
    return readReg(kernel, loOffset, 64);
}

inline std::string decodeCtrl(std::uint32_t ctrl) {
    std::string s;
    const auto add = [&](std::uint32_t bit, const char* name) {
        if ((ctrl & bit) != 0) {
            if (!s.empty()) s += '|';
            s += name;
        }
    };
    add(kApStart, "ap_start");
    add(kApDone, "ap_done");
    add(kApIdle, "ap_idle");
    add(kApReady, "ap_ready");
    add(kAutoRestart, "auto_restart");
    add(kApInterrupt, "interrupt");
    return s.empty() ? "<none>" : s;
}

// Reading CTRL clears ap_done/ap_ready, so dump this only at quiescent points.
inline void dumpControlRegs(vrt::Kernel& kernel, const char* label, std::ostream& os = std::cout) {
    const detail::StreamFlagsGuard guard(os);
    const std::uint32_t ctrl = kernel.read(kApCtrl);
    const std::uint32_t gie = kernel.read(kGie);
    const std::uint32_t ier = kernel.read(kIer);
    const std::uint32_t isr = kernel.read(kIsr);
    os << "  [regs " << label << "] CTRL=0x" << std::hex << ctrl << " {" << std::dec
       << decodeCtrl(ctrl) << std::hex << "}  GIE=0x" << gie << "  IER=0x" << ier
       << "  ISR=0x" << isr << std::dec << "\n";
}

struct WaitResult {
    bool done = false;
    bool sawActive = false;
    bool sawReady = false;
    std::uint32_t finalCtrl = 0;
    std::uint32_t finalIsr = 0;
    std::chrono::microseconds elapsed{0};
};

// A raw AXI-Lite argument register, represented by its low-word offset.
struct KernelArg {
    std::string name;
    std::uint32_t loOffset = 0;
    std::uint64_t rawValue = 0;
    std::uint32_t bitWidth = 64;
};

struct ArgReadback {
    KernelArg arg;
    std::uint64_t readValue = 0;
    bool matches = true;
};

// Options for ap_ctrl_hs invocation. Argument readback is diagnostic; mismatches
// are reported in InvokeResult but do not stop the launch.
struct InvokeOptions {
    bool readBackArgs = true;
    std::uint32_t argWriteAttempts = 8;
    std::chrono::microseconds argWriteRetryDelay{100};
    std::chrono::steady_clock::duration timeout = kDefaultPollTimeout;
    std::chrono::steady_clock::duration pollDelay = kDefaultPollDelay;
    std::ostream* log = &std::cout;
    std::ostream* err = &std::cerr;
};

struct InvokeResult {
    WaitResult wait;
    bool kernelWasIdle = true;
    bool argsMatched = true;
    bool launched = false;
    std::uint32_t ctrlBefore = 0;
    std::uint32_t ctrlAtStart = 0;
    std::vector<ArgReadback> argReadbacks;

    bool done() const { return wait.done; }
};

inline KernelArg arg64(std::string name, std::uint32_t loOffset, std::uint64_t value) {
    return KernelArg{std::move(name), loOffset, value, 64};
}

template <typename T>
KernelArg arg(std::string name, std::uint32_t loOffset, const T& value) {
    using RawT = std::remove_cv_t<std::remove_reference_t<T>>;
    static_assert(std::is_trivially_copyable_v<RawT>,
                  "AXI-Lite scalar arguments must be trivially copyable");
    static_assert(sizeof(RawT) <= sizeof(std::uint64_t),
                  "AXI-Lite scalar arguments wider than 64 bits need an explicit packing helper");

    std::uint64_t rawValue = 0;
    if constexpr (std::is_same_v<RawT, bool>) {
        rawValue = value ? 1 : 0;
    } else if constexpr (std::is_integral_v<RawT> || std::is_enum_v<RawT>) {
        rawValue = static_cast<std::uint64_t>(value);
    } else {
        std::memcpy(&rawValue, &value, sizeof(RawT));
    }

    constexpr std::uint32_t bitWidth = static_cast<std::uint32_t>(sizeof(RawT) * 8);
    return KernelArg{std::move(name), loOffset, detail::maskToBitWidth(rawValue, bitWidth),
                     bitWidth};
}

inline void enableApDoneInterrupt(vrt::Kernel& kernel) {
    kernel.write(kIer, kIerApDone);
    kernel.write(kGie, kGieEnable);
}

inline bool apDoneInterruptPending(vrt::Kernel& kernel) {
    return (kernel.read(kIsr) & kIsrApDone) != 0;
}

inline void clearApDoneInterrupt(vrt::Kernel& kernel) {
    if (apDoneInterruptPending(kernel)) {
        kernel.write(kIsr, kIsrApDone);
    }
}

inline void start(vrt::Kernel& kernel) {
    kernel.write(kApCtrl, kApStart);
}

inline void acknowledgeApDone(vrt::Kernel& kernel) {
    clearApDoneInterrupt(kernel);
    kernel.read(kApCtrl);
}

// Poll ISR[0] for completion. ISR is not clear-on-read, so this cannot miss the
// ap_done interrupt; CTRL reads are used only for state diagnostics.
inline WaitResult waitForApDoneInterrupt(
    vrt::Kernel& kernel,
    std::chrono::steady_clock::duration timeout = kDefaultPollTimeout,
    std::chrono::steady_clock::duration pollDelay = kDefaultPollDelay,
    std::ostream& log = std::cout) {
    const detail::StreamFlagsGuard guard(log);
    WaitResult r;
    const auto startTime = std::chrono::steady_clock::now();
    const auto deadline = startTime + timeout;
    std::uint32_t prevCtrl = ~0u;
    auto lastBeat = startTime;
    while (std::chrono::steady_clock::now() < deadline) {
        const std::uint32_t ctrl = kernel.read(kApCtrl);
        const std::uint32_t isr = kernel.read(kIsr);
        if ((ctrl & kApIdle) == 0) r.sawActive = true;
        if ((ctrl & kApReady) != 0) r.sawReady = true;

        const auto now = std::chrono::steady_clock::now();
        const auto us = std::chrono::duration_cast<std::chrono::microseconds>(now - startTime);
        if (ctrl != prevCtrl) {
            log << "  [" << us.count() << " us] CTRL -> {" << decodeCtrl(ctrl)
                << "}  ISR=0x" << std::hex << isr << std::dec << "\n";
            prevCtrl = ctrl;
            lastBeat = now;
        } else if (now - lastBeat >= std::chrono::seconds(1)) {
            log << "  [" << us.count() << " us] still waiting in {" << decodeCtrl(ctrl)
                << "}  ISR=0x" << std::hex << isr << std::dec << "\n";
            lastBeat = now;
        }

        if ((isr & kIsrApDone) != 0) {
            r.done = true;
            r.finalCtrl = ctrl;
            r.finalIsr = isr;
            r.elapsed = us;
            return r;
        }
        std::this_thread::sleep_for(pollDelay);
    }
    r.finalCtrl = kernel.read(kApCtrl);
    r.finalIsr = kernel.read(kIsr);
    r.done = (r.finalIsr & kIsrApDone) != 0;
    r.elapsed = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::steady_clock::now() - startTime);
    return r;
}

inline InvokeResult invoke(vrt::Kernel& kernel,
                           const std::vector<KernelArg>& args,
                           const InvokeOptions& options = {}) {
    std::ostream& log = detail::streamOrDefault(options.log, std::cout);
    std::ostream& err = detail::streamOrDefault(options.err, std::cerr);
    const detail::StreamFlagsGuard logGuard(log);
    const detail::StreamFlagsGuard errGuard(err);

    InvokeResult result;
    result.argReadbacks.reserve(args.size());

    const std::uint32_t maxArgWriteAttempts =
        options.argWriteAttempts == 0 ? 1 : options.argWriteAttempts;
    for (std::uint32_t attempt = 1; attempt <= maxArgWriteAttempts; ++attempt) {
        for (const KernelArg& arg : args) {
            writeReg(kernel, arg.loOffset, arg.rawValue, arg.bitWidth);
        }

        if (!options.readBackArgs) {
            result.argsMatched = true;
            break;
        }

        const detail::StreamFlagsGuard guard(log);
        log << std::hex << std::showbase;
        std::vector<ArgReadback> readbacks;
        readbacks.reserve(args.size());
        bool argsMatched = true;

        if (maxArgWriteAttempts > 1 && attempt > 1) {
            log << "  retrying argument register writes, attempt " << std::dec << attempt << "/"
                << maxArgWriteAttempts << "\n" << std::hex << std::showbase;
        }
        for (const KernelArg& arg : args) {
            const std::uint64_t readValue = readReg(kernel, arg.loOffset, arg.bitWidth);
            const bool matches = readValue == arg.rawValue;
            argsMatched = argsMatched && matches;
            readbacks.push_back(ArgReadback{arg, readValue, matches});

            const char* name = arg.name.empty() ? "arg" : arg.name.c_str();
            log << "  arg " << name << " (" << std::dec << arg.bitWidth << " bits): wrote "
                << std::hex << arg.rawValue << " read " << readValue
                << (matches ? "  ok" : "  MISMATCH");
            if (!matches && arg.bitWidth > 32) {
                log << "  [lo wrote " << static_cast<std::uint32_t>(arg.rawValue)
                    << " read " << static_cast<std::uint32_t>(readValue)
                    << ", hi wrote " << static_cast<std::uint32_t>(arg.rawValue >> 32)
                    << " read " << static_cast<std::uint32_t>(readValue >> 32) << "]";
            }
            log << "\n";
        }

        result.argsMatched = argsMatched;
        result.argReadbacks = std::move(readbacks);
        if (argsMatched) {
            break;
        }
        if (attempt != maxArgWriteAttempts) {
            std::this_thread::sleep_for(options.argWriteRetryDelay);
        }
    }

    if (options.readBackArgs && !result.argsMatched) {
        err << "  warning: argument register readback still mismatched after "
            << maxArgWriteAttempts << " attempt(s); continuing to ap_start.\n";
    }

    dumpControlRegs(kernel, "before launch", log);
    result.ctrlBefore = kernel.read(kApCtrl);
    result.kernelWasIdle = (result.ctrlBefore & kApIdle) != 0;
    if (!result.kernelWasIdle) {
        err << "  warning: kernel not idle before START (CTRL {"
            << decodeCtrl(result.ctrlBefore) << "}); a previous run may still be in flight.\n";
    }
    if (apDoneInterruptPending(kernel)) {
        log << "  clearing stale ap_done interrupt (ISR[0]) from a previous run\n";
        clearApDoneInterrupt(kernel);
    }

    enableApDoneInterrupt(kernel);
    dumpControlRegs(kernel, "interrupts armed", log);

    log << "  writing ap_start (CTRL[0])\n";
    start(kernel);
    result.launched = true;

    result.ctrlAtStart = kernel.read(kApCtrl);
    log << "  CTRL right after START -> {" << decodeCtrl(result.ctrlAtStart) << "}"
        << ((result.ctrlAtStart & kApIdle) ? "  (still idle!)" : "  (active)") << "\n";

    result.wait = waitForApDoneInterrupt(kernel, options.timeout, options.pollDelay, log);
    if (!result.wait.done) {
        err << "  kernel TIMED OUT after " << result.wait.elapsed.count() << " us\n";
        dumpControlRegs(kernel, "at timeout", err);
        return result;
    }

    log << "  ap_done interrupt after " << result.wait.elapsed.count() << " us (ISR=0x"
        << std::hex << result.wait.finalIsr << std::dec << ")\n";
    acknowledgeApDone(kernel);
    dumpControlRegs(kernel, "after ack", log);
    return result;
}

inline InvokeResult invoke(vrt::Kernel& kernel,
                           std::initializer_list<KernelArg> args,
                           const InvokeOptions& options = {}) {
    return invoke(kernel, std::vector<KernelArg>(args), options);
}

inline InvokeResult invoke(const std::string& bdf,
                           const std::string& vbinPath,
                           const std::string& kernelName,
                           const std::vector<KernelArg>& args,
                           const InvokeOptions& options = {}) {
    vrt::Device device(bdf, vbinPath);
    vrt::Kernel kernel(device, kernelName);
    InvokeResult result = invoke(kernel, args, options);
    device.cleanup();
    return result;
}

inline InvokeResult invoke(const std::string& bdf,
                           const std::string& vbinPath,
                           const std::string& kernelName,
                           std::initializer_list<KernelArg> args,
                           const InvokeOptions& options = {}) {
    return invoke(bdf, vbinPath, kernelName, std::vector<KernelArg>(args), options);
}

class Invoker {
  public:
    // Owns the programmed device and kernel so callers can allocate buffers from
    // the same device before making the compact invoke() call.
    Invoker(const std::string& bdf, const std::string& vbinPath, const std::string& kernelName)
        : device_(bdf, vbinPath), kernel_(device_, kernelName) {}

    vrt::Device& device() { return device_; }
    vrt::Kernel& kernel() { return kernel_; }

    InvokeResult invoke(const std::vector<KernelArg>& args, const InvokeOptions& options = {}) {
        return vrt_ap_ctrl_hs::invoke(kernel_, args, options);
    }

    InvokeResult invoke(std::initializer_list<KernelArg> args,
                        const InvokeOptions& options = {}) {
        return vrt_ap_ctrl_hs::invoke(kernel_, args, options);
    }

    void cleanup() { device_.cleanup(); }

  private:
    vrt::Device device_;
    vrt::Kernel kernel_;
};

}  // namespace vrt_ap_ctrl_hs
