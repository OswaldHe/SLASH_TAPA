#include <cstdint>
#include <tapa.h>

void Add(tapa::istream<float>& a, tapa::istream<float>& b,
         tapa::ostream<float>& c, uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    #pragma HLS pipeline II=1
    auto a_reg = a.read();
    auto b_reg = b.read();
    c.write(a_reg + b_reg);
  }
}

void Mmap2Stream(tapa::async_mmap<float>& mmap, uint64_t n,
                 tapa::ostream<float>& stream) {
    for(int i_req = 0, i_resp = 0; i_resp < n;){
        #pragma HLS pipeline II=1
        if((i_req < n) & !mmap.read_addr.full()){
            mmap.read_addr.try_write(i_req);
            ++i_req;
        }
        if(!mmap.read_data.empty()){
            float tmp;
            mmap.read_data.try_read(tmp);
            stream.write(tmp);
            ++i_resp;
        }
    }
}

void Stream2Mmap(tapa::istream<float>& stream, tapa::async_mmap<float>& mmap,
                 uint64_t n) {
    for(int i_req = 0, i_resp = 0; i_resp < n;){
        #pragma HLS pipeline II=1
        if((i_req < n) & !stream.empty() & !mmap.write_addr.full() & !mmap.write_data.full()){
            mmap.write_addr.try_write(i_req);
            float tmp; stream.try_read(tmp);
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

void VecAdd(tapa::mmap<float> a, tapa::mmap<float> b,
            tapa::mmap<float> c, uint64_t n) {
  tapa::stream<float> a_q("a");
  tapa::stream<float> b_q("b");
  tapa::stream<float> c_q("c");

  tapa::task()
      .invoke(Mmap2Stream, a, n, a_q)
      .invoke(Mmap2Stream, b, n, b_q)
      .invoke(Add, a_q, b_q, c_q, n)
      .invoke(Stream2Mmap, c_q, c, n);
}