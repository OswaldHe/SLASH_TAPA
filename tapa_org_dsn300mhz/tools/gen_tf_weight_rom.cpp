// Generates the tf_weight ROM initializer (TF_WEIGHT_ROW) in bm25.h.
// tf_weight(f) = (f * K1_plus_1) * (1 / (f + K1)), evaluated with the same float
// expression as bm25.h, for every 8-bit term frequency f. Prints exact hex-float
// literals, so the ROM is bit-identical to the original computation under C semantics.
//
// Usage: g++ -std=c++17 -O0 tools/gen_tf_weight_rom.cpp -o /tmp/gen && /tmp/gen
#include <cstdio>

int main() {
    constexpr float K1 = 1.2f;
    constexpr float K1_plus_1 = K1 + 1.0f;
    for (int f = 0; f < 256; f++) {
        float f_val = (float)f;
        float tf_weight_num = f_val * K1_plus_1;
        float tf_weight_den = f_val + K1;
        float tf_weight_den_inv = 1.0f / tf_weight_den;
        float tf_weight = tf_weight_num * tf_weight_den_inv;
        std::printf("%af,%s", tf_weight, (f % 8 == 7) ? " \\\n" : " ");
    }
    return 0;
}
