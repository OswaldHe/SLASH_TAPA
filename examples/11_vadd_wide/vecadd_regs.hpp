#pragma once

#include <cstdint>

namespace vecadd_regs {

inline constexpr const char* kKernelName = "VecAdd_0";

inline constexpr std::uint8_t kHbmPortA = 0;
inline constexpr std::uint8_t kHbmPortB = 1;
inline constexpr std::uint8_t kHbmPortC = 2;

inline constexpr std::uint32_t kFloatsPerBeat = 8;
inline constexpr std::uint32_t kBytesPerBeat = kFloatsPerBeat * sizeof(float);

inline constexpr std::uint32_t kArgALo = 0x10;
inline constexpr std::uint32_t kArgBLo = 0x1c;
inline constexpr std::uint32_t kArgCLo = 0x28;
inline constexpr std::uint32_t kArgNLo = 0x34;

}  // namespace vecadd_regs
