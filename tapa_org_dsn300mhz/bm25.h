#ifndef __INDEXER_V_H__
#define __INDEXER_V_H__

#include <tapa.h>
#include <ap_int.h>
#include <ap_fixed.h>
#include <hls_vector.h>
#include <hls_math.h>
#include <hls_stream.h>
#include <vector>
#include <iostream>
#include <cmath>
#include <cstdint>
#include <limits>

constexpr int VOCAB_SIZE = 65536;
constexpr int VOCAB_SIZE_DIV_16 = VOCAB_SIZE / 16;
constexpr int VOCAB_SIZE_DIV_512 = VOCAB_SIZE / 512;
constexpr int MAX_DOCUMENT_COUNT = 20000000; 
constexpr int DOCUMENT_SIZE = 128;
constexpr int TOP_K = 64;
constexpr int CORE_LANES = 16;
constexpr int MEM_LANES = 8;
constexpr int HALF_CHANNELS = 2;
constexpr int CORE_DOC_CHANNELS = 4;
constexpr int MEM_DOC_CHANNELS = CORE_DOC_CHANNELS * HALF_CHANNELS;

constexpr float K1 = 1.2f;
constexpr float K1_plus_1 = K1 + 1.0f;
constexpr float B = 0.75f;

void black_hole_float_vec(tapa::istream<tapa::vec_t<float, 16>>& q) {
    for (int i = 0; i < VOCAB_SIZE_DIV_16; i++) {
        #pragma HLS pipeline II=1
        q.read();
    }
}

void black_hole_ap_uint512(tapa::istream<ap_uint<512>>& q) {
    for (int i = 0; i < VOCAB_SIZE_DIV_512; i++) {
        #pragma HLS pipeline II=1
        q.read();
    }
}

void black_hold_int(tapa::istream<int>& q) {
    const int num_batches = q.read();
    drain: for (int i = 0; i < num_batches; i++) {
        #pragma HLS pipeline II=1
        q.read();
    }
}

void read_df(
    tapa::async_mmap<tapa::vec_t<int, MEM_LANES>>& df_buffer,
    tapa::ostream<tapa::vec_t<int, MEM_LANES>>& df_fifo
) {
    read: for(int i_req = 0, i_resp = 0; i_resp < VOCAB_SIZE_DIV_16;){
        #pragma HLS pipeline II=1
		if((i_req < VOCAB_SIZE_DIV_16) & !df_buffer.read_addr.full()){
            df_buffer.read_addr.try_write(i_req);
            ++i_req;
		}
		if(!df_buffer.read_data.empty()){
            tapa::vec_t<int, MEM_LANES> tmp;
            df_buffer.read_data.try_read(tmp);
            df_fifo.write(tmp);
            ++i_resp;
		}
	}
}

void merge_df(
    tapa::istreams<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS>& df_half_fifos,
    tapa::ostream<tapa::vec_t<int, CORE_LANES>>& df_fifo
) {
    merge: for(int i = 0; i < VOCAB_SIZE_DIV_16; i++) {
        #pragma HLS pipeline II=1
        auto df_lo = df_half_fifos[0].read();
        auto df_hi = df_half_fifos[1].read();
        tapa::vec_t<int, CORE_LANES> df_pack;
        for(int j = 0; j < MEM_LANES; j++) {
            #pragma HLS unroll
            df_pack[j] = df_lo[j];
            df_pack[j + MEM_LANES] = df_hi[j];
        }
        df_fifo.write(df_pack);
    }
}

void read_query(
    tapa::async_mmap<ap_uint<256>>& query_bitmap_mem,
    tapa::ostream<ap_uint<256>>& query_fifo
) {
    read: for(int i_req = 0, i_resp = 0; i_resp < VOCAB_SIZE_DIV_512;){
        #pragma HLS pipeline II=1
        if((i_req < VOCAB_SIZE_DIV_512) & !query_bitmap_mem.read_addr.full()){
            query_bitmap_mem.read_addr.try_write(i_req);
            ++i_req;
        }
        if(!query_bitmap_mem.read_data.empty()){
            ap_uint<256> tmp;
            query_bitmap_mem.read_data.try_read(tmp);
            query_fifo.write(tmp);
            ++i_resp;
        }
    }
}

void merge_query(
    tapa::istreams<ap_uint<256>, HALF_CHANNELS>& query_half_fifos,
    tapa::ostream<ap_uint<512>>& query_fifo
) {
    merge: for(int i = 0; i < VOCAB_SIZE_DIV_512; i++) {
        #pragma HLS pipeline II=1
        ap_uint<256> query_lo = query_half_fifos[0].read();
        ap_uint<256> query_hi = query_half_fifos[1].read();
        ap_uint<512> query_pack = 0;
        query_pack(255, 0) = query_lo;
        query_pack(511, 256) = query_hi;
        query_fifo.write(query_pack);
    }
}

void read_inst(
    const int L,
    tapa::async_mmap<int>& inst_mem,
    tapa::ostream<int>& inst_fifo
) {
    const int total_reads = (L >> 6);
    inst_fifo.write(total_reads);
    read: for(int i_req = 0, i_resp = 0; i_resp < total_reads;){
        #pragma HLS pipeline II=1
        if((i_req < total_reads) & !inst_mem.read_addr.full()){
            inst_mem.read_addr.try_write(i_req);
            ++i_req;
        }
        if(!inst_mem.read_data.empty()){
            int tmp;
            inst_mem.read_data.try_read(tmp);
            inst_fifo.write(tmp);
            ++i_resp;
        }
    }
}

