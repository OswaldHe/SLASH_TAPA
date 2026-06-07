#include <cstdint>
#include <tapa.h>

using float_vec_t = tapa::vec_t<float, 8>;

void Add(tapa::istream<float_vec_t>& a, tapa::istream<float_vec_t>& b,
         tapa::ostream<float_vec_t>& c, uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    #pragma HLS pipeline II=1
    auto a_reg = a.read();
    auto b_reg = b.read();
    float_vec_t c_reg;
    for (int j = 0; j < 8; ++j) {
      c_reg[j] = a_reg[j] + b_reg[j];
    }
    c.write(c_reg);
  }
}

void Mmap2Stream(tapa::async_mmap<float_vec_t>& mmap, uint64_t n,
                 tapa::ostream<float_vec_t>& stream) {
    for(int i_req = 0, i_resp = 0; i_resp < n;){
        #pragma HLS pipeline II=1
        if((i_req < n) & !mmap.read_addr.full()){
            mmap.read_addr.try_write(i_req);
            ++i_req;
        }
        if(!mmap.read_data.empty()){
            float_vec_t tmp;
            mmap.read_data.try_read(tmp);
            stream.write(tmp);
            ++i_resp;
        }
    }
}

void Stream2Mmap(tapa::istream<float_vec_t>& stream, tapa::async_mmap<float_vec_t>& mmap,
                 uint64_t n) {
    for(int i_req = 0, i_resp = 0; i_resp < n;){
        #pragma HLS pipeline II=1
        if((i_req < n) & !stream.empty() & !mmap.write_addr.full() & !mmap.write_data.full()){
            mmap.write_addr.try_write(i_req);
            float_vec_t tmp; stream.try_read(tmp);
            mmap.write_data.try_write(tmp);
            ++i_req;
        }
        bool success = false;
        auto resp = mmap.write_resp.read(success);
        if(success){
            i_resp += unsigned(resp)+1;
        }
    }
}

void VecAdd(tapa::mmap<float_vec_t> a, tapa::mmap<float_vec_t> b,
            tapa::mmap<float_vec_t> c, uint64_t n) {
  tapa::stream<float_vec_t> a_q("a");
  tapa::stream<float_vec_t> b_q("b");
  tapa::stream<float_vec_t> c_q("c");

  tapa::task()
      .invoke(Mmap2Stream, a, n, a_q)
      .invoke(Mmap2Stream, b, n, b_q)
      .invoke(Add, a_q, b_q, c_q, n)
      .invoke(Stream2Mmap, c_q, c, n);
}