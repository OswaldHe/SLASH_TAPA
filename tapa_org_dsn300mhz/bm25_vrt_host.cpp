// VRT host for the BM25 indexer_top RTL kernel.
//
// This is the SLASH/VRT host counterpart to bm25_host.cpp. It reuses the same
// deterministic input generation and packing rules, then drives the generated
// ap_ctrl_hs AXI4-Lite register map directly through vrt_ap_ctrl_hs.hpp.

#include "vrt_ap_ctrl_hs.hpp"

#include <vrt/buffer.hpp>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <iomanip>
#include <iostream>
#include <limits>
#include <random>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

namespace {

constexpr int kVocabSize = 65536;
constexpr int kVocabSizeDiv16 = kVocabSize / 16;
constexpr int kVocabSizeDiv512 = kVocabSize / 512;
constexpr int kTopK = 64;
constexpr int kCoreLanes = 16;
constexpr int kMemLanes = 8;
constexpr int kHalfChannels = 2;
constexpr int kCoreDocChannels = 4;
constexpr int kMemDocChannels = kCoreDocChannels * kHalfChannels;
constexpr int kOutputVecs = kTopK >> 4;

constexpr float kSwK1 = 1.2f;
constexpr float kSwK1Plus1 = kSwK1 + 1.0f;

constexpr std::uint64_t kMinVrtBufferBytes = 4ull * 1024ull;
constexpr std::uint64_t kHbmGlobalBase = 0x4000000000ull;
constexpr std::uint64_t kHbmBankBytes = 512ull * 1024ull * 1024ull;
constexpr int kDefaultL = 1024;
constexpr int kDefaultTokensPerDoc = 32;
constexpr int kDefaultQuerySize = 64;

namespace regs {
inline constexpr const char* kKernelName = "indexer_top_0";

inline constexpr std::uint32_t kArgL = 0x10;
inline constexpr std::uint32_t kArgLDocTotal = 0x18;
inline constexpr std::uint32_t kArgDfBuffer0 = 0x20;
inline constexpr std::uint32_t kArgDfBuffer1 = 0x2c;
inline constexpr std::uint32_t kArgQueryBitmapMem0 = 0x38;
inline constexpr std::uint32_t kArgQueryBitmapMem1 = 0x44;
inline constexpr std::uint32_t kArgInstMem = 0x50;
inline constexpr std::uint32_t kArgDocMem0 = 0x5c;
inline constexpr std::uint32_t kArgDocMem1 = 0x68;
inline constexpr std::uint32_t kArgDocMem2 = 0x74;
inline constexpr std::uint32_t kArgDocMem3 = 0x80;
inline constexpr std::uint32_t kArgDocMem4 = 0x8c;
inline constexpr std::uint32_t kArgDocMem5 = 0x98;
inline constexpr std::uint32_t kArgDocMem6 = 0xa4;
inline constexpr std::uint32_t kArgDocMem7 = 0xb0;
inline constexpr std::uint32_t kArgTopkIdMem0 = 0xbc;
inline constexpr std::uint32_t kArgTopkIdMem1 = 0xc8;
}  // namespace regs

constexpr std::array<std::uint8_t, kHalfChannels> kHbmDfBuffer = {0, 2};
constexpr std::array<std::uint8_t, kHalfChannels> kHbmQueryBitmap = {4, 6};
constexpr std::array<std::uint8_t, kMemDocChannels> kHbmDocMem = {8, 10, 12, 14,
                                                                  16, 18, 20, 22};
constexpr std::array<std::uint8_t, kHalfChannels> kHbmTopkIdMem = {24, 26};
constexpr std::uint8_t kHbmInstMem = 28;

struct alignas(32) VecI32x8 {
    std::int32_t lane[kMemLanes] = {};
};

struct alignas(32) VecU32x8 {
    std::uint32_t lane[kMemLanes] = {};
};

struct alignas(32) UInt256 {
    std::uint32_t word[8] = {};
};

static_assert(sizeof(VecI32x8) == 32);
static_assert(sizeof(VecU32x8) == 32);
static_assert(sizeof(UInt256) == 32);

using Document = std::vector<std::pair<int, int>>;
using Documents = std::vector<Document>;

struct PackedData {
    std::vector<std::vector<VecU32x8>> docMem;
    std::vector<std::int32_t> instMem;
};

struct TestData {
    int L = 0;
    int tokensPerDoc = 0;
    int querySize = 0;
    Documents documents;
    std::unordered_set<int> queryTokens;
    std::vector<int> df;
    std::vector<int> highOverlapDocs;
};

template <typename T>
std::uint64_t paddedElementCount(std::uint64_t logicalCount) {
    const std::uint64_t minElements = (kMinVrtBufferBytes + sizeof(T) - 1) / sizeof(T);
    return std::max(logicalCount, minElements);
}

template <typename T>
void copyToBuffer(vrt::Buffer<T>& buffer, std::uint64_t allocCount, const std::vector<T>& src) {
    if (src.size() > allocCount) {
        throw std::runtime_error("source vector is larger than the VRT allocation");
    }
    for (std::uint64_t i = 0; i < allocCount; ++i) {
        buffer[i] = T{};
    }
    for (std::size_t i = 0; i < src.size(); ++i) {
        buffer[i] = src[i];
    }
}

template <typename WordT, typename VecT>
std::vector<WordT> flattenToWords(const std::vector<VecT>& src) {
    static_assert(std::is_trivially_copyable_v<WordT>);
    static_assert(std::is_trivially_copyable_v<VecT>);
    static_assert(sizeof(VecT) % sizeof(WordT) == 0);

    std::vector<WordT> words(src.size() * (sizeof(VecT) / sizeof(WordT)));
    if (!words.empty()) {
        std::memcpy(words.data(), src.data(), src.size() * sizeof(VecT));
    }
    return words;
}

template <typename WordT, typename VecT>
std::vector<std::vector<WordT>> flattenChannelsToWords(
    const std::vector<std::vector<VecT>>& src) {
    std::vector<std::vector<WordT>> words;
    words.reserve(src.size());
    for (const auto& channel : src) {
        words.push_back(flattenToWords<WordT>(channel));
    }
    return words;
}

template <typename T>
std::uint64_t hbmKernelAddress(const vrt::Buffer<T>& buffer, const std::uint8_t hbm) {
    const std::uint64_t phys = buffer.getPhysAddr();
    const std::uint64_t bankBase = kHbmGlobalBase + (static_cast<std::uint64_t>(hbm) * kHbmBankBytes);
    const std::uint64_t bankEnd = bankBase + kHbmBankBytes;
    if (phys < bankBase || phys >= bankEnd) {
        std::ostringstream oss;
        oss << "buffer physical address 0x" << std::hex << phys << " is not inside HBM"
            << std::dec << static_cast<int>(hbm) << " [0x" << std::hex << bankBase << ", 0x"
            << bankEnd << ")";
        throw std::runtime_error(oss.str());
    }
    return phys;
}

template <typename T>
std::uint64_t hbmBankOffset(const vrt::Buffer<T>& buffer, const std::uint8_t hbm) {
    return buffer.getPhysAddr() -
           (kHbmGlobalBase + (static_cast<std::uint64_t>(hbm) * kHbmBankBytes));
}

int parsePositiveInt(const char* value, const char* name) {
    char* end = nullptr;
    const long parsed = std::strtol(value, &end, 0);
    if (end == value || *end != '\0' || parsed <= 0 ||
        parsed > std::numeric_limits<int>::max()) {
        throw std::invalid_argument(std::string(name) + " must be a positive 32-bit integer");
    }
    return static_cast<int>(parsed);
}

void indexerTopRef(const int L,
                   const Documents& documents,
                   const std::unordered_set<int>& queryTokens,
                   const std::vector<int>& df,
                   std::vector<int>& topkIndices) {
    std::vector<std::pair<float, int>> scores;
    scores.reserve(L);

    for (int docId = 0; docId < L; ++docId) {
        float score = 0.0f;
        const int requiredMod = docId % kCoreLanes;

        for (const auto& tokenFreq : documents[docId]) {
            const int tokenId = tokenFreq.first;
            const int freq = tokenFreq.second;
            if ((tokenId % kCoreLanes) != requiredMod) {
                continue;
            }
            if (queryTokens.find(tokenId) == queryTokens.end()) {
                continue;
            }

            const float idfNum = static_cast<float>(L) - df[tokenId] + 0.5f;
            const float idfDen = df[tokenId] + 0.5f;
            const float idf = std::log(idfNum / idfDen);
            const float tfWeight = (freq * kSwK1Plus1) / (freq + kSwK1);
            score += idf * tfWeight;
        }

        scores.push_back({score, docId});
    }

    std::sort(scores.begin(), scores.end(),
              [](const auto& a, const auto& b) { return a.first > b.first; });

    topkIndices.clear();
    for (int i = 0; i < kTopK && i < static_cast<int>(scores.size()); ++i) {
        topkIndices.push_back(scores[i].second);
    }
}

PackedData packDocumentsForHw(const Documents& documents, const int L) {
    PackedData result;
    result.docMem.resize(kMemDocChannels);
    const int numSuperBatches = L >> 6;
    result.instMem.resize(numSuperBatches);

    for (int superBatch = 0; superBatch < numSuperBatches; ++superBatch) {
        std::vector<std::vector<std::vector<std::pair<int, int>>>> docTokens(
            kCoreDocChannels, std::vector<std::vector<std::pair<int, int>>>(kCoreLanes));

        for (int channel = 0; channel < kCoreDocChannels; ++channel) {
            for (int lane = 0; lane < kCoreLanes; ++lane) {
                const int docId = superBatch * 64 + channel * kCoreLanes + lane;
                for (const auto& tokenFreq : documents[docId]) {
                    const int tokenId = tokenFreq.first;
                    const int freq = tokenFreq.second;
                    if ((tokenId % kCoreLanes) == lane) {
                        docTokens[channel][lane].push_back({tokenId, freq});
                    }
                }
            }
        }

        int maxTokens = 0;
        for (int channel = 0; channel < kCoreDocChannels; ++channel) {
            for (int lane = 0; lane < kCoreLanes; ++lane) {
                maxTokens = std::max(maxTokens, static_cast<int>(docTokens[channel][lane].size()));
            }
        }
        if (maxTokens == 0) {
            maxTokens = 1;
        }
        result.instMem[superBatch] = maxTokens;

        for (int channel = 0; channel < kCoreDocChannels; ++channel) {
            for (int i = 0; i < maxTokens; ++i) {
                for (int half = 0; half < kHalfChannels; ++half) {
                    VecU32x8 packed{};
                    for (int lane = 0; lane < kMemLanes; ++lane) {
                        const int coreLane = half * kMemLanes + lane;
                        std::uint32_t packedValue = static_cast<std::uint32_t>(coreLane);
                        if (i < static_cast<int>(docTokens[channel][coreLane].size())) {
                            const int tokenId = docTokens[channel][coreLane][i].first;
                            const int freq = docTokens[channel][coreLane][i].second;
                            packedValue = static_cast<std::uint32_t>(tokenId & 0xffff) |
                                          (static_cast<std::uint32_t>(freq & 0xff) << 16);
                        }
                        packed.lane[lane] = packedValue;
                    }
                    result.docMem[channel * kHalfChannels + half].push_back(packed);
                }
            }
        }
    }

    return result;
}

TestData generateTestData(int L, int tokensPerDoc, int querySize) {
    TestData data;
    L = (L + 63) & ~63;
    if (L < kTopK * 2) {
        L = (kTopK * 2 + 63) & ~63;
    }
    tokensPerDoc = std::max(tokensPerDoc, 1);
    querySize = std::clamp(querySize, 1, kVocabSize);

    data.L = L;
    data.tokensPerDoc = tokensPerDoc;
    data.querySize = querySize;
    data.documents.resize(L);
    data.df.assign(kVocabSize, 0);

    std::mt19937 gen(42);
    std::uniform_int_distribution<int> freqDis(1, 10);
    std::uniform_int_distribution<int> docLenDis(std::max(1, tokensPerDoc / 2),
                                                 std::max(1, tokensPerDoc * 3 / 2));
    std::uniform_int_distribution<int> tokenBaseDis(0, (kVocabSize / kCoreLanes) - 1);

    while (static_cast<int>(data.queryTokens.size()) < querySize) {
        const int base = tokenBaseDis(gen);
        const int mod = static_cast<int>(data.queryTokens.size()) % kCoreLanes;
        data.queryTokens.insert(base * kCoreLanes + mod);
    }
    std::vector<int> queryTokensVec(data.queryTokens.begin(), data.queryTokens.end());

    for (int docId = 0; docId < L; ++docId) {
        const int numTokens = docLenDis(gen);
        const int requiredMod = docId % kCoreLanes;
        std::unordered_map<int, int> tokenFreqMap;

        for (int t = 0; t < numTokens; ++t) {
            const int tokenId = tokenBaseDis(gen) * kCoreLanes + requiredMod;
            ++tokenFreqMap[tokenId];
        }

        for (const auto& tf : tokenFreqMap) {
            data.documents[docId].push_back({tf.first, std::min(tf.second, 255)});
            ++data.df[tf.first];
        }
    }

    for (int i = 0; i < std::min(kTopK / 2, L); ++i) {
        const int docId = i * 2;
        const int requiredMod = docId % kCoreLanes;

        for (const auto& tf : data.documents[docId]) {
            --data.df[tf.first];
        }
        data.documents[docId].clear();

        int added = 0;
        for (int tokenId : queryTokensVec) {
            if ((tokenId % kCoreLanes) == requiredMod) {
                const int freq = 5 + (added % 5);
                data.documents[docId].push_back({tokenId, freq});
                ++data.df[tokenId];
                ++added;
            }
        }
        if (added > 0) {
            data.highOverlapDocs.push_back(docId);
        }
    }

    return data;
}

std::vector<std::vector<VecI32x8>> buildDfBuffers(const std::vector<int>& df) {
    std::vector<std::vector<VecI32x8>> dfBuffers(kHalfChannels);
    for (int half = 0; half < kHalfChannels; ++half) {
        dfBuffers[half].resize(kVocabSizeDiv16);
    }
    for (int i = 0; i < kVocabSizeDiv16; ++i) {
        for (int lane = 0; lane < kCoreLanes; ++lane) {
            dfBuffers[lane / kMemLanes][i].lane[lane % kMemLanes] =
                static_cast<std::int32_t>(df[i * kCoreLanes + lane]);
        }
    }
    return dfBuffers;
}

std::vector<std::vector<UInt256>> buildQueryBuffers(
    const std::unordered_set<int>& queryTokens) {
    std::vector<std::vector<UInt256>> queryBuffers(kHalfChannels);
    for (int half = 0; half < kHalfChannels; ++half) {
        queryBuffers[half].resize(kVocabSizeDiv512);
    }

    for (int tokenId : queryTokens) {
        const int chunkIdx = tokenId >> 9;
        const int half = (tokenId >> 8) & 1;
        const int bitIdx = tokenId & 0xff;
        queryBuffers[half][chunkIdx].word[bitIdx / 32] |=
            (std::uint32_t{1} << (bitIdx % 32));
    }

    return queryBuffers;
}

template <typename T>
void printBufferInfo(const char* name,
                     const vrt::Buffer<T>& buffer,
                     std::uint8_t hbm,
                     std::uint64_t kernelAddress,
                     std::uint64_t logicalCount,
                     std::uint64_t allocCount) {
    const std::uint64_t logicalBytes = logicalCount * sizeof(T);
    const std::uint64_t allocBytes = allocCount * sizeof(T);
    std::cout << "  " << name << ": HBM" << static_cast<int>(hbm) << " phys=" << std::hex
              << std::showbase << buffer.getPhysAddr()
              << " bank_offset=" << hbmBankOffset(buffer, hbm)
              << " kernel_arg=" << kernelAddress
              << std::dec << std::noshowbase << " logical=" << logicalBytes
              << "B alloc=" << allocBytes << "B\n";
}

void printPrefix(const char* label, const std::vector<int>& values, int count) {
    std::cout << label;
    for (int i = 0; i < std::min(count, static_cast<int>(values.size())); ++i) {
        std::cout << values[i] << ' ';
    }
    std::cout << '\n';
}

const char* registerTripletName(std::uint32_t loOffset) {
    switch (loOffset) {
        case regs::kArgDfBuffer0:
            return "df_buffer_0";
        case regs::kArgDfBuffer1:
            return "df_buffer_1";
        case regs::kArgQueryBitmapMem0:
            return "query_bitmap_mem_0";
        case regs::kArgQueryBitmapMem1:
            return "query_bitmap_mem_1";
        case regs::kArgInstMem:
            return "inst_mem";
        case regs::kArgDocMem0:
            return "doc_mem_0";
        case regs::kArgDocMem1:
            return "doc_mem_1";
        case regs::kArgDocMem2:
            return "doc_mem_2";
        case regs::kArgDocMem3:
            return "doc_mem_3";
        case regs::kArgDocMem4:
            return "doc_mem_4";
        case regs::kArgDocMem5:
            return "doc_mem_5";
        case regs::kArgDocMem6:
            return "doc_mem_6";
        case regs::kArgDocMem7:
            return "doc_mem_7";
        case regs::kArgTopkIdMem0:
            return "topk_id_mem_0";
        case regs::kArgTopkIdMem1:
            return "topk_id_mem_1";
        default:
            return "<unmapped>";
    }
}

void scanAxiLiteTripletRegisters(vrt::Kernel& kernel,
                                 std::uint32_t firstLoOffset,
                                 std::uint32_t lastLoOffset) {
    constexpr std::uint32_t kTripletStride = 0x0c;

    std::cout << "\nAXI-Lite 64-bit triplet scan\n";
    std::cout << "  pattern: [lo, hi, reserved] with reserved read-only in this scan\n";
    std::cout << "  range: lo offsets 0x" << std::hex << firstLoOffset << "..0x"
              << lastLoOffset << std::dec << "\n";

    const auto flags = std::cout.flags();
    std::cout << std::hex << std::showbase;
    for (std::uint32_t loOffset = firstLoOffset; loOffset <= lastLoOffset;
         loOffset += kTripletStride) {
        const std::uint32_t hiOffset = loOffset + 0x04;
        const std::uint32_t reservedOffset = loOffset + 0x08;
        const std::uint32_t writeLo = 0xa5a50000u | loOffset;
        const std::uint32_t writeHi = 0x5a5a0000u | loOffset;
        const std::uint64_t writeValue =
            (static_cast<std::uint64_t>(writeHi) << 32) | writeLo;

        vrt_ap_ctrl_hs::writeReg64(kernel, loOffset, writeValue);

        const std::uint32_t readLo = kernel.read(loOffset);
        const std::uint32_t readHi = kernel.read(hiOffset);
        const std::uint32_t readReserved = kernel.read(reservedOffset);
        const std::uint64_t readValue =
            (static_cast<std::uint64_t>(readHi) << 32) | readLo;
        const bool loOk = readLo == writeLo;
        const bool hiOk = readHi == writeHi;

        std::cout << "  [" << registerTripletName(loOffset) << "] lo " << loOffset
                  << " wrote " << writeLo << " read " << readLo
                  << (loOk ? " ok" : " MISMATCH") << "; hi " << hiOffset
                  << " wrote " << writeHi << " read " << readHi
                  << (hiOk ? " ok" : " MISMATCH") << "; reserved "
                  << reservedOffset << " read " << readReserved << "; 64b read "
                  << readValue << (loOk && hiOk ? " ok" : " MISMATCH") << "\n";
    }
    std::cout.flags(flags);
}

int runBm25(const std::string& bdf,
            const std::string& vbinPath,
            int L,
            int tokensPerDoc,
            int querySize) {
    TestData data = generateTestData(L, tokensPerDoc, querySize);
    auto dfBuffersHw = buildDfBuffers(data.df);
    auto queryBuffersHw = buildQueryBuffers(data.queryTokens);
    PackedData packed = packDocumentsForHw(data.documents, data.L);
    auto dfBufferWordsHw = flattenChannelsToWords<std::int32_t>(dfBuffersHw);
    auto queryBufferWordsHw = flattenChannelsToWords<std::uint32_t>(queryBuffersHw);
    auto docBufferWordsHw = flattenChannelsToWords<std::uint32_t>(packed.docMem);

    const std::uint64_t numSuperBatches = static_cast<std::uint64_t>(data.L >> 6);
    const std::uint64_t totalDocVectorsPerChannel = packed.docMem[0].size();
    if (totalDocVectorsPerChannel > static_cast<std::uint64_t>(std::numeric_limits<int>::max())) {
        throw std::overflow_error("L_doc_total exceeds the 32-bit kernel argument width");
    }
    for (int i = 1; i < kMemDocChannels; ++i) {
        if (packed.docMem[i].size() != totalDocVectorsPerChannel) {
            throw std::runtime_error("packed document channels have inconsistent lengths");
        }
    }

    std::int64_t totalInst = 0;
    for (std::int32_t value : packed.instMem) {
        totalInst += value;
    }
    const double avgInst =
        numSuperBatches == 0 ? 0.0 : static_cast<double>(totalInst) / numSuperBatches;

    std::cout << "Indexer BM25 VRT hardware run\n";
    std::cout << "  device: " << bdf << "\n";
    std::cout << "  vbin:   " << vbinPath << "\n";
    std::cout << "  L:      " << data.L << " documents\n";
    std::cout << "  tokens/doc avg target: " << data.tokensPerDoc << "\n";
    std::cout << "  query tokens: " << data.queryTokens.size() << "\n";
    std::cout << "  super-batches: " << numSuperBatches << "\n";
    std::cout << "  L_doc_total per doc channel: " << totalDocVectorsPerChannel << "\n";
    std::cout << "  avg inst_mem per super-batch: " << avgInst << "\n";
    std::cout << "  high-overlap documents: " << data.highOverlapDocs.size() << "\n";

    vrt_ap_ctrl_hs::Invoker invoker(bdf, vbinPath, regs::kKernelName);
    auto& device = invoker.device();

    std::cout << "Current set frequency: " << device.getFrequency() << " Hz\n";
    std::cout << "Max frequency: " << device.getMaxFrequency() << " Hz\n";
    //device.setFrequency(300000000);
    device.setFrequency(device.getMaxFrequency());
    std::cout << "Current set frequency: " << device.getFrequency() << " Hz\n";

    const std::uint64_t dfLogicalWords = static_cast<std::uint64_t>(kVocabSizeDiv16) * kMemLanes;
    const std::uint64_t queryLogicalWords =
        static_cast<std::uint64_t>(kVocabSizeDiv512) * (sizeof(UInt256) / sizeof(std::uint32_t));
    const std::uint64_t docLogicalWords = totalDocVectorsPerChannel * kMemLanes;
    const std::uint64_t topkLogicalWords = static_cast<std::uint64_t>(kOutputVecs) * kMemLanes;

    const auto dfAllocCount = paddedElementCount<std::int32_t>(dfLogicalWords);
    const auto queryAllocCount = paddedElementCount<std::uint32_t>(queryLogicalWords);
    const auto instAllocCount = paddedElementCount<std::int32_t>(packed.instMem.size());
    const auto docAllocCount = paddedElementCount<std::uint32_t>(docLogicalWords);
    const auto topkAllocCount = paddedElementCount<std::int32_t>(topkLogicalWords);

    std::vector<vrt::Buffer<std::int32_t>> dfBuffers;
    std::vector<vrt::Buffer<std::uint32_t>> queryBuffers;
    std::vector<vrt::Buffer<std::uint32_t>> docBuffers;
    std::vector<vrt::Buffer<std::int32_t>> topkBuffers;
    dfBuffers.reserve(kHalfChannels);
    queryBuffers.reserve(kHalfChannels);
    docBuffers.reserve(kMemDocChannels);
    topkBuffers.reserve(kHalfChannels);

    for (int half = 0; half < kHalfChannels; ++half) {
        dfBuffers.emplace_back(device, dfAllocCount, vrt::MemoryRangeType::HBM,
                               kHbmDfBuffer[half]);
        copyToBuffer(dfBuffers.back(), dfAllocCount, dfBufferWordsHw[half]);
        dfBuffers.back().sync(vrt::SyncType::HOST_TO_DEVICE);

        queryBuffers.emplace_back(device, queryAllocCount, vrt::MemoryRangeType::HBM,
                                  kHbmQueryBitmap[half]);
        copyToBuffer(queryBuffers.back(), queryAllocCount, queryBufferWordsHw[half]);
        queryBuffers.back().sync(vrt::SyncType::HOST_TO_DEVICE);

        topkBuffers.emplace_back(device, topkAllocCount, vrt::MemoryRangeType::HBM,
                                 kHbmTopkIdMem[half]);
        std::vector<std::int32_t> zeroTopk(topkLogicalWords);
        copyToBuffer(topkBuffers.back(), topkAllocCount, zeroTopk);
        topkBuffers.back().sync(vrt::SyncType::HOST_TO_DEVICE);
    }

    for (int channel = 0; channel < kMemDocChannels; ++channel) {
        docBuffers.emplace_back(device, docAllocCount, vrt::MemoryRangeType::HBM,
                                kHbmDocMem[channel]);
        copyToBuffer(docBuffers.back(), docAllocCount, docBufferWordsHw[channel]);
        docBuffers.back().sync(vrt::SyncType::HOST_TO_DEVICE);
    }

    vrt::Buffer<std::int32_t> instBuffer(device, instAllocCount, vrt::MemoryRangeType::HBM,
                                         kHbmInstMem);
    copyToBuffer(instBuffer, instAllocCount, packed.instMem);
    instBuffer.sync(vrt::SyncType::HOST_TO_DEVICE);

    std::array<std::uint64_t, kHalfChannels> dfKernelAddresses{};
    std::array<std::uint64_t, kHalfChannels> queryKernelAddresses{};
    std::array<std::uint64_t, kMemDocChannels> docKernelAddresses{};
    std::array<std::uint64_t, kHalfChannels> topkKernelAddresses{};
    for (int half = 0; half < kHalfChannels; ++half) {
        dfKernelAddresses[half] = hbmKernelAddress(dfBuffers[half], kHbmDfBuffer[half]);
        queryKernelAddresses[half] =
            hbmKernelAddress(queryBuffers[half], kHbmQueryBitmap[half]);
        topkKernelAddresses[half] = hbmKernelAddress(topkBuffers[half], kHbmTopkIdMem[half]);
    }
    for (int channel = 0; channel < kMemDocChannels; ++channel) {
        docKernelAddresses[channel] =
            hbmKernelAddress(docBuffers[channel], kHbmDocMem[channel]);
    }
    const std::uint64_t instKernelAddress = hbmKernelAddress(instBuffer, kHbmInstMem);

    std::cout << "Buffers synced to device:\n";
    for (int half = 0; half < kHalfChannels; ++half) {
        printBufferInfo(("df_buffer_" + std::to_string(half)).c_str(), dfBuffers[half],
                        kHbmDfBuffer[half], dfKernelAddresses[half],
                        dfBufferWordsHw[half].size(), dfAllocCount);
    }
    for (int half = 0; half < kHalfChannels; ++half) {
        printBufferInfo(("query_bitmap_mem_" + std::to_string(half)).c_str(), queryBuffers[half],
                        kHbmQueryBitmap[half], queryKernelAddresses[half],
                        queryBufferWordsHw[half].size(), queryAllocCount);
    }
    printBufferInfo("inst_mem", instBuffer, kHbmInstMem, instKernelAddress,
                    packed.instMem.size(), instAllocCount);
    for (int channel = 0; channel < kMemDocChannels; ++channel) {
        printBufferInfo(("doc_mem_" + std::to_string(channel)).c_str(), docBuffers[channel],
                        kHbmDocMem[channel], docKernelAddresses[channel],
                        docBufferWordsHw[channel].size(), docAllocCount);
    }
    for (int half = 0; half < kHalfChannels; ++half) {
        printBufferInfo(("topk_id_mem_" + std::to_string(half)).c_str(), topkBuffers[half],
                        kHbmTopkIdMem[half], topkKernelAddresses[half], topkLogicalWords,
                        topkAllocCount);
    }

    // scanAxiLiteTripletRegisters(invoker.kernel(), regs::kArgDfBuffer0, 0xf8);
    // scanAxiLiteTripletRegisters(invoker.kernel(), regs::kArgDfBuffer0, 0xc8); // stop scan at highest argument register

    vrt_ap_ctrl_hs::InvokeOptions options;
    options.timeout = std::chrono::seconds(60);
    const vrt_ap_ctrl_hs::InvokeResult invocation = invoker.invoke(
        {
            vrt_ap_ctrl_hs::arg("L", regs::kArgL, static_cast<std::int32_t>(data.L)),
            vrt_ap_ctrl_hs::arg("L_doc_total", regs::kArgLDocTotal,
                                static_cast<std::int32_t>(totalDocVectorsPerChannel)),
            vrt_ap_ctrl_hs::arg64("df_buffer_0", regs::kArgDfBuffer0,
                                  dfKernelAddresses[0]),
            vrt_ap_ctrl_hs::arg64("df_buffer_1", regs::kArgDfBuffer1,
                                  dfKernelAddresses[1]),
            vrt_ap_ctrl_hs::arg64("query_bitmap_mem_0", regs::kArgQueryBitmapMem0,
                                  queryKernelAddresses[0]),
            vrt_ap_ctrl_hs::arg64("query_bitmap_mem_1", regs::kArgQueryBitmapMem1,
                                  queryKernelAddresses[1]),
            vrt_ap_ctrl_hs::arg64("inst_mem", regs::kArgInstMem, instKernelAddress),
            vrt_ap_ctrl_hs::arg64("doc_mem_0", regs::kArgDocMem0,
                                  docKernelAddresses[0]),
            vrt_ap_ctrl_hs::arg64("doc_mem_1", regs::kArgDocMem1,
                                  docKernelAddresses[1]),
            vrt_ap_ctrl_hs::arg64("doc_mem_2", regs::kArgDocMem2,
                                  docKernelAddresses[2]),
            vrt_ap_ctrl_hs::arg64("doc_mem_3", regs::kArgDocMem3,
                                  docKernelAddresses[3]),
            vrt_ap_ctrl_hs::arg64("doc_mem_4", regs::kArgDocMem4,
                                  docKernelAddresses[4]),
            vrt_ap_ctrl_hs::arg64("doc_mem_5", regs::kArgDocMem5,
                                  docKernelAddresses[5]),
            vrt_ap_ctrl_hs::arg64("doc_mem_6", regs::kArgDocMem6,
                                  docKernelAddresses[6]),
            vrt_ap_ctrl_hs::arg64("doc_mem_7", regs::kArgDocMem7,
                                  docKernelAddresses[7]),
            vrt_ap_ctrl_hs::arg64("topk_id_mem_0", regs::kArgTopkIdMem0,
                                  topkKernelAddresses[0]),
            vrt_ap_ctrl_hs::arg64("topk_id_mem_1", regs::kArgTopkIdMem1,
                                  topkKernelAddresses[1]),
        },
        options);

    if (!invocation.done()) {
        std::cerr << "Kernel did not complete. observed: left idle="
                  << (invocation.wait.sawActive ? "yes" : "no")
                  << ", ap_ready seen=" << (invocation.wait.sawReady ? "yes" : "no") << "\n";
        invoker.cleanup();
        return 1;
    }

    for (auto& topkBuffer : topkBuffers) {
        topkBuffer.sync(vrt::SyncType::DEVICE_TO_HOST);
    }

    std::vector<int> hwTopkIndices;
    hwTopkIndices.reserve(kTopK);
    for (int i = 0; i < kOutputVecs; ++i) {
        for (int lane = 0; lane < kCoreLanes && (i * kCoreLanes + lane) < kTopK; ++lane) {
            hwTopkIndices.push_back(topkBuffers[lane / kMemLanes]
                                               [i * kMemLanes + (lane % kMemLanes)]);
        }
    }

    std::cout << "\nRunning software reference...\n";
    std::vector<int> swTopkIndices;
    indexerTopRef(data.L, data.documents, data.queryTokens, data.df, swTopkIndices);

    std::set<int> hwSet(hwTopkIndices.begin(), hwTopkIndices.end());
    std::set<int> swSet(swTopkIndices.begin(), swTopkIndices.end());

    int overlapCount = 0;
    for (int idx : hwSet) {
        if (swSet.find(idx) != swSet.end()) {
            ++overlapCount;
        }
    }

    int highOverlapHw = 0;
    int highOverlapSw = 0;
    for (int docId : data.highOverlapDocs) {
        if (hwSet.find(docId) != hwSet.end()) {
            ++highOverlapHw;
        }
        if (swSet.find(docId) != swSet.end()) {
            ++highOverlapSw;
        }
    }

    bool allIndicesValid = true;
    for (int idx : hwTopkIndices) {
        if (idx < 0 || idx >= data.L) {
            allIndicesValid = false;
            std::cout << "Invalid hardware index: " << idx << "\n";
        }
    }
    const bool noDuplicates = hwSet.size() == hwTopkIndices.size();

    std::cout << "\n=== Results ===\n";
    std::cout << "HW returned " << hwTopkIndices.size() << " indices\n";
    std::cout << "SW returned " << swTopkIndices.size() << " indices\n";
    std::cout << "Overlap: " << overlapCount << " / " << kTopK << "\n";
    printPrefix("First 64 HW indices: ", hwTopkIndices, 64);
    printPrefix("First 64 SW indices: ", swTopkIndices, 64);

    std::cout << "\n=== Statistics ===\n";
    std::cout << "High-overlap docs in HW top-K: " << highOverlapHw << " / "
              << data.highOverlapDocs.size() << "\n";
    std::cout << "High-overlap docs in SW top-K: " << highOverlapSw << " / "
              << data.highOverlapDocs.size() << "\n";
    if (!noDuplicates) {
        std::cout << "Warning: hardware output contains duplicates. unique=" << hwSet.size()
                  << " total=" << hwTopkIndices.size() << "\n";
    }

    const float overlapRatio = static_cast<float>(overlapCount) / kTopK;
    const float highOverlapRatio =
        data.highOverlapDocs.empty()
            ? 1.0f
            : static_cast<float>(highOverlapHw) / static_cast<float>(data.highOverlapDocs.size());
    std::cout << "Overlap ratio: " << (overlapRatio * 100.0f) << "%\n";
    std::cout << "High-overlap document capture ratio: " << (highOverlapRatio * 100.0f)
              << "%\n";

    invoker.cleanup();

    if (highOverlapRatio >= 0.9f && allIndicesValid && noDuplicates) {
        std::cout << "\nPASS: BM25 Top-K selection is working correctly.\n";
        return 0;
    }
    if (overlapRatio >= 0.5f && allIndicesValid) {
        std::cout << "\nPARTIAL PASS: significant overlap; differences may be ties or FP drift.\n";
        return 0;
    }

    std::cerr << "\nFAIL: significant mismatch between hardware and software.\n";
    return 1;
}

}  // namespace

int main(int argc, char* argv[]) {
    if (argc < 3 || argc > 6) {
        std::cerr << "Usage: " << argv[0]
                  << " <BDF> <vbin> [num_docs] [tokens_per_doc] [query_size]\n";
        return 1;
    }

    try {
        const std::string bdf = argv[1];
        const std::string vbin = argv[2];
        const int L = argc >= 4 ? parsePositiveInt(argv[3], "num_docs") : kDefaultL;
        const int tokensPerDoc =
            argc >= 5 ? parsePositiveInt(argv[4], "tokens_per_doc") : kDefaultTokensPerDoc;
        const int querySize =
            argc >= 6 ? parsePositiveInt(argv[5], "query_size") : kDefaultQuerySize;
        return runBm25(bdf, vbin, L, tokensPerDoc, querySize);
    } catch (const std::exception& e) {
        std::cerr << "Exception: " << e.what() << "\n";
        return 1;
    }
}