void read_doc_dict(
    const int L_doc_total,
    tapa::async_mmap<tapa::vec_t<ap_uint<32>, MEM_LANES>>& doc_mem,
    tapa::ostream<tapa::vec_t<ap_uint<32>, MEM_LANES>>& doc_fifo
) {
    read: for(int i_req = 0, i_resp = 0; i_resp < L_doc_total;){
        #pragma HLS pipeline II=1
        if((i_req < L_doc_total) & !doc_mem.read_addr.full()){
            doc_mem.read_addr.try_write(i_req);
            ++i_req;
        }
        if(!doc_mem.read_data.empty()){
            tapa::vec_t<ap_uint<32>, MEM_LANES> tmp;
            doc_mem.read_data.try_read(tmp);
            doc_fifo.write(tmp);
            ++i_resp;
        }
    }
}

void merge_doc_dict(
    const int L_doc_total,
    tapa::istream<tapa::vec_t<ap_uint<32>, MEM_LANES>>& doc_lo_fifo,
    tapa::istream<tapa::vec_t<ap_uint<32>, MEM_LANES>>& doc_hi_fifo,
    tapa::ostream<tapa::vec_t<ap_uint<32>, CORE_LANES>>& doc_fifo
) {
    merge: for(int i = 0; i < L_doc_total; i++) {
        #pragma HLS pipeline II=1
        auto doc_lo = doc_lo_fifo.read();
        auto doc_hi = doc_hi_fifo.read();
        tapa::vec_t<ap_uint<32>, CORE_LANES> doc_pack;
        for(int j = 0; j < MEM_LANES; j++) {
            #pragma HLS unroll
            doc_pack[j] = doc_lo[j];
            doc_pack[j + MEM_LANES] = doc_hi[j];
        }
        doc_fifo.write(doc_pack);
    }
}

// idf depends only on df[token] and L, so it is computed once per vocabulary
// entry while df streams in, instead of per document token in four bm25_idf
// tasks. Same float operations as the former bm25_idf, so values are identical.
void compute_idf(
    const int L,
    tapa::istream<tapa::vec_t<int, 16>>& df_fifo,
    tapa::ostream<tapa::vec_t<float, 16>>& idf_fifo
) {
    compute: for (int r = 0; r < VOCAB_SIZE_DIV_16; r++) {
        #pragma HLS pipeline II=1
        tapa::vec_t<int, 16> df_pack = df_fifo.read();
        tapa::vec_t<float, 16> idf_pack;
        for(int i = 0; i < 16; i++){
            #pragma HLS unroll
            float idf_num = (float)(L - df_pack[i]) + 0.5f;
            float idf_den = (float)(df_pack[i]) + 0.5f;
            float idf_den_inv = 1.0f / idf_den;
            #pragma HLS bind_op variable=idf_den_inv op=frecip impl=fulldsp
            idf_pack[i] = logf(idf_num * idf_den_inv);
        }
        idf_fifo.write(idf_pack);
    }
}

void bm25_core(
    tapa::istream<tapa::vec_t<float, 16>>& idf_fifo_in, // load only once
    tapa::ostream<tapa::vec_t<float, 16>>& idf_fifo_out,
    tapa::istream<int>& inst_fifo,
    tapa::ostream<int>& inst_fifo_next,
    tapa::ostream<int>& inst_fifo_out,
    tapa::ostream<int>& loop_count_fifo,
    tapa::istream<ap_uint<512>>& query_fifo_in,
    tapa::ostream<ap_uint<512>>& query_fifo_out,
    tapa::istream<tapa::vec_t<ap_uint<32>, 16>>& doc_fifo, // 16-bit token id + 8-bit count
    tapa::ostream<tapa::vec_t<float, 16>>& idf_t_fifo,
    tapa::ostream<tapa::vec_t<ap_uint<8>, 16>>& f_fifo
) {
    float idf_buf[16][VOCAB_SIZE_DIV_16];
    #pragma HLS array_partition variable=idf_buf complete dim=1

    load_idf: for(int i = 0; i < VOCAB_SIZE_DIV_16; i++){
        #pragma HLS pipeline II=1
        auto idf_pack = idf_fifo_in.read();
        idf_fifo_out.write(idf_pack);
        for(int j = 0; j < 16; j++){
            #pragma HLS unroll
            idf_buf[j][i] = idf_pack[j];
        }
    }

    ap_uint<512> query_bitmap[16][VOCAB_SIZE_DIV_512];
    #pragma HLS array_partition variable=query_bitmap complete dim=1

    load_query: for(int i = 0; i < VOCAB_SIZE_DIV_512; i++){
        #pragma HLS pipeline II=1
        auto query_bit = query_fifo_in.read();
        query_fifo_out.write(query_bit);
        for(int j = 0; j < 16; j++){
            #pragma HLS unroll
            query_bitmap[j][i] = query_bit;
        }
    }

    // load document and process
    const int num_batches = inst_fifo.read();
    inst_fifo_next.write(num_batches);
    inst_fifo_out.write(num_batches);
    loop_count_fifo.write(num_batches);

    process_doc: for(int r = 0; r < num_batches; r++) {
        const int L_doc = inst_fifo.read();
        inst_fifo_next.write(L_doc);
        inst_fifo_out.write(L_doc);
        loop_count_fifo.write(L_doc);

        for(int i = 0; i < L_doc; i++) {
            #pragma HLS pipeline II=1
            auto doc_pack = doc_fifo.read();
            tapa::vec_t<float, 16> idf_pack;
            tapa::vec_t<ap_uint<8>, 16> f_pack;
            for(int j = 0; j < 16; j++) {
                #pragma HLS unroll
                ap_uint<32> doc_token_count = doc_pack[j];
                ap_uint<16> token_id = doc_token_count(15, 0);
                ap_uint<8> term_freq = doc_token_count(23, 16);

                // check if in query
                ap_uint<512> check_bit = query_bitmap[j][(token_id >> 9)];

                if (check_bit[ap_uint<9>(token_id(8, 0))] == 1) {
                    f_pack[j] = term_freq;
                } else {
                    f_pack[j] = 0;
                }

                idf_pack[j] = idf_buf[j][(token_id >> 4)];
            }
            idf_t_fifo.write(idf_pack);
            f_fifo.write(f_pack);
        }
    }

}


// tf_weight(f) = f * K1_plus_1 / (f + K1) only depends on the 8-bit term
// frequency, so it is a 256-entry ROM instead of an frecip per token.
// Values generated by tools/gen_tf_weight_rom.cpp with the same float expression.
#define TF_WEIGHT_ROW { \
0x0p+0f, 0x1p+0f, 0x1.6p+0f, 0x1.924928p+0f, 0x1.b13b14p+0f, 0x1.c6318ep+0f, 0x1.d55558p+0f, 0x1.e0c7dp+0f, \
0x1.e9bd3ap+0f, 0x1.f0f0f4p+0f, 0x1.f6db6ep+0f, 0x1.fbcda4p+0f, 0x1.000002p+1f, 0x1.01cd86p+1f, 0x1.035e52p+1f, 0x1.04bdap+1f, \
0x1.05f418p+1f, 0x1.07087p+1f, 0x1.08p+1f, 0x1.08df0cp+1f, 0x1.09a90ep+1f, 0x1.0a60dep+1f, 0x1.0b08d4p+1f, 0x1.0ba2eap+1f, \
0x1.0c30c4p+1f, 0x1.0cb3cap+1f, 0x1.0d2d2cp+1f, 0x1.0d9df6p+1f, 0x1.0e0704p+1f, 0x1.0e691ep+1f, 0x1.0ec4ecp+1f, 0x1.0f1b08p+1f, \
0x1.0f6bf4p+1f, 0x1.0fb824p+1f, 0x1.1p+1f, 0x1.1043e4p+1f, 0x1.108422p+1f, 0x1.10c102p+1f, 0x1.10fac6p+1f, 0x1.1131acp+1f, \
0x1.1165e6p+1f, 0x1.1197a8p+1f, 0x1.11c71cp+1f, 0x1.11f46ap+1f, 0x1.121fb8p+1f, 0x1.124924p+1f, 0x1.1270d2p+1f, 0x1.1296d6p+1f, \
0x1.12bb52p+1f, 0x1.12de58p+1f, 0x1.13p+1f, 0x1.13205ep+1f, 0x1.133f84p+1f, 0x1.135d86p+1f, 0x1.137a7p+1f, 0x1.139652p+1f, \
0x1.13b13cp+1f, 0x1.13cb38p+1f, 0x1.13e454p+1f, 0x1.13fc98p+1f, 0x1.141414p+1f, 0x1.142acep+1f, 0x1.1440dp+1f, 0x1.145622p+1f, \
0x1.146acep+1f, 0x1.147ed8p+1f, 0x1.14924ap+1f, 0x1.14a52cp+1f, 0x1.14b78p+1f, 0x1.14c94ep+1f, 0x1.14da9cp+1f, 0x1.14eb7p+1f, \
0x1.14fbdp+1f, 0x1.150bbcp+1f, 0x1.151b3cp+1f, 0x1.152a56p+1f, 0x1.15390ap+1f, 0x1.15475ep+1f, 0x1.155556p+1f, 0x1.1562f6p+1f, \
0x1.15703ep+1f, 0x1.157d32p+1f, 0x1.1589dap+1f, 0x1.159634p+1f, 0x1.15a242p+1f, 0x1.15ae08p+1f, 0x1.15b98ap+1f, 0x1.15c4ccp+1f, \
0x1.15cfcap+1f, 0x1.15da8ap+1f, 0x1.15e50ep+1f, 0x1.15ef58p+1f, 0x1.15f96ap+1f, 0x1.160344p+1f, 0x1.160ceap+1f, 0x1.16165cp+1f, \
0x1.161f9cp+1f, 0x1.1628acp+1f, 0x1.16318ep+1f, 0x1.163a42p+1f, 0x1.1642c8p+1f, 0x1.164b26p+1f, 0x1.16535ap+1f, 0x1.165b66p+1f, \
0x1.16634ap+1f, 0x1.166b08p+1f, 0x1.1672a2p+1f, 0x1.167a16p+1f, 0x1.16816ap+1f, 0x1.16889ap+1f, 0x1.168fa8p+1f, 0x1.169698p+1f, \
0x1.169d68p+1f, 0x1.16a418p+1f, 0x1.16aaacp+1f, 0x1.16b12p+1f, 0x1.16b77cp+1f, 0x1.16bdbap+1f, 0x1.16c3dep+1f, 0x1.16c9e8p+1f, \
0x1.16cfd8p+1f, 0x1.16d5bp+1f, 0x1.16db6ep+1f, 0x1.16e114p+1f, 0x1.16e6a8p+1f, 0x1.16ec2p+1f, 0x1.16f184p+1f, 0x1.16f6dp+1f, \
0x1.16fc0ap+1f, 0x1.17013p+1f, 0x1.17063ep+1f, 0x1.170b3cp+1f, 0x1.171024p+1f, 0x1.1714fcp+1f, 0x1.1719c2p+1f, 0x1.171e74p+1f, \
0x1.172316p+1f, 0x1.1727a4p+1f, 0x1.172c24p+1f, 0x1.173094p+1f, 0x1.1734f2p+1f, 0x1.17394p+1f, 0x1.173d8p+1f, 0x1.1741bp+1f, \
0x1.1745d4p+1f, 0x1.1749e6p+1f, 0x1.174decp+1f, 0x1.1751ep+1f, 0x1.1755cap+1f, 0x1.1759a8p+1f, 0x1.175d76p+1f, 0x1.17613ap+1f, \
0x1.1764eep+1f, 0x1.176898p+1f, 0x1.176c36p+1f, 0x1.176fc6p+1f, 0x1.17734ep+1f, 0x1.1776c6p+1f, 0x1.177a36p+1f, 0x1.177d9cp+1f, \
0x1.1780f4p+1f, 0x1.178444p+1f, 0x1.178788p+1f, 0x1.178ac2p+1f, 0x1.178df4p+1f, 0x1.17911ap+1f, 0x1.179436p+1f, 0x1.17974ap+1f, \
0x1.179a54p+1f, 0x1.179d56p+1f, 0x1.17a04cp+1f, 0x1.17a33cp+1f, 0x1.17a622p+1f, 0x1.17a902p+1f, 0x1.17abd8p+1f, 0x1.17aea4p+1f, \
0x1.17b168p+1f, 0x1.17b426p+1f, 0x1.17b6dcp+1f, 0x1.17b98cp+1f, 0x1.17bc3p+1f, 0x1.17bedp+1f, 0x1.17c166p+1f, 0x1.17c3f6p+1f, \
0x1.17c68p+1f, 0x1.17c902p+1f, 0x1.17cb7ep+1f, 0x1.17cdf2p+1f, 0x1.17d06p+1f, 0x1.17d2c8p+1f, 0x1.17d528p+1f, 0x1.17d782p+1f, \
0x1.17d9d8p+1f, 0x1.17dc24p+1f, 0x1.17de6ep+1f, 0x1.17e0bp+1f, 0x1.17e2eep+1f, 0x1.17e524p+1f, 0x1.17e754p+1f, 0x1.17e98p+1f, \
0x1.17eba4p+1f, 0x1.17edc6p+1f, 0x1.17efep+1f, 0x1.17f1f6p+1f, 0x1.17f406p+1f, 0x1.17f612p+1f, 0x1.17f818p+1f, 0x1.17fa1ap+1f, \
0x1.17fc16p+1f, 0x1.17fe0ep+1f, 0x1.18p+1f, 0x1.1801fp+1f, 0x1.1803d8p+1f, 0x1.1805bep+1f, 0x1.18079ep+1f, 0x1.18097ap+1f, \
0x1.180b52p+1f, 0x1.180d24p+1f, 0x1.180ef4p+1f, 0x1.1810cp+1f, 0x1.181284p+1f, 0x1.181448p+1f, 0x1.181608p+1f, 0x1.1817c2p+1f, \
0x1.181978p+1f, 0x1.181b2ap+1f, 0x1.181cdap+1f, 0x1.181e84p+1f, 0x1.18202cp+1f, 0x1.1821dp+1f, 0x1.18236ep+1f, 0x1.18250cp+1f, \
0x1.1826a6p+1f, 0x1.18283cp+1f, 0x1.1829ccp+1f, 0x1.182b5ap+1f, 0x1.182ce6p+1f, 0x1.182e7p+1f, 0x1.182ff4p+1f, 0x1.183172p+1f, \
0x1.1832f2p+1f, 0x1.18346ep+1f, 0x1.1835e6p+1f, 0x1.18375ap+1f, 0x1.1838ccp+1f, 0x1.183a3ap+1f, 0x1.183ba8p+1f, 0x1.183d12p+1f, \
0x1.183e78p+1f, 0x1.183fd8p+1f, 0x1.18413ap+1f, 0x1.184298p+1f, 0x1.1843f2p+1f, 0x1.18454ap+1f, 0x1.1846ap+1f, 0x1.1847fp+1f,}

