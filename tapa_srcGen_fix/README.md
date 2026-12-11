## 1. Environment
1) **Git dev branch commit** 7a528701c3f17506e5c645399b8b57c82d39632f (https://github.com/Xilinx/SLASH/tree/7a528701c3f17506e5c645399b8b57c82d39632f)
2) **Tools:** Vivado/Vitis 2025.1

## 2. Files updated for this workaround / fix
#### 1) increased width from 8 to 12 for (C_S_AXI_CONTROL_ADDR_WIDTH = 12)
- tapa_srcGen_fix/rtl/indexer_top.v
#### 2) remapping to regions which don't have SLASH bug (for details refer to: https://github.com/Xilinx/SLASH/issues/226)
- tapa_srcGen_fix/rtl/indexer_top_control_s_axi.v
#### 3)  mirroring the address remappings
- tapa_srcGen_fix/bm25_vrt_host.cpp


## Tapa kernel build steps
#### 1) Build the SLASH static shell from **Git dev branch commit** 7a528701c3f17506e5c645399b8b57c82d39632f and install it on your server
- For instructions refer to https://slash-fpga.readthedocs.io/en/latest/howto/install-from-packages.html
#### 2) Build the TAPA design kernel
```bash
unzip tapa_srcGen_fix.zip
cd tapa_srcGen_fix
cmake -B build -S . -G Ninja
cmake --build build 
```
#### 3) Build the vbin
```bash
cmake --build build --target indexer_top_hw
```
#### 4) Run the TAPA design kernel (ensure to replace c3:00 below with your card's BDF)
```bash
cd build
./indexer_top_host c3:00 indexer_top_hw.vbin
```
