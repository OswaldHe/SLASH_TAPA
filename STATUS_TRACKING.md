05/15/26 SLASH bundle shipped
05/28/26 Install and encounter missing qdma driver bugs
05/29/26 Fixed and SLASH is successfully installed
05/30/26 RTL and HBM exampled validated
05/30/26 HLS/RTL hybrid vector add example bug
06/04/26 Debugging the example and fix HBM clock timing degradation
06/04/26 HLS example fixed
    - SLASH programmable clock only start when flashing the pdi
    - TAPA rely on the reset signal from the user clock to initialize status registers
    - FIFO will keep stall since it will always be X
06/05/26 Async MMAP for burst HBM access with HLS/RTL hybrid
06/07/26 256-bit HBM access per channel for vector add
06/08/26 Bind AXI to HBM VNOC. SegmentFault issue due to the VNOC constraint
    - Runtime adjustable user clock, but there is no safeguard on timing closure
    - Output error starts at 8M floats due to HBM clock timing failure.
06/09/26 Migrate BM25 HLS/RTL example. Found BAR register inconsistency error
06/09/26 Update BAR address. The kernel still stuck.