void bm25_tf_weight(
    tapa::istream<int>& loop_count_fifo,
    tapa::ostream<int>& loop_count_fifo_next,
    tapa::istream<tapa::vec_t<ap_uint<8>, 16>>& f_fifo,
    tapa::ostream<tapa::vec_t<float, 16>>& tf_weight_fifo
) {
    // One ROM copy per lane (16 reads per cycle).
    static const float tf_weight_rom[16][256] = {
        TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW,
        TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW,
        TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW,
        TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW, TF_WEIGHT_ROW};
    #pragma HLS array_partition variable=tf_weight_rom complete dim=1
    #pragma HLS bind_storage variable=tf_weight_rom type=rom_1p impl=lutram
    const int num_batches = loop_count_fifo.read();
    loop_count_fifo_next.write(num_batches);
    process_batch: for (int b = 0; b < num_batches; b++) {
        const int L_doc = loop_count_fifo.read();
        loop_count_fifo_next.write(L_doc);
        process_doc: for (int r = 0; r < L_doc; r++) {
            #pragma HLS pipeline II=1
            tapa::vec_t<ap_uint<8>, 16> f_pack = f_fifo.read();
            tapa::vec_t<float, 16> tf_weight_pack;
            for(int i = 0; i < 16; i++){
                #pragma HLS unroll
                tf_weight_pack[i] = tf_weight_rom[i][f_pack[i]];
            }
            tf_weight_fifo.write(tf_weight_pack);
        }
    }
}

void bm25_score_mul(
    tapa::istream<int>& loop_count_fifo,
    tapa::istream<tapa::vec_t<float, 16>>& idf_fifo,
    tapa::istream<tapa::vec_t<float, 16>>& tf_weight_fifo,
    tapa::ostream<tapa::vec_t<float, 16>>& score_psum_fifo
) {
    const int num_batches = loop_count_fifo.read();
    process_batch: for (int b = 0; b < num_batches; b++) {
        const int L_doc = loop_count_fifo.read();
        process_doc: for (int r = 0; r < L_doc; r++) {
            #pragma HLS pipeline II=1
            tapa::vec_t<float, 16> idf_pack = idf_fifo.read();
            tapa::vec_t<float, 16> tf_weight_pack = tf_weight_fifo.read();
            tapa::vec_t<float, 16> score_pack;
            for(int i = 0; i < 16; i++){
                #pragma HLS unroll
                score_pack[i] = idf_pack[i] * tf_weight_pack[i];
            }
            score_psum_fifo.write(score_pack);
        }
    }
}

void bm25_score_acc(
    tapa::istream<int>& inst_fifo,
    tapa::istream<tapa::vec_t<float, 16>>& score_psum_fifo,
    tapa::ostream<tapa::vec_t<float, 16>>& score_out_fifo,
    tapa::ostream<int>& score_count_fifo
) {
    const int num_batches = inst_fifo.read();
    score_count_fifo.write(num_batches);
    process_batch: for (int r = 0; r < num_batches; r++) {
        const int L_doc = inst_fifo.read();
        float score_acc[4][16];
        #pragma HLS array_partition variable=score_acc complete dim=1
        #pragma HLS array_partition variable=score_acc complete dim=2
        for(int i = 0; i < 4; i++) {
            #pragma HLS unroll
            for(int j = 0; j < 16; j++) {
                #pragma HLS unroll
                score_acc[i][j] = 0.0f;
            }
        }
        acc: for(int i = 0; i < L_doc; i++) {
            #pragma HLS pipeline II=1
            #pragma HLS dependence variable=score_acc inter distance=4 true
            auto score_pack = score_psum_fifo.read();
            for(int j = 0; j < 16; j++) {
                #pragma HLS unroll
                score_acc[i%4][j] += score_pack[j];
            }
        }

        for(int j = 0; j < 16; j++) {
            #pragma HLS unroll
            score_acc[0][j] += score_acc[1][j];
            score_acc[2][j] += score_acc[3][j];
        }


        // write out score
        tapa::vec_t<float, 16> score_pack;
        for(int i = 0; i < 16; i++) {
            #pragma HLS unroll
            score_pack[i] = score_acc[0][i] + score_acc[2][i];
        }
        
        score_out_fifo.write(score_pack);
    }
}

void merge_score(
    tapa::istreams<int, 4>& score_count_fifos,
    tapa::istreams<tapa::vec_t<float, 16>, 4>& score_in_fifos,
    tapa::ostream<tapa::vec_t<float, 16>>& score_out_fifo
) {
    int num_batches[4];
    #pragma HLS array_partition variable=num_batches complete
    for(int i = 0; i < 4; i++) {
        #pragma HLS unroll
        num_batches[i] = score_count_fifos[i].read();
    }

    merge: for(int r = 0; r < num_batches[0]; r++) {
        for(int i = 0; i < 4; i++){
            #pragma HLS pipeline II=1
            auto score_pack = score_in_fifos[i].read();
            score_out_fifo.write(score_pack);
        }
    }
}

void topk_parallel_cmp(
    const int L,
    const int NUM_QUERY,
    tapa::istream<tapa::vec_t<float, 16>>& score_id_fifo,
    tapa::ostream<tapa::vec_t<int, 16>>& topk_id_fifo
) {
  for(int q = 0; q < NUM_QUERY; q++){
    // IDs are only read back at the end, so keep them out of the min-search registers.
    float topk_score[TOP_K];
    #pragma HLS array_partition variable=topk_score complete
    int topk_id[TOP_K];
    #pragma HLS array_partition variable=topk_id cyclic factor=16
    #pragma HLS bind_storage variable=topk_id type=ram_1p impl=lutram
    ap_uint<6> min_idx = 0;
    float min_score = 1e15f;
    // Per-group minimums; the running min over groups is folded after the
    // loop so the fcmp->select is not a loop-carried recurrence.
    float group_min_score[TOP_K >> 4];
    int group_min_idx[TOP_K >> 4];
    #pragma HLS array_partition variable=group_min_score complete
    #pragma HLS array_partition variable=group_min_idx complete
    for(int r = 0; r < (TOP_K >> 4); r++){
        #pragma HLS pipeline II=2
        auto score_id_pack = score_id_fifo.read();
        for(int i = 0; i < 16; i++){
            #pragma HLS unroll
            topk_score[r*16+i] = score_id_pack[i];
            topk_id[r*16+i] = r*16 + i;
        }
        // find min in 16 values
        // binary reduction
        float min_score_r[8];
        int min_idx_r[8];
        #pragma HLS array_partition variable=min_score_r complete
        #pragma HLS array_partition variable=min_idx_r complete
        for(int i = 0; i < 8; i++){
            #pragma HLS unroll
            if(score_id_pack[i*2] < score_id_pack[i*2+1]) {
                min_score_r[i] = score_id_pack[i*2];
                min_idx_r[i] = i*2;
            } else {
                min_score_r[i] = score_id_pack[i*2+1];
                min_idx_r[i] = i*2+1;
            }  
        }
        float min_score_r_2[4];
        int min_idx_r_2[4];
        #pragma HLS array_partition variable=min_score_r_2 complete
        #pragma HLS array_partition variable=min_idx_r_2 complete
        for(int i = 0; i < 4; i++){
            #pragma HLS unroll
            if(min_score_r[i*2] < min_score_r[i*2+1]) {
                min_score_r_2[i] = min_score_r[i*2];
                min_idx_r_2[i] = min_idx_r[i*2];
            } else {
                min_score_r_2[i] = min_score_r[i*2+1];
                min_idx_r_2[i] = min_idx_r[i*2+1];
            }
        }

        float min_score_r_3[2];
        int min_idx_r_3[2];
        #pragma HLS array_partition variable=min_score_r_3 complete
        #pragma HLS array_partition variable=min_idx_r_3 complete
        for(int i = 0; i < 2; i++){
            #pragma HLS unroll
            if(min_score_r_2[i*2] < min_score_r_2[i*2+1]) {
                min_score_r_3[i] = min_score_r_2[i*2];
                min_idx_r_3[i] = min_idx_r_2[i*2];
            } else {
                min_score_r_3[i] = min_score_r_2[i*2+1];
                min_idx_r_3[i] = min_idx_r_2[i*2+1];
            } 
        }

        float current_min_score = 0.0f;
        int current_min_idx = 0;
        if(min_score_r_3[0] < min_score_r_3[1]) {
            current_min_score = min_score_r_3[0];
            current_min_idx = min_idx_r_3[0];
        } else {
            current_min_score = min_score_r_3[1];
            current_min_idx = min_idx_r_3[1];
        }

        group_min_score[r] = current_min_score;
        group_min_idx[r] = r*16 + current_min_idx;
    }
    for(int r = 0; r < (TOP_K >> 4); r++){
        #pragma HLS unroll
        if(min_score > group_min_score[r]) {
            min_score = group_min_score[r];
            min_idx = group_min_idx[r];
        }
    }

    const int remain_len = (L >> 4) - (TOP_K >> 4);
    
    for(int r = 0; r < remain_len; r++){
        auto score_id_pack = score_id_fifo.read();
        bool fast_check = false;
        for(int i = 0; i < 16; i++) {
            #pragma HLS unroll
            fast_check |= (score_id_pack[i] > min_score);
        }

        if(fast_check) {
            for(int i = 0; i < 16; i++){
                #pragma HLS pipeline off

                if(score_id_pack[i] > min_score) {
                    topk_score[min_idx] = score_id_pack[i];
                    topk_id[min_idx] = r*16 + i + TOP_K;
                    // binary reduction parallel min search
                    float min_score_b[64];
                    #pragma HLS array_partition variable=min_score_b complete
                    for(int i = 0; i < 64; i++){
                        #pragma HLS unroll
                        min_score_b[i] = topk_score[i];
                    }

                    float min_score_r[32];
                    int min_idx_r[32];
                    #pragma HLS array_partition variable=min_score_r complete
                    #pragma HLS array_partition variable=min_idx_r complete
                    for(int i = 0; i < 32; i++){
                        #pragma HLS unroll
                        if(min_score_b[i*2] < min_score_b[i*2+1]) {
                            min_score_r[i] = min_score_b[i*2];
                            min_idx_r[i] = i*2;
                        } else {
                            min_score_r[i] = min_score_b[i*2+1];
                            min_idx_r[i] = i*2+1;
                        }
                    }

                    float min_score_r_2[16];
                    int min_idx_r_2[16];
                    #pragma HLS array_partition variable=min_score_r_2 complete
                    #pragma HLS array_partition variable=min_idx_r_2 complete
                    for(int i = 0; i < 16; i++){
                        #pragma HLS unroll
                        if(min_score_r[i*2] < min_score_r[i*2+1]) {
                            min_score_r_2[i] = min_score_r[i*2];
                            min_idx_r_2[i] = min_idx_r[i*2];
                        } else {
                            min_score_r_2[i] = min_score_r[i*2+1];
                            min_idx_r_2[i] = min_idx_r[i*2+1];
                        }
                    }

                    float min_score_r_3[8];
                    int min_idx_r_3[8];
                    #pragma HLS array_partition variable=min_score_r_3 complete
                    #pragma HLS array_partition variable=min_idx_r_3 complete
                    for(int i = 0; i < 8; i++){
                        #pragma HLS unroll
                        if(min_score_r_2[i*2] < min_score_r_2[i*2+1]) {
                            min_score_r_3[i] = min_score_r_2[i*2];
                            min_idx_r_3[i] = min_idx_r_2[i*2];
                        } else {
                            min_score_r_3[i] = min_score_r_2[i*2+1];
                            min_idx_r_3[i] = min_idx_r_2[i*2+1];
                        }
                    }

                    float min_score_r_4[4];
                    int min_idx_r_4[4];
                    #pragma HLS array_partition variable=min_score_r_4 complete
                    #pragma HLS array_partition variable=min_idx_r_4 complete
                    for(int i = 0; i < 4; i++){
                        #pragma HLS unroll
                        if(min_score_r_3[i*2] < min_score_r_3[i*2+1]) {
                            min_score_r_4[i] = min_score_r_3[i*2];
                            min_idx_r_4[i] = min_idx_r_3[i*2];
                        } else {
                            min_score_r_4[i] = min_score_r_3[i*2+1];
                            min_idx_r_4[i] = min_idx_r_3[i*2+1];
                        }
                    }

                    float min_score_r_5[2];
                    int min_idx_r_5[2];
                    #pragma HLS array_partition variable=min_score_r_5 complete
                    #pragma HLS array_partition variable=min_idx_r_5 complete
                    for(int i = 0; i < 2; i++){
                        #pragma HLS unroll
                        if(min_score_r_4[i*2] < min_score_r_4[i*2+1]) {
                            min_score_r_5[i] = min_score_r_4[i*2];
                            min_idx_r_5[i] = min_idx_r_4[i*2];
                        } else {
                            min_score_r_5[i] = min_score_r_4[i*2+1];
                            min_idx_r_5[i] = min_idx_r_4[i*2+1];
                        }
                    }

                    if(min_score_r_5[0] < min_score_r_5[1]) {
                        min_score = min_score_r_5[0];
                        min_idx = min_idx_r_5[0];
                    } else {
                        min_score = min_score_r_5[1];
                        min_idx = min_idx_r_5[1];
                    }
                }
            }
        }
    }

    //write out topk ids
    for(int i = 0; i < (TOP_K >> 4); i++){
        #pragma HLS pipeline II=1
        tapa::vec_t<int, 16> topk_id_pack;
        for(int j = 0; j < 16; j++){
            #pragma HLS unroll
            topk_id_pack[j] = topk_id[i*16+j];
        }
        topk_id_fifo.write(topk_id_pack);
    }
  } // end query loop
}

void write_id(
    const int NUM_QUERY,
    tapa::async_mmap<tapa::vec_t<int, MEM_LANES>>& topk_id_mem,
    tapa::istream<tapa::vec_t<int, MEM_LANES>>& topk_id_fifo
) {
  const int total_writes = NUM_QUERY * (TOP_K >> 4);
  for(int i_req = 0, i_resp = 0; i_resp < total_writes;){
      #pragma HLS pipeline II=1 style=stp
      if((i_req < total_writes) & !topk_id_fifo.empty() & !topk_id_mem.write_addr.full() & !topk_id_mem.write_data.full()){
          topk_id_mem.write_addr.try_write(i_req);
          tapa::vec_t<int, MEM_LANES> tmp; topk_id_fifo.try_read(tmp);
          topk_id_mem.write_data.try_write(tmp);
          ++i_req;
      }
      bool success = false;
      auto resp = topk_id_mem.write_resp.read(success);
      if(success){
          i_resp += unsigned(resp)+1;
      }
  }
}

void split_id(
    const int NUM_QUERY,
    tapa::istream<tapa::vec_t<int, CORE_LANES>>& topk_id_fifo,
    tapa::ostreams<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS>& topk_id_half_fifos
) {
  const int total_writes = NUM_QUERY * (TOP_K >> 4);
  split: for(int i = 0; i < total_writes; i++) {
      #pragma HLS pipeline II=1
      auto topk_id_pack = topk_id_fifo.read();
      tapa::vec_t<int, MEM_LANES> topk_id_lo;
      tapa::vec_t<int, MEM_LANES> topk_id_hi;
      for(int j = 0; j < MEM_LANES; j++) {
          #pragma HLS unroll
          topk_id_lo[j] = topk_id_pack[j];
          topk_id_hi[j] = topk_id_pack[j + MEM_LANES];
      }
      topk_id_half_fifos[0].write(topk_id_lo);
      topk_id_half_fifos[1].write(topk_id_hi);
  }
}

// NUM_QUERY = 1 for now
void indexer_top(
    const int L,
    const int L_doc_total,
    tapa::mmaps<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS> df_buffer,
    tapa::mmaps<ap_uint<256>, HALF_CHANNELS> query_bitmap_mem,
    tapa::mmap<int> inst_mem,
    tapa::mmaps<tapa::vec_t<ap_uint<32>, MEM_LANES>, MEM_DOC_CHANNELS> doc_mem,
    tapa::mmaps<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS> topk_id_mem
) {
    tapa::streams<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS> df_half_fifo("df_half_fifo");
    tapa::stream<tapa::vec_t<int, 16>> df_fifo("df_fifo");
    tapa::streams<tapa::vec_t<float, 16>, 5> idf_chain_fifo("idf_chain_fifo");
    tapa::streams<int, 5> inst_fifo("inst_fifo");
    tapa::streams<int, 4> inst_fifo_out("inst_fifo_out");
    tapa::streams<int, 4> tf_count_fifo("tf_count_fifo");
    tapa::streams<int, 4> mul_count_fifo("mul_count_fifo");
    tapa::streams<ap_uint<256>, HALF_CHANNELS> query_half_fifo("query_half_fifo");
    tapa::streams<ap_uint<512>, 5> query_fifo("query_fifo");
    tapa::streams<tapa::vec_t<ap_uint<32>, MEM_LANES>, MEM_DOC_CHANNELS> doc_half_fifo("doc_half_fifo");
    tapa::streams<tapa::vec_t<ap_uint<32>, 16>, 4> doc_fifo("doc_fifo");
    // Depth 8: the idf and tf_weight branches have different pipeline latencies; depth 2 deadlocks.
    tapa::streams<tapa::vec_t<ap_uint<8>, 16>, 4, 8> f_fifo("f_fifo");
    tapa::streams<tapa::vec_t<float, 16>, 4, 8> idf_fifo("idf_fifo");
    tapa::streams<tapa::vec_t<float, 16>, 4, 8> tf_weight_fifo("tf_weight_fifo");
    tapa::streams<tapa::vec_t<float, 16>, 4> score_psum_fifo("score_psum_fifo");
    tapa::streams<tapa::vec_t<float, 16>, 4, 4> score_out_fifo("score_out_fifo");
    tapa::streams<int, 4> score_count_fifo("score_count_fifo");
    tapa::stream<tapa::vec_t<float, 16>> score_merged_fifo("score_merged_fifo");
    tapa::stream<tapa::vec_t<int, 16>> topk_id_fifo("topk_id_fifo");
    tapa::streams<tapa::vec_t<int, MEM_LANES>, HALF_CHANNELS> topk_id_half_fifo("topk_id_half_fifo");

    tapa::task()
        .invoke<tapa::join, HALF_CHANNELS>(
            read_df, df_buffer, df_half_fifo
        )
        .invoke<tapa::join>(
            merge_df, df_half_fifo, df_fifo
        )
        .invoke<tapa::join>(
            compute_idf, L, df_fifo, idf_chain_fifo
        )
        .invoke<tapa::join, HALF_CHANNELS>(
            read_query, query_bitmap_mem, query_half_fifo
        )
        .invoke<tapa::join>(
            merge_query, query_half_fifo, query_fifo
        )
        .invoke<tapa::join>(
            read_inst, L, inst_mem, inst_fifo
        )
        .invoke<tapa::join, MEM_DOC_CHANNELS>(
            read_doc_dict, L_doc_total, doc_mem, doc_half_fifo
        )
        .invoke<tapa::join, CORE_DOC_CHANNELS>(
            merge_doc_dict, L_doc_total, doc_half_fifo, doc_half_fifo, doc_fifo
        )
        .invoke<tapa::join, 4>(
            bm25_core, idf_chain_fifo, idf_chain_fifo, inst_fifo, inst_fifo, inst_fifo_out, tf_count_fifo, query_fifo, query_fifo, doc_fifo, idf_fifo, f_fifo
        )
        .invoke<tapa::join>(black_hole_float_vec, idf_chain_fifo)
        .invoke<tapa::join>(black_hole_ap_uint512, query_fifo)
        .invoke<tapa::join>(black_hold_int, inst_fifo)
        .invoke<tapa::join, 4>(
            bm25_tf_weight, tf_count_fifo, mul_count_fifo, f_fifo, tf_weight_fifo
        )
        .invoke<tapa::join, 4>(
            bm25_score_mul, mul_count_fifo, idf_fifo, tf_weight_fifo, score_psum_fifo
        )
        .invoke<tapa::join, 4>(
            bm25_score_acc, inst_fifo_out, score_psum_fifo, score_out_fifo, score_count_fifo
        )
        .invoke<tapa::join>(
            merge_score, score_count_fifo, score_out_fifo, score_merged_fifo
        )
        .invoke<tapa::join>(
            topk_parallel_cmp, L, 1, score_merged_fifo, topk_id_fifo
        )
        .invoke<tapa::join>(
            split_id, 1, topk_id_fifo, topk_id_half_fifo
        )
        .invoke<tapa::join, HALF_CHANNELS>(
            write_id, 1, topk_id_mem, topk_id_half_fifo
        );
       
}

#endif // __INDEXER_V_H__
