module indexer_top_fsm(  ap_clk,
  ap_rst_n,
  ap_start,
  ap_ready,
  ap_done,
  ap_idle,
  L,
  L_doc_total,
  df_buffer_0,
  df_buffer_1,
  doc_mem_0,
  doc_mem_1,
  doc_mem_2,
  doc_mem_3,
  doc_mem_4,
  doc_mem_5,
  doc_mem_6,
  doc_mem_7,
  inst_mem,
  query_bitmap_mem_0,
  query_bitmap_mem_1,
  topk_id_mem_0,
  topk_id_mem_1,
  black_hold_int_0__ap_start,
  black_hold_int_0__ap_ready,
  black_hold_int_0__ap_done,
  black_hold_int_0__ap_idle,
  black_hole_ap_uint512_0__ap_start,
  black_hole_ap_uint512_0__ap_ready,
  black_hole_ap_uint512_0__ap_done,
  black_hole_ap_uint512_0__ap_idle,
  black_hole_int_vec_0__ap_start,
  black_hole_int_vec_0__ap_ready,
  black_hole_int_vec_0__ap_done,
  black_hole_int_vec_0__ap_idle,
  bm25_core_0__ap_start,
  bm25_core_0__ap_ready,
  bm25_core_0__ap_done,
  bm25_core_0__ap_idle,
  bm25_core_1__ap_start,
  bm25_core_1__ap_ready,
  bm25_core_1__ap_done,
  bm25_core_1__ap_idle,
  bm25_core_2__ap_start,
  bm25_core_2__ap_ready,
  bm25_core_2__ap_done,
  bm25_core_2__ap_idle,
  bm25_core_3__ap_start,
  bm25_core_3__ap_ready,
  bm25_core_3__ap_done,
  bm25_core_3__ap_idle,
  bm25_idf_0___L__q0,
  bm25_idf_0__ap_start,
  bm25_idf_0__ap_ready,
  bm25_idf_0__ap_done,
  bm25_idf_0__ap_idle,
  bm25_idf_1___L__q0,
  bm25_idf_1__ap_start,
  bm25_idf_1__ap_ready,
  bm25_idf_1__ap_done,
  bm25_idf_1__ap_idle,
  bm25_idf_2___L__q0,
  bm25_idf_2__ap_start,
  bm25_idf_2__ap_ready,
  bm25_idf_2__ap_done,
  bm25_idf_2__ap_idle,
  bm25_idf_3___L__q0,
  bm25_idf_3__ap_start,
  bm25_idf_3__ap_ready,
  bm25_idf_3__ap_done,
  bm25_idf_3__ap_idle,
  bm25_score_acc_0__ap_start,
  bm25_score_acc_0__ap_ready,
  bm25_score_acc_0__ap_done,
  bm25_score_acc_0__ap_idle,
  bm25_score_acc_1__ap_start,
  bm25_score_acc_1__ap_ready,
  bm25_score_acc_1__ap_done,
  bm25_score_acc_1__ap_idle,
  bm25_score_acc_2__ap_start,
  bm25_score_acc_2__ap_ready,
  bm25_score_acc_2__ap_done,
  bm25_score_acc_2__ap_idle,
  bm25_score_acc_3__ap_start,
  bm25_score_acc_3__ap_ready,
  bm25_score_acc_3__ap_done,
  bm25_score_acc_3__ap_idle,
  bm25_score_mul_0__ap_start,
  bm25_score_mul_0__ap_ready,
  bm25_score_mul_0__ap_done,
  bm25_score_mul_0__ap_idle,
  bm25_score_mul_1__ap_start,
  bm25_score_mul_1__ap_ready,
  bm25_score_mul_1__ap_done,
  bm25_score_mul_1__ap_idle,
  bm25_score_mul_2__ap_start,
  bm25_score_mul_2__ap_ready,
  bm25_score_mul_2__ap_done,
  bm25_score_mul_2__ap_idle,
  bm25_score_mul_3__ap_start,
  bm25_score_mul_3__ap_ready,
  bm25_score_mul_3__ap_done,
  bm25_score_mul_3__ap_idle,
  bm25_tf_weight_0__ap_start,
  bm25_tf_weight_0__ap_ready,
  bm25_tf_weight_0__ap_done,
  bm25_tf_weight_0__ap_idle,
  bm25_tf_weight_1__ap_start,
  bm25_tf_weight_1__ap_ready,
  bm25_tf_weight_1__ap_done,
  bm25_tf_weight_1__ap_idle,
  bm25_tf_weight_2__ap_start,
  bm25_tf_weight_2__ap_ready,
  bm25_tf_weight_2__ap_done,
  bm25_tf_weight_2__ap_idle,
  bm25_tf_weight_3__ap_start,
  bm25_tf_weight_3__ap_ready,
  bm25_tf_weight_3__ap_done,
  bm25_tf_weight_3__ap_idle,
  merge_df_0__ap_start,
  merge_df_0__ap_ready,
  merge_df_0__ap_done,
  merge_df_0__ap_idle,
  merge_doc_dict_0___L_doc_total__q0,
  merge_doc_dict_0__ap_start,
  merge_doc_dict_0__ap_ready,
  merge_doc_dict_0__ap_done,
  merge_doc_dict_0__ap_idle,
  merge_doc_dict_1___L_doc_total__q0,
  merge_doc_dict_1__ap_start,
  merge_doc_dict_1__ap_ready,
  merge_doc_dict_1__ap_done,
  merge_doc_dict_1__ap_idle,
  merge_doc_dict_2___L_doc_total__q0,
  merge_doc_dict_2__ap_start,
  merge_doc_dict_2__ap_ready,
  merge_doc_dict_2__ap_done,
  merge_doc_dict_2__ap_idle,
  merge_doc_dict_3___L_doc_total__q0,
  merge_doc_dict_3__ap_start,
  merge_doc_dict_3__ap_ready,
  merge_doc_dict_3__ap_done,
  merge_doc_dict_3__ap_idle,
  merge_query_0__ap_start,
  merge_query_0__ap_ready,
  merge_query_0__ap_done,
  merge_query_0__ap_idle,
  merge_score_0__ap_start,
  merge_score_0__ap_ready,
  merge_score_0__ap_done,
  merge_score_0__ap_idle,
  read_df_0___df_buffer_0__q0,
  read_df_0__ap_start,
  read_df_0__ap_ready,
  read_df_0__ap_done,
  read_df_0__ap_idle,
  read_df_1___df_buffer_1__q0,
  read_df_1__ap_start,
  read_df_1__ap_ready,
  read_df_1__ap_done,
  read_df_1__ap_idle,
  read_doc_dict_0___L_doc_total__q0,
  read_doc_dict_0___doc_mem_0__q0,
  read_doc_dict_0__ap_start,
  read_doc_dict_0__ap_ready,
  read_doc_dict_0__ap_done,
  read_doc_dict_0__ap_idle,
  read_doc_dict_1___L_doc_total__q0,
  read_doc_dict_1___doc_mem_1__q0,
  read_doc_dict_1__ap_start,
  read_doc_dict_1__ap_ready,
  read_doc_dict_1__ap_done,
  read_doc_dict_1__ap_idle,
  read_doc_dict_2___L_doc_total__q0,
  read_doc_dict_2___doc_mem_2__q0,
  read_doc_dict_2__ap_start,
  read_doc_dict_2__ap_ready,
  read_doc_dict_2__ap_done,
  read_doc_dict_2__ap_idle,
  read_doc_dict_3___L_doc_total__q0,
  read_doc_dict_3___doc_mem_3__q0,
  read_doc_dict_3__ap_start,
  read_doc_dict_3__ap_ready,
  read_doc_dict_3__ap_done,
  read_doc_dict_3__ap_idle,
  read_doc_dict_4___L_doc_total__q0,
  read_doc_dict_4___doc_mem_4__q0,
  read_doc_dict_4__ap_start,
  read_doc_dict_4__ap_ready,
  read_doc_dict_4__ap_done,
  read_doc_dict_4__ap_idle,
  read_doc_dict_5___L_doc_total__q0,
  read_doc_dict_5___doc_mem_5__q0,
  read_doc_dict_5__ap_start,
  read_doc_dict_5__ap_ready,
  read_doc_dict_5__ap_done,
  read_doc_dict_5__ap_idle,
  read_doc_dict_6___L_doc_total__q0,
  read_doc_dict_6___doc_mem_6__q0,
  read_doc_dict_6__ap_start,
  read_doc_dict_6__ap_ready,
  read_doc_dict_6__ap_done,
  read_doc_dict_6__ap_idle,
  read_doc_dict_7___L_doc_total__q0,
  read_doc_dict_7___doc_mem_7__q0,
  read_doc_dict_7__ap_start,
  read_doc_dict_7__ap_ready,
  read_doc_dict_7__ap_done,
  read_doc_dict_7__ap_idle,
  read_inst_0___L__q0,
  read_inst_0___inst_mem__q0,
  read_inst_0__ap_start,
  read_inst_0__ap_ready,
  read_inst_0__ap_done,
  read_inst_0__ap_idle,
  read_query_0___query_bitmap_mem_0__q0,
  read_query_0__ap_start,
  read_query_0__ap_ready,
  read_query_0__ap_done,
  read_query_0__ap_idle,
  read_query_1___query_bitmap_mem_1__q0,
  read_query_1__ap_start,
  read_query_1__ap_ready,
  read_query_1__ap_done,
  read_query_1__ap_idle,
  split_id_0__ap_start,
  split_id_0__ap_ready,
  split_id_0__ap_done,
  split_id_0__ap_idle,
  topk_parallel_cmp_0___L__q0,
  topk_parallel_cmp_0__ap_start,
  topk_parallel_cmp_0__ap_ready,
  topk_parallel_cmp_0__ap_done,
  topk_parallel_cmp_0__ap_idle,
  write_id_0___topk_id_mem_0__q0,
  write_id_0__ap_start,
  write_id_0__ap_ready,
  write_id_0__ap_done,
  write_id_0__ap_idle,
  write_id_1___topk_id_mem_1__q0,
  write_id_1__ap_start,
  write_id_1__ap_ready,
  write_id_1__ap_done,
  write_id_1__ap_idle);
  input ap_clk;
  input ap_rst_n;
  input ap_start;
  output ap_ready;
  output ap_done;
  output ap_idle;
  wire black_hold_int_0__ap_start_global__q0;
  assign black_hold_int_0__ap_start_global__q0 = ap_start__q0;
  wire black_hold_int_0__is_done__q0;
  assign black_hold_int_0__is_done__q0 = (black_hold_int_0__state == 2'b10);
  wire black_hold_int_0__ap_done_global__q0;
  assign black_hold_int_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    black_hold_int_0__state <= 2'b00;
  end else begin
    if(black_hold_int_0__state == 2'b00) begin
      if(black_hold_int_0__ap_start_global__q0) begin
        black_hold_int_0__state <= 2'b01;
      end 
    end 
    if(black_hold_int_0__state == 2'b01) begin
      if(black_hold_int_0__ap_ready) begin
        if(black_hold_int_0__ap_done) begin
          black_hold_int_0__state <= 2'b10;
        end else begin
          black_hold_int_0__state <= 2'b11;
        end
      end 
    end 
    if(black_hold_int_0__state == 2'b11) begin
      if(black_hold_int_0__ap_done) begin
        black_hold_int_0__state <= 2'b10;
      end 
    end 
    if(black_hold_int_0__state == 2'b10) begin
      if(black_hold_int_0__ap_done_global__q0) begin
        black_hold_int_0__state <= 2'b00;
      end 
    end 
  end
end
  assign black_hold_int_0__ap_start = (black_hold_int_0__state == 2'b01);
  wire black_hold_int_0__ap_start;
  wire black_hold_int_0__ap_ready;
  wire black_hold_int_0__ap_done;
  wire black_hold_int_0__ap_idle;
  reg [1:0] black_hold_int_0__state;
  wire black_hole_ap_uint512_0__ap_start_global__q0;
  assign black_hole_ap_uint512_0__ap_start_global__q0 = ap_start__q0;
  wire black_hole_ap_uint512_0__is_done__q0;
  assign black_hole_ap_uint512_0__is_done__q0 = (black_hole_ap_uint512_0__state == 2'b10);
  wire black_hole_ap_uint512_0__ap_done_global__q0;
  assign black_hole_ap_uint512_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    black_hole_ap_uint512_0__state <= 2'b00;
  end else begin
    if(black_hole_ap_uint512_0__state == 2'b00) begin
      if(black_hole_ap_uint512_0__ap_start_global__q0) begin
        black_hole_ap_uint512_0__state <= 2'b01;
      end 
    end 
    if(black_hole_ap_uint512_0__state == 2'b01) begin
      if(black_hole_ap_uint512_0__ap_ready) begin
        if(black_hole_ap_uint512_0__ap_done) begin
          black_hole_ap_uint512_0__state <= 2'b10;
        end else begin
          black_hole_ap_uint512_0__state <= 2'b11;
        end
      end 
    end 
    if(black_hole_ap_uint512_0__state == 2'b11) begin
      if(black_hole_ap_uint512_0__ap_done) begin
        black_hole_ap_uint512_0__state <= 2'b10;
      end 
    end 
    if(black_hole_ap_uint512_0__state == 2'b10) begin
      if(black_hole_ap_uint512_0__ap_done_global__q0) begin
        black_hole_ap_uint512_0__state <= 2'b00;
      end 
    end 
  end
end
  assign black_hole_ap_uint512_0__ap_start = (black_hole_ap_uint512_0__state == 2'b01);
  wire black_hole_ap_uint512_0__ap_start;
  wire black_hole_ap_uint512_0__ap_ready;
  wire black_hole_ap_uint512_0__ap_done;
  wire black_hole_ap_uint512_0__ap_idle;
  reg [1:0] black_hole_ap_uint512_0__state;
  wire black_hole_int_vec_0__ap_start_global__q0;
  assign black_hole_int_vec_0__ap_start_global__q0 = ap_start__q0;
  wire black_hole_int_vec_0__is_done__q0;
  assign black_hole_int_vec_0__is_done__q0 = (black_hole_int_vec_0__state == 2'b10);
  wire black_hole_int_vec_0__ap_done_global__q0;
  assign black_hole_int_vec_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    black_hole_int_vec_0__state <= 2'b00;
  end else begin
    if(black_hole_int_vec_0__state == 2'b00) begin
      if(black_hole_int_vec_0__ap_start_global__q0) begin
        black_hole_int_vec_0__state <= 2'b01;
      end 
    end 
    if(black_hole_int_vec_0__state == 2'b01) begin
      if(black_hole_int_vec_0__ap_ready) begin
        if(black_hole_int_vec_0__ap_done) begin
          black_hole_int_vec_0__state <= 2'b10;
        end else begin
          black_hole_int_vec_0__state <= 2'b11;
        end
      end 
    end 
    if(black_hole_int_vec_0__state == 2'b11) begin
      if(black_hole_int_vec_0__ap_done) begin
        black_hole_int_vec_0__state <= 2'b10;
      end 
    end 
    if(black_hole_int_vec_0__state == 2'b10) begin
      if(black_hole_int_vec_0__ap_done_global__q0) begin
        black_hole_int_vec_0__state <= 2'b00;
      end 
    end 
  end
end
  assign black_hole_int_vec_0__ap_start = (black_hole_int_vec_0__state == 2'b01);
  wire black_hole_int_vec_0__ap_start;
  wire black_hole_int_vec_0__ap_ready;
  wire black_hole_int_vec_0__ap_done;
  wire black_hole_int_vec_0__ap_idle;
  reg [1:0] black_hole_int_vec_0__state;
  wire bm25_core_0__ap_start_global__q0;
  assign bm25_core_0__ap_start_global__q0 = ap_start__q0;
  wire bm25_core_0__is_done__q0;
  assign bm25_core_0__is_done__q0 = (bm25_core_0__state == 2'b10);
  wire bm25_core_0__ap_done_global__q0;
  assign bm25_core_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_core_0__state <= 2'b00;
  end else begin
    if(bm25_core_0__state == 2'b00) begin
      if(bm25_core_0__ap_start_global__q0) begin
        bm25_core_0__state <= 2'b01;
      end 
    end 
    if(bm25_core_0__state == 2'b01) begin
      if(bm25_core_0__ap_ready) begin
        if(bm25_core_0__ap_done) begin
          bm25_core_0__state <= 2'b10;
        end else begin
          bm25_core_0__state <= 2'b11;
        end
      end 
    end 
    if(bm25_core_0__state == 2'b11) begin
      if(bm25_core_0__ap_done) begin
        bm25_core_0__state <= 2'b10;
      end 
    end 
    if(bm25_core_0__state == 2'b10) begin
      if(bm25_core_0__ap_done_global__q0) begin
        bm25_core_0__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_core_0__ap_start = (bm25_core_0__state == 2'b01);
  wire bm25_core_0__ap_start;
  wire bm25_core_0__ap_ready;
  wire bm25_core_0__ap_done;
  wire bm25_core_0__ap_idle;
  reg [1:0] bm25_core_0__state;
  wire bm25_core_1__ap_start_global__q0;
  assign bm25_core_1__ap_start_global__q0 = ap_start__q0;
  wire bm25_core_1__is_done__q0;
  assign bm25_core_1__is_done__q0 = (bm25_core_1__state == 2'b10);
  wire bm25_core_1__ap_done_global__q0;
  assign bm25_core_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_core_1__state <= 2'b00;
  end else begin
    if(bm25_core_1__state == 2'b00) begin
      if(bm25_core_1__ap_start_global__q0) begin
        bm25_core_1__state <= 2'b01;
      end 
    end 
    if(bm25_core_1__state == 2'b01) begin
      if(bm25_core_1__ap_ready) begin
        if(bm25_core_1__ap_done) begin
          bm25_core_1__state <= 2'b10;
        end else begin
          bm25_core_1__state <= 2'b11;
        end
      end 
    end 
    if(bm25_core_1__state == 2'b11) begin
      if(bm25_core_1__ap_done) begin
        bm25_core_1__state <= 2'b10;
      end 
    end 
    if(bm25_core_1__state == 2'b10) begin
      if(bm25_core_1__ap_done_global__q0) begin
        bm25_core_1__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_core_1__ap_start = (bm25_core_1__state == 2'b01);
  wire bm25_core_1__ap_start;
  wire bm25_core_1__ap_ready;
  wire bm25_core_1__ap_done;
  wire bm25_core_1__ap_idle;
  reg [1:0] bm25_core_1__state;
  wire bm25_core_2__ap_start_global__q0;
  assign bm25_core_2__ap_start_global__q0 = ap_start__q0;
  wire bm25_core_2__is_done__q0;
  assign bm25_core_2__is_done__q0 = (bm25_core_2__state == 2'b10);
  wire bm25_core_2__ap_done_global__q0;
  assign bm25_core_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_core_2__state <= 2'b00;
  end else begin
    if(bm25_core_2__state == 2'b00) begin
      if(bm25_core_2__ap_start_global__q0) begin
        bm25_core_2__state <= 2'b01;
      end 
    end 
    if(bm25_core_2__state == 2'b01) begin
      if(bm25_core_2__ap_ready) begin
        if(bm25_core_2__ap_done) begin
          bm25_core_2__state <= 2'b10;
        end else begin
          bm25_core_2__state <= 2'b11;
        end
      end 
    end 
    if(bm25_core_2__state == 2'b11) begin
      if(bm25_core_2__ap_done) begin
        bm25_core_2__state <= 2'b10;
      end 
    end 
    if(bm25_core_2__state == 2'b10) begin
      if(bm25_core_2__ap_done_global__q0) begin
        bm25_core_2__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_core_2__ap_start = (bm25_core_2__state == 2'b01);
  wire bm25_core_2__ap_start;
  wire bm25_core_2__ap_ready;
  wire bm25_core_2__ap_done;
  wire bm25_core_2__ap_idle;
  reg [1:0] bm25_core_2__state;
  wire bm25_core_3__ap_start_global__q0;
  assign bm25_core_3__ap_start_global__q0 = ap_start__q0;
  wire bm25_core_3__is_done__q0;
  assign bm25_core_3__is_done__q0 = (bm25_core_3__state == 2'b10);
  wire bm25_core_3__ap_done_global__q0;
  assign bm25_core_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_core_3__state <= 2'b00;
  end else begin
    if(bm25_core_3__state == 2'b00) begin
      if(bm25_core_3__ap_start_global__q0) begin
        bm25_core_3__state <= 2'b01;
      end 
    end 
    if(bm25_core_3__state == 2'b01) begin
      if(bm25_core_3__ap_ready) begin
        if(bm25_core_3__ap_done) begin
          bm25_core_3__state <= 2'b10;
        end else begin
          bm25_core_3__state <= 2'b11;
        end
      end 
    end 
    if(bm25_core_3__state == 2'b11) begin
      if(bm25_core_3__ap_done) begin
        bm25_core_3__state <= 2'b10;
      end 
    end 
    if(bm25_core_3__state == 2'b10) begin
      if(bm25_core_3__ap_done_global__q0) begin
        bm25_core_3__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_core_3__ap_start = (bm25_core_3__state == 2'b01);
  wire bm25_core_3__ap_start;
  wire bm25_core_3__ap_ready;
  wire bm25_core_3__ap_done;
  wire bm25_core_3__ap_idle;
  reg [1:0] bm25_core_3__state;
  wire [31:0] bm25_idf_0___L__q0;
  assign bm25_idf_0___L__q0 = L;
  wire bm25_idf_0__ap_start_global__q0;
  assign bm25_idf_0__ap_start_global__q0 = ap_start__q0;
  wire bm25_idf_0__is_done__q0;
  assign bm25_idf_0__is_done__q0 = (bm25_idf_0__state == 2'b10);
  wire bm25_idf_0__ap_done_global__q0;
  assign bm25_idf_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_idf_0__state <= 2'b00;
  end else begin
    if(bm25_idf_0__state == 2'b00) begin
      if(bm25_idf_0__ap_start_global__q0) begin
        bm25_idf_0__state <= 2'b01;
      end 
    end 
    if(bm25_idf_0__state == 2'b01) begin
      if(bm25_idf_0__ap_ready) begin
        if(bm25_idf_0__ap_done) begin
          bm25_idf_0__state <= 2'b10;
        end else begin
          bm25_idf_0__state <= 2'b11;
        end
      end 
    end 
    if(bm25_idf_0__state == 2'b11) begin
      if(bm25_idf_0__ap_done) begin
        bm25_idf_0__state <= 2'b10;
      end 
    end 
    if(bm25_idf_0__state == 2'b10) begin
      if(bm25_idf_0__ap_done_global__q0) begin
        bm25_idf_0__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_idf_0__ap_start = (bm25_idf_0__state == 2'b01);
  wire bm25_idf_0__ap_start;
  wire bm25_idf_0__ap_ready;
  wire bm25_idf_0__ap_done;
  wire bm25_idf_0__ap_idle;
  reg [1:0] bm25_idf_0__state;
  wire [31:0] bm25_idf_1___L__q0;
  assign bm25_idf_1___L__q0 = L;
  wire bm25_idf_1__ap_start_global__q0;
  assign bm25_idf_1__ap_start_global__q0 = ap_start__q0;
  wire bm25_idf_1__is_done__q0;
  assign bm25_idf_1__is_done__q0 = (bm25_idf_1__state == 2'b10);
  wire bm25_idf_1__ap_done_global__q0;
  assign bm25_idf_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_idf_1__state <= 2'b00;
  end else begin
    if(bm25_idf_1__state == 2'b00) begin
      if(bm25_idf_1__ap_start_global__q0) begin
        bm25_idf_1__state <= 2'b01;
      end 
    end 
    if(bm25_idf_1__state == 2'b01) begin
      if(bm25_idf_1__ap_ready) begin
        if(bm25_idf_1__ap_done) begin
          bm25_idf_1__state <= 2'b10;
        end else begin
          bm25_idf_1__state <= 2'b11;
        end
      end 
    end 
    if(bm25_idf_1__state == 2'b11) begin
      if(bm25_idf_1__ap_done) begin
        bm25_idf_1__state <= 2'b10;
      end 
    end 
    if(bm25_idf_1__state == 2'b10) begin
      if(bm25_idf_1__ap_done_global__q0) begin
        bm25_idf_1__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_idf_1__ap_start = (bm25_idf_1__state == 2'b01);
  wire bm25_idf_1__ap_start;
  wire bm25_idf_1__ap_ready;
  wire bm25_idf_1__ap_done;
  wire bm25_idf_1__ap_idle;
  reg [1:0] bm25_idf_1__state;
  wire [31:0] bm25_idf_2___L__q0;
  assign bm25_idf_2___L__q0 = L;
  wire bm25_idf_2__ap_start_global__q0;
  assign bm25_idf_2__ap_start_global__q0 = ap_start__q0;
  wire bm25_idf_2__is_done__q0;
  assign bm25_idf_2__is_done__q0 = (bm25_idf_2__state == 2'b10);
  wire bm25_idf_2__ap_done_global__q0;
  assign bm25_idf_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_idf_2__state <= 2'b00;
  end else begin
    if(bm25_idf_2__state == 2'b00) begin
      if(bm25_idf_2__ap_start_global__q0) begin
        bm25_idf_2__state <= 2'b01;
      end 
    end 
    if(bm25_idf_2__state == 2'b01) begin
      if(bm25_idf_2__ap_ready) begin
        if(bm25_idf_2__ap_done) begin
          bm25_idf_2__state <= 2'b10;
        end else begin
          bm25_idf_2__state <= 2'b11;
        end
      end 
    end 
    if(bm25_idf_2__state == 2'b11) begin
      if(bm25_idf_2__ap_done) begin
        bm25_idf_2__state <= 2'b10;
      end 
    end 
    if(bm25_idf_2__state == 2'b10) begin
      if(bm25_idf_2__ap_done_global__q0) begin
        bm25_idf_2__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_idf_2__ap_start = (bm25_idf_2__state == 2'b01);
  wire bm25_idf_2__ap_start;
  wire bm25_idf_2__ap_ready;
  wire bm25_idf_2__ap_done;
  wire bm25_idf_2__ap_idle;
  reg [1:0] bm25_idf_2__state;
  wire [31:0] bm25_idf_3___L__q0;
  assign bm25_idf_3___L__q0 = L;
  wire bm25_idf_3__ap_start_global__q0;
  assign bm25_idf_3__ap_start_global__q0 = ap_start__q0;
  wire bm25_idf_3__is_done__q0;
  assign bm25_idf_3__is_done__q0 = (bm25_idf_3__state == 2'b10);
  wire bm25_idf_3__ap_done_global__q0;
  assign bm25_idf_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_idf_3__state <= 2'b00;
  end else begin
    if(bm25_idf_3__state == 2'b00) begin
      if(bm25_idf_3__ap_start_global__q0) begin
        bm25_idf_3__state <= 2'b01;
      end 
    end 
    if(bm25_idf_3__state == 2'b01) begin
      if(bm25_idf_3__ap_ready) begin
        if(bm25_idf_3__ap_done) begin
          bm25_idf_3__state <= 2'b10;
        end else begin
          bm25_idf_3__state <= 2'b11;
        end
      end 
    end 
    if(bm25_idf_3__state == 2'b11) begin
      if(bm25_idf_3__ap_done) begin
        bm25_idf_3__state <= 2'b10;
      end 
    end 
    if(bm25_idf_3__state == 2'b10) begin
      if(bm25_idf_3__ap_done_global__q0) begin
        bm25_idf_3__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_idf_3__ap_start = (bm25_idf_3__state == 2'b01);
  wire bm25_idf_3__ap_start;
  wire bm25_idf_3__ap_ready;
  wire bm25_idf_3__ap_done;
  wire bm25_idf_3__ap_idle;
  reg [1:0] bm25_idf_3__state;
  wire bm25_score_acc_0__ap_start_global__q0;
  assign bm25_score_acc_0__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_acc_0__is_done__q0;
  assign bm25_score_acc_0__is_done__q0 = (bm25_score_acc_0__state == 2'b10);
  wire bm25_score_acc_0__ap_done_global__q0;
  assign bm25_score_acc_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_acc_0__state <= 2'b00;
  end else begin
    if(bm25_score_acc_0__state == 2'b00) begin
      if(bm25_score_acc_0__ap_start_global__q0) begin
        bm25_score_acc_0__state <= 2'b01;
      end 
    end 
    if(bm25_score_acc_0__state == 2'b01) begin
      if(bm25_score_acc_0__ap_ready) begin
        if(bm25_score_acc_0__ap_done) begin
          bm25_score_acc_0__state <= 2'b10;
        end else begin
          bm25_score_acc_0__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_acc_0__state == 2'b11) begin
      if(bm25_score_acc_0__ap_done) begin
        bm25_score_acc_0__state <= 2'b10;
      end 
    end 
    if(bm25_score_acc_0__state == 2'b10) begin
      if(bm25_score_acc_0__ap_done_global__q0) begin
        bm25_score_acc_0__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_acc_0__ap_start = (bm25_score_acc_0__state == 2'b01);
  wire bm25_score_acc_0__ap_start;
  wire bm25_score_acc_0__ap_ready;
  wire bm25_score_acc_0__ap_done;
  wire bm25_score_acc_0__ap_idle;
  reg [1:0] bm25_score_acc_0__state;
  wire bm25_score_acc_1__ap_start_global__q0;
  assign bm25_score_acc_1__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_acc_1__is_done__q0;
  assign bm25_score_acc_1__is_done__q0 = (bm25_score_acc_1__state == 2'b10);
  wire bm25_score_acc_1__ap_done_global__q0;
  assign bm25_score_acc_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_acc_1__state <= 2'b00;
  end else begin
    if(bm25_score_acc_1__state == 2'b00) begin
      if(bm25_score_acc_1__ap_start_global__q0) begin
        bm25_score_acc_1__state <= 2'b01;
      end 
    end 
    if(bm25_score_acc_1__state == 2'b01) begin
      if(bm25_score_acc_1__ap_ready) begin
        if(bm25_score_acc_1__ap_done) begin
          bm25_score_acc_1__state <= 2'b10;
        end else begin
          bm25_score_acc_1__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_acc_1__state == 2'b11) begin
      if(bm25_score_acc_1__ap_done) begin
        bm25_score_acc_1__state <= 2'b10;
      end 
    end 
    if(bm25_score_acc_1__state == 2'b10) begin
      if(bm25_score_acc_1__ap_done_global__q0) begin
        bm25_score_acc_1__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_acc_1__ap_start = (bm25_score_acc_1__state == 2'b01);
  wire bm25_score_acc_1__ap_start;
  wire bm25_score_acc_1__ap_ready;
  wire bm25_score_acc_1__ap_done;
  wire bm25_score_acc_1__ap_idle;
  reg [1:0] bm25_score_acc_1__state;
  wire bm25_score_acc_2__ap_start_global__q0;
  assign bm25_score_acc_2__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_acc_2__is_done__q0;
  assign bm25_score_acc_2__is_done__q0 = (bm25_score_acc_2__state == 2'b10);
  wire bm25_score_acc_2__ap_done_global__q0;
  assign bm25_score_acc_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_acc_2__state <= 2'b00;
  end else begin
    if(bm25_score_acc_2__state == 2'b00) begin
      if(bm25_score_acc_2__ap_start_global__q0) begin
        bm25_score_acc_2__state <= 2'b01;
      end 
    end 
    if(bm25_score_acc_2__state == 2'b01) begin
      if(bm25_score_acc_2__ap_ready) begin
        if(bm25_score_acc_2__ap_done) begin
          bm25_score_acc_2__state <= 2'b10;
        end else begin
          bm25_score_acc_2__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_acc_2__state == 2'b11) begin
      if(bm25_score_acc_2__ap_done) begin
        bm25_score_acc_2__state <= 2'b10;
      end 
    end 
    if(bm25_score_acc_2__state == 2'b10) begin
      if(bm25_score_acc_2__ap_done_global__q0) begin
        bm25_score_acc_2__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_acc_2__ap_start = (bm25_score_acc_2__state == 2'b01);
  wire bm25_score_acc_2__ap_start;
  wire bm25_score_acc_2__ap_ready;
  wire bm25_score_acc_2__ap_done;
  wire bm25_score_acc_2__ap_idle;
  reg [1:0] bm25_score_acc_2__state;
  wire bm25_score_acc_3__ap_start_global__q0;
  assign bm25_score_acc_3__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_acc_3__is_done__q0;
  assign bm25_score_acc_3__is_done__q0 = (bm25_score_acc_3__state == 2'b10);
  wire bm25_score_acc_3__ap_done_global__q0;
  assign bm25_score_acc_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_acc_3__state <= 2'b00;
  end else begin
    if(bm25_score_acc_3__state == 2'b00) begin
      if(bm25_score_acc_3__ap_start_global__q0) begin
        bm25_score_acc_3__state <= 2'b01;
      end 
    end 
    if(bm25_score_acc_3__state == 2'b01) begin
      if(bm25_score_acc_3__ap_ready) begin
        if(bm25_score_acc_3__ap_done) begin
          bm25_score_acc_3__state <= 2'b10;
        end else begin
          bm25_score_acc_3__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_acc_3__state == 2'b11) begin
      if(bm25_score_acc_3__ap_done) begin
        bm25_score_acc_3__state <= 2'b10;
      end 
    end 
    if(bm25_score_acc_3__state == 2'b10) begin
      if(bm25_score_acc_3__ap_done_global__q0) begin
        bm25_score_acc_3__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_acc_3__ap_start = (bm25_score_acc_3__state == 2'b01);
  wire bm25_score_acc_3__ap_start;
  wire bm25_score_acc_3__ap_ready;
  wire bm25_score_acc_3__ap_done;
  wire bm25_score_acc_3__ap_idle;
  reg [1:0] bm25_score_acc_3__state;
  wire bm25_score_mul_0__ap_start_global__q0;
  assign bm25_score_mul_0__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_mul_0__is_done__q0;
  assign bm25_score_mul_0__is_done__q0 = (bm25_score_mul_0__state == 2'b10);
  wire bm25_score_mul_0__ap_done_global__q0;
  assign bm25_score_mul_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_mul_0__state <= 2'b00;
  end else begin
    if(bm25_score_mul_0__state == 2'b00) begin
      if(bm25_score_mul_0__ap_start_global__q0) begin
        bm25_score_mul_0__state <= 2'b01;
      end 
    end 
    if(bm25_score_mul_0__state == 2'b01) begin
      if(bm25_score_mul_0__ap_ready) begin
        if(bm25_score_mul_0__ap_done) begin
          bm25_score_mul_0__state <= 2'b10;
        end else begin
          bm25_score_mul_0__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_mul_0__state == 2'b11) begin
      if(bm25_score_mul_0__ap_done) begin
        bm25_score_mul_0__state <= 2'b10;
      end 
    end 
    if(bm25_score_mul_0__state == 2'b10) begin
      if(bm25_score_mul_0__ap_done_global__q0) begin
        bm25_score_mul_0__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_mul_0__ap_start = (bm25_score_mul_0__state == 2'b01);
  wire bm25_score_mul_0__ap_start;
  wire bm25_score_mul_0__ap_ready;
  wire bm25_score_mul_0__ap_done;
  wire bm25_score_mul_0__ap_idle;
  reg [1:0] bm25_score_mul_0__state;
  wire bm25_score_mul_1__ap_start_global__q0;
  assign bm25_score_mul_1__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_mul_1__is_done__q0;
  assign bm25_score_mul_1__is_done__q0 = (bm25_score_mul_1__state == 2'b10);
  wire bm25_score_mul_1__ap_done_global__q0;
  assign bm25_score_mul_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_mul_1__state <= 2'b00;
  end else begin
    if(bm25_score_mul_1__state == 2'b00) begin
      if(bm25_score_mul_1__ap_start_global__q0) begin
        bm25_score_mul_1__state <= 2'b01;
      end 
    end 
    if(bm25_score_mul_1__state == 2'b01) begin
      if(bm25_score_mul_1__ap_ready) begin
        if(bm25_score_mul_1__ap_done) begin
          bm25_score_mul_1__state <= 2'b10;
        end else begin
          bm25_score_mul_1__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_mul_1__state == 2'b11) begin
      if(bm25_score_mul_1__ap_done) begin
        bm25_score_mul_1__state <= 2'b10;
      end 
    end 
    if(bm25_score_mul_1__state == 2'b10) begin
      if(bm25_score_mul_1__ap_done_global__q0) begin
        bm25_score_mul_1__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_mul_1__ap_start = (bm25_score_mul_1__state == 2'b01);
  wire bm25_score_mul_1__ap_start;
  wire bm25_score_mul_1__ap_ready;
  wire bm25_score_mul_1__ap_done;
  wire bm25_score_mul_1__ap_idle;
  reg [1:0] bm25_score_mul_1__state;
  wire bm25_score_mul_2__ap_start_global__q0;
  assign bm25_score_mul_2__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_mul_2__is_done__q0;
  assign bm25_score_mul_2__is_done__q0 = (bm25_score_mul_2__state == 2'b10);
  wire bm25_score_mul_2__ap_done_global__q0;
  assign bm25_score_mul_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_mul_2__state <= 2'b00;
  end else begin
    if(bm25_score_mul_2__state == 2'b00) begin
      if(bm25_score_mul_2__ap_start_global__q0) begin
        bm25_score_mul_2__state <= 2'b01;
      end 
    end 
    if(bm25_score_mul_2__state == 2'b01) begin
      if(bm25_score_mul_2__ap_ready) begin
        if(bm25_score_mul_2__ap_done) begin
          bm25_score_mul_2__state <= 2'b10;
        end else begin
          bm25_score_mul_2__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_mul_2__state == 2'b11) begin
      if(bm25_score_mul_2__ap_done) begin
        bm25_score_mul_2__state <= 2'b10;
      end 
    end 
    if(bm25_score_mul_2__state == 2'b10) begin
      if(bm25_score_mul_2__ap_done_global__q0) begin
        bm25_score_mul_2__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_mul_2__ap_start = (bm25_score_mul_2__state == 2'b01);
  wire bm25_score_mul_2__ap_start;
  wire bm25_score_mul_2__ap_ready;
  wire bm25_score_mul_2__ap_done;
  wire bm25_score_mul_2__ap_idle;
  reg [1:0] bm25_score_mul_2__state;
  wire bm25_score_mul_3__ap_start_global__q0;
  assign bm25_score_mul_3__ap_start_global__q0 = ap_start__q0;
  wire bm25_score_mul_3__is_done__q0;
  assign bm25_score_mul_3__is_done__q0 = (bm25_score_mul_3__state == 2'b10);
  wire bm25_score_mul_3__ap_done_global__q0;
  assign bm25_score_mul_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_score_mul_3__state <= 2'b00;
  end else begin
    if(bm25_score_mul_3__state == 2'b00) begin
      if(bm25_score_mul_3__ap_start_global__q0) begin
        bm25_score_mul_3__state <= 2'b01;
      end 
    end 
    if(bm25_score_mul_3__state == 2'b01) begin
      if(bm25_score_mul_3__ap_ready) begin
        if(bm25_score_mul_3__ap_done) begin
          bm25_score_mul_3__state <= 2'b10;
        end else begin
          bm25_score_mul_3__state <= 2'b11;
        end
      end 
    end 
    if(bm25_score_mul_3__state == 2'b11) begin
      if(bm25_score_mul_3__ap_done) begin
        bm25_score_mul_3__state <= 2'b10;
      end 
    end 
    if(bm25_score_mul_3__state == 2'b10) begin
      if(bm25_score_mul_3__ap_done_global__q0) begin
        bm25_score_mul_3__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_score_mul_3__ap_start = (bm25_score_mul_3__state == 2'b01);
  wire bm25_score_mul_3__ap_start;
  wire bm25_score_mul_3__ap_ready;
  wire bm25_score_mul_3__ap_done;
  wire bm25_score_mul_3__ap_idle;
  reg [1:0] bm25_score_mul_3__state;
  wire bm25_tf_weight_0__ap_start_global__q0;
  assign bm25_tf_weight_0__ap_start_global__q0 = ap_start__q0;
  wire bm25_tf_weight_0__is_done__q0;
  assign bm25_tf_weight_0__is_done__q0 = (bm25_tf_weight_0__state == 2'b10);
  wire bm25_tf_weight_0__ap_done_global__q0;
  assign bm25_tf_weight_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_tf_weight_0__state <= 2'b00;
  end else begin
    if(bm25_tf_weight_0__state == 2'b00) begin
      if(bm25_tf_weight_0__ap_start_global__q0) begin
        bm25_tf_weight_0__state <= 2'b01;
      end 
    end 
    if(bm25_tf_weight_0__state == 2'b01) begin
      if(bm25_tf_weight_0__ap_ready) begin
        if(bm25_tf_weight_0__ap_done) begin
          bm25_tf_weight_0__state <= 2'b10;
        end else begin
          bm25_tf_weight_0__state <= 2'b11;
        end
      end 
    end 
    if(bm25_tf_weight_0__state == 2'b11) begin
      if(bm25_tf_weight_0__ap_done) begin
        bm25_tf_weight_0__state <= 2'b10;
      end 
    end 
    if(bm25_tf_weight_0__state == 2'b10) begin
      if(bm25_tf_weight_0__ap_done_global__q0) begin
        bm25_tf_weight_0__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_tf_weight_0__ap_start = (bm25_tf_weight_0__state == 2'b01);
  wire bm25_tf_weight_0__ap_start;
  wire bm25_tf_weight_0__ap_ready;
  wire bm25_tf_weight_0__ap_done;
  wire bm25_tf_weight_0__ap_idle;
  reg [1:0] bm25_tf_weight_0__state;
  wire bm25_tf_weight_1__ap_start_global__q0;
  assign bm25_tf_weight_1__ap_start_global__q0 = ap_start__q0;
  wire bm25_tf_weight_1__is_done__q0;
  assign bm25_tf_weight_1__is_done__q0 = (bm25_tf_weight_1__state == 2'b10);
  wire bm25_tf_weight_1__ap_done_global__q0;
  assign bm25_tf_weight_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_tf_weight_1__state <= 2'b00;
  end else begin
    if(bm25_tf_weight_1__state == 2'b00) begin
      if(bm25_tf_weight_1__ap_start_global__q0) begin
        bm25_tf_weight_1__state <= 2'b01;
      end 
    end 
    if(bm25_tf_weight_1__state == 2'b01) begin
      if(bm25_tf_weight_1__ap_ready) begin
        if(bm25_tf_weight_1__ap_done) begin
          bm25_tf_weight_1__state <= 2'b10;
        end else begin
          bm25_tf_weight_1__state <= 2'b11;
        end
      end 
    end 
    if(bm25_tf_weight_1__state == 2'b11) begin
      if(bm25_tf_weight_1__ap_done) begin
        bm25_tf_weight_1__state <= 2'b10;
      end 
    end 
    if(bm25_tf_weight_1__state == 2'b10) begin
      if(bm25_tf_weight_1__ap_done_global__q0) begin
        bm25_tf_weight_1__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_tf_weight_1__ap_start = (bm25_tf_weight_1__state == 2'b01);
  wire bm25_tf_weight_1__ap_start;
  wire bm25_tf_weight_1__ap_ready;
  wire bm25_tf_weight_1__ap_done;
  wire bm25_tf_weight_1__ap_idle;
  reg [1:0] bm25_tf_weight_1__state;
  wire bm25_tf_weight_2__ap_start_global__q0;
  assign bm25_tf_weight_2__ap_start_global__q0 = ap_start__q0;
  wire bm25_tf_weight_2__is_done__q0;
  assign bm25_tf_weight_2__is_done__q0 = (bm25_tf_weight_2__state == 2'b10);
  wire bm25_tf_weight_2__ap_done_global__q0;
  assign bm25_tf_weight_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_tf_weight_2__state <= 2'b00;
  end else begin
    if(bm25_tf_weight_2__state == 2'b00) begin
      if(bm25_tf_weight_2__ap_start_global__q0) begin
        bm25_tf_weight_2__state <= 2'b01;
      end 
    end 
    if(bm25_tf_weight_2__state == 2'b01) begin
      if(bm25_tf_weight_2__ap_ready) begin
        if(bm25_tf_weight_2__ap_done) begin
          bm25_tf_weight_2__state <= 2'b10;
        end else begin
          bm25_tf_weight_2__state <= 2'b11;
        end
      end 
    end 
    if(bm25_tf_weight_2__state == 2'b11) begin
      if(bm25_tf_weight_2__ap_done) begin
        bm25_tf_weight_2__state <= 2'b10;
      end 
    end 
    if(bm25_tf_weight_2__state == 2'b10) begin
      if(bm25_tf_weight_2__ap_done_global__q0) begin
        bm25_tf_weight_2__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_tf_weight_2__ap_start = (bm25_tf_weight_2__state == 2'b01);
  wire bm25_tf_weight_2__ap_start;
  wire bm25_tf_weight_2__ap_ready;
  wire bm25_tf_weight_2__ap_done;
  wire bm25_tf_weight_2__ap_idle;
  reg [1:0] bm25_tf_weight_2__state;
  wire bm25_tf_weight_3__ap_start_global__q0;
  assign bm25_tf_weight_3__ap_start_global__q0 = ap_start__q0;
  wire bm25_tf_weight_3__is_done__q0;
  assign bm25_tf_weight_3__is_done__q0 = (bm25_tf_weight_3__state == 2'b10);
  wire bm25_tf_weight_3__ap_done_global__q0;
  assign bm25_tf_weight_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    bm25_tf_weight_3__state <= 2'b00;
  end else begin
    if(bm25_tf_weight_3__state == 2'b00) begin
      if(bm25_tf_weight_3__ap_start_global__q0) begin
        bm25_tf_weight_3__state <= 2'b01;
      end 
    end 
    if(bm25_tf_weight_3__state == 2'b01) begin
      if(bm25_tf_weight_3__ap_ready) begin
        if(bm25_tf_weight_3__ap_done) begin
          bm25_tf_weight_3__state <= 2'b10;
        end else begin
          bm25_tf_weight_3__state <= 2'b11;
        end
      end 
    end 
    if(bm25_tf_weight_3__state == 2'b11) begin
      if(bm25_tf_weight_3__ap_done) begin
        bm25_tf_weight_3__state <= 2'b10;
      end 
    end 
    if(bm25_tf_weight_3__state == 2'b10) begin
      if(bm25_tf_weight_3__ap_done_global__q0) begin
        bm25_tf_weight_3__state <= 2'b00;
      end 
    end 
  end
end
  assign bm25_tf_weight_3__ap_start = (bm25_tf_weight_3__state == 2'b01);
  wire bm25_tf_weight_3__ap_start;
  wire bm25_tf_weight_3__ap_ready;
  wire bm25_tf_weight_3__ap_done;
  wire bm25_tf_weight_3__ap_idle;
  reg [1:0] bm25_tf_weight_3__state;
  wire merge_df_0__ap_start_global__q0;
  assign merge_df_0__ap_start_global__q0 = ap_start__q0;
  wire merge_df_0__is_done__q0;
  assign merge_df_0__is_done__q0 = (merge_df_0__state == 2'b10);
  wire merge_df_0__ap_done_global__q0;
  assign merge_df_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_df_0__state <= 2'b00;
  end else begin
    if(merge_df_0__state == 2'b00) begin
      if(merge_df_0__ap_start_global__q0) begin
        merge_df_0__state <= 2'b01;
      end 
    end 
    if(merge_df_0__state == 2'b01) begin
      if(merge_df_0__ap_ready) begin
        if(merge_df_0__ap_done) begin
          merge_df_0__state <= 2'b10;
        end else begin
          merge_df_0__state <= 2'b11;
        end
      end 
    end 
    if(merge_df_0__state == 2'b11) begin
      if(merge_df_0__ap_done) begin
        merge_df_0__state <= 2'b10;
      end 
    end 
    if(merge_df_0__state == 2'b10) begin
      if(merge_df_0__ap_done_global__q0) begin
        merge_df_0__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_df_0__ap_start = (merge_df_0__state == 2'b01);
  wire merge_df_0__ap_start;
  wire merge_df_0__ap_ready;
  wire merge_df_0__ap_done;
  wire merge_df_0__ap_idle;
  reg [1:0] merge_df_0__state;
  wire [31:0] merge_doc_dict_0___L_doc_total__q0;
  assign merge_doc_dict_0___L_doc_total__q0 = L_doc_total;
  wire merge_doc_dict_0__ap_start_global__q0;
  assign merge_doc_dict_0__ap_start_global__q0 = ap_start__q0;
  wire merge_doc_dict_0__is_done__q0;
  assign merge_doc_dict_0__is_done__q0 = (merge_doc_dict_0__state == 2'b10);
  wire merge_doc_dict_0__ap_done_global__q0;
  assign merge_doc_dict_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_doc_dict_0__state <= 2'b00;
  end else begin
    if(merge_doc_dict_0__state == 2'b00) begin
      if(merge_doc_dict_0__ap_start_global__q0) begin
        merge_doc_dict_0__state <= 2'b01;
      end 
    end 
    if(merge_doc_dict_0__state == 2'b01) begin
      if(merge_doc_dict_0__ap_ready) begin
        if(merge_doc_dict_0__ap_done) begin
          merge_doc_dict_0__state <= 2'b10;
        end else begin
          merge_doc_dict_0__state <= 2'b11;
        end
      end 
    end 
    if(merge_doc_dict_0__state == 2'b11) begin
      if(merge_doc_dict_0__ap_done) begin
        merge_doc_dict_0__state <= 2'b10;
      end 
    end 
    if(merge_doc_dict_0__state == 2'b10) begin
      if(merge_doc_dict_0__ap_done_global__q0) begin
        merge_doc_dict_0__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_doc_dict_0__ap_start = (merge_doc_dict_0__state == 2'b01);
  wire merge_doc_dict_0__ap_start;
  wire merge_doc_dict_0__ap_ready;
  wire merge_doc_dict_0__ap_done;
  wire merge_doc_dict_0__ap_idle;
  reg [1:0] merge_doc_dict_0__state;
  wire [31:0] merge_doc_dict_1___L_doc_total__q0;
  assign merge_doc_dict_1___L_doc_total__q0 = L_doc_total;
  wire merge_doc_dict_1__ap_start_global__q0;
  assign merge_doc_dict_1__ap_start_global__q0 = ap_start__q0;
  wire merge_doc_dict_1__is_done__q0;
  assign merge_doc_dict_1__is_done__q0 = (merge_doc_dict_1__state == 2'b10);
  wire merge_doc_dict_1__ap_done_global__q0;
  assign merge_doc_dict_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_doc_dict_1__state <= 2'b00;
  end else begin
    if(merge_doc_dict_1__state == 2'b00) begin
      if(merge_doc_dict_1__ap_start_global__q0) begin
        merge_doc_dict_1__state <= 2'b01;
      end 
    end 
    if(merge_doc_dict_1__state == 2'b01) begin
      if(merge_doc_dict_1__ap_ready) begin
        if(merge_doc_dict_1__ap_done) begin
          merge_doc_dict_1__state <= 2'b10;
        end else begin
          merge_doc_dict_1__state <= 2'b11;
        end
      end 
    end 
    if(merge_doc_dict_1__state == 2'b11) begin
      if(merge_doc_dict_1__ap_done) begin
        merge_doc_dict_1__state <= 2'b10;
      end 
    end 
    if(merge_doc_dict_1__state == 2'b10) begin
      if(merge_doc_dict_1__ap_done_global__q0) begin
        merge_doc_dict_1__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_doc_dict_1__ap_start = (merge_doc_dict_1__state == 2'b01);
  wire merge_doc_dict_1__ap_start;
  wire merge_doc_dict_1__ap_ready;
  wire merge_doc_dict_1__ap_done;
  wire merge_doc_dict_1__ap_idle;
  reg [1:0] merge_doc_dict_1__state;
  wire [31:0] merge_doc_dict_2___L_doc_total__q0;
  assign merge_doc_dict_2___L_doc_total__q0 = L_doc_total;
  wire merge_doc_dict_2__ap_start_global__q0;
  assign merge_doc_dict_2__ap_start_global__q0 = ap_start__q0;
  wire merge_doc_dict_2__is_done__q0;
  assign merge_doc_dict_2__is_done__q0 = (merge_doc_dict_2__state == 2'b10);
  wire merge_doc_dict_2__ap_done_global__q0;
  assign merge_doc_dict_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_doc_dict_2__state <= 2'b00;
  end else begin
    if(merge_doc_dict_2__state == 2'b00) begin
      if(merge_doc_dict_2__ap_start_global__q0) begin
        merge_doc_dict_2__state <= 2'b01;
      end 
    end 
    if(merge_doc_dict_2__state == 2'b01) begin
      if(merge_doc_dict_2__ap_ready) begin
        if(merge_doc_dict_2__ap_done) begin
          merge_doc_dict_2__state <= 2'b10;
        end else begin
          merge_doc_dict_2__state <= 2'b11;
        end
      end 
    end 
    if(merge_doc_dict_2__state == 2'b11) begin
      if(merge_doc_dict_2__ap_done) begin
        merge_doc_dict_2__state <= 2'b10;
      end 
    end 
    if(merge_doc_dict_2__state == 2'b10) begin
      if(merge_doc_dict_2__ap_done_global__q0) begin
        merge_doc_dict_2__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_doc_dict_2__ap_start = (merge_doc_dict_2__state == 2'b01);
  wire merge_doc_dict_2__ap_start;
  wire merge_doc_dict_2__ap_ready;
  wire merge_doc_dict_2__ap_done;
  wire merge_doc_dict_2__ap_idle;
  reg [1:0] merge_doc_dict_2__state;
  wire [31:0] merge_doc_dict_3___L_doc_total__q0;
  assign merge_doc_dict_3___L_doc_total__q0 = L_doc_total;
  wire merge_doc_dict_3__ap_start_global__q0;
  assign merge_doc_dict_3__ap_start_global__q0 = ap_start__q0;
  wire merge_doc_dict_3__is_done__q0;
  assign merge_doc_dict_3__is_done__q0 = (merge_doc_dict_3__state == 2'b10);
  wire merge_doc_dict_3__ap_done_global__q0;
  assign merge_doc_dict_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_doc_dict_3__state <= 2'b00;
  end else begin
    if(merge_doc_dict_3__state == 2'b00) begin
      if(merge_doc_dict_3__ap_start_global__q0) begin
        merge_doc_dict_3__state <= 2'b01;
      end 
    end 
    if(merge_doc_dict_3__state == 2'b01) begin
      if(merge_doc_dict_3__ap_ready) begin
        if(merge_doc_dict_3__ap_done) begin
          merge_doc_dict_3__state <= 2'b10;
        end else begin
          merge_doc_dict_3__state <= 2'b11;
        end
      end 
    end 
    if(merge_doc_dict_3__state == 2'b11) begin
      if(merge_doc_dict_3__ap_done) begin
        merge_doc_dict_3__state <= 2'b10;
      end 
    end 
    if(merge_doc_dict_3__state == 2'b10) begin
      if(merge_doc_dict_3__ap_done_global__q0) begin
        merge_doc_dict_3__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_doc_dict_3__ap_start = (merge_doc_dict_3__state == 2'b01);
  wire merge_doc_dict_3__ap_start;
  wire merge_doc_dict_3__ap_ready;
  wire merge_doc_dict_3__ap_done;
  wire merge_doc_dict_3__ap_idle;
  reg [1:0] merge_doc_dict_3__state;
  wire merge_query_0__ap_start_global__q0;
  assign merge_query_0__ap_start_global__q0 = ap_start__q0;
  wire merge_query_0__is_done__q0;
  assign merge_query_0__is_done__q0 = (merge_query_0__state == 2'b10);
  wire merge_query_0__ap_done_global__q0;
  assign merge_query_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_query_0__state <= 2'b00;
  end else begin
    if(merge_query_0__state == 2'b00) begin
      if(merge_query_0__ap_start_global__q0) begin
        merge_query_0__state <= 2'b01;
      end 
    end 
    if(merge_query_0__state == 2'b01) begin
      if(merge_query_0__ap_ready) begin
        if(merge_query_0__ap_done) begin
          merge_query_0__state <= 2'b10;
        end else begin
          merge_query_0__state <= 2'b11;
        end
      end 
    end 
    if(merge_query_0__state == 2'b11) begin
      if(merge_query_0__ap_done) begin
        merge_query_0__state <= 2'b10;
      end 
    end 
    if(merge_query_0__state == 2'b10) begin
      if(merge_query_0__ap_done_global__q0) begin
        merge_query_0__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_query_0__ap_start = (merge_query_0__state == 2'b01);
  wire merge_query_0__ap_start;
  wire merge_query_0__ap_ready;
  wire merge_query_0__ap_done;
  wire merge_query_0__ap_idle;
  reg [1:0] merge_query_0__state;
  wire merge_score_0__ap_start_global__q0;
  assign merge_score_0__ap_start_global__q0 = ap_start__q0;
  wire merge_score_0__is_done__q0;
  assign merge_score_0__is_done__q0 = (merge_score_0__state == 2'b10);
  wire merge_score_0__ap_done_global__q0;
  assign merge_score_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    merge_score_0__state <= 2'b00;
  end else begin
    if(merge_score_0__state == 2'b00) begin
      if(merge_score_0__ap_start_global__q0) begin
        merge_score_0__state <= 2'b01;
      end 
    end 
    if(merge_score_0__state == 2'b01) begin
      if(merge_score_0__ap_ready) begin
        if(merge_score_0__ap_done) begin
          merge_score_0__state <= 2'b10;
        end else begin
          merge_score_0__state <= 2'b11;
        end
      end 
    end 
    if(merge_score_0__state == 2'b11) begin
      if(merge_score_0__ap_done) begin
        merge_score_0__state <= 2'b10;
      end 
    end 
    if(merge_score_0__state == 2'b10) begin
      if(merge_score_0__ap_done_global__q0) begin
        merge_score_0__state <= 2'b00;
      end 
    end 
  end
end
  assign merge_score_0__ap_start = (merge_score_0__state == 2'b01);
  wire merge_score_0__ap_start;
  wire merge_score_0__ap_ready;
  wire merge_score_0__ap_done;
  wire merge_score_0__ap_idle;
  reg [1:0] merge_score_0__state;
  wire [63:0] read_df_0___df_buffer_0__q0;
  assign read_df_0___df_buffer_0__q0 = df_buffer_0;
  wire read_df_0__ap_start_global__q0;
  assign read_df_0__ap_start_global__q0 = ap_start__q0;
  wire read_df_0__is_done__q0;
  assign read_df_0__is_done__q0 = (read_df_0__state == 2'b10);
  wire read_df_0__ap_done_global__q0;
  assign read_df_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_df_0__state <= 2'b00;
  end else begin
    if(read_df_0__state == 2'b00) begin
      if(read_df_0__ap_start_global__q0) begin
        read_df_0__state <= 2'b01;
      end 
    end 
    if(read_df_0__state == 2'b01) begin
      if(read_df_0__ap_ready) begin
        if(read_df_0__ap_done) begin
          read_df_0__state <= 2'b10;
        end else begin
          read_df_0__state <= 2'b11;
        end
      end 
    end 
    if(read_df_0__state == 2'b11) begin
      if(read_df_0__ap_done) begin
        read_df_0__state <= 2'b10;
      end 
    end 
    if(read_df_0__state == 2'b10) begin
      if(read_df_0__ap_done_global__q0) begin
        read_df_0__state <= 2'b00;
      end 
    end 
  end
end
  assign read_df_0__ap_start = (read_df_0__state == 2'b01);
  wire read_df_0__ap_start;
  wire read_df_0__ap_ready;
  wire read_df_0__ap_done;
  wire read_df_0__ap_idle;
  reg [1:0] read_df_0__state;
  wire [63:0] read_df_1___df_buffer_1__q0;
  assign read_df_1___df_buffer_1__q0 = df_buffer_1;
  wire read_df_1__ap_start_global__q0;
  assign read_df_1__ap_start_global__q0 = ap_start__q0;
  wire read_df_1__is_done__q0;
  assign read_df_1__is_done__q0 = (read_df_1__state == 2'b10);
  wire read_df_1__ap_done_global__q0;
  assign read_df_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_df_1__state <= 2'b00;
  end else begin
    if(read_df_1__state == 2'b00) begin
      if(read_df_1__ap_start_global__q0) begin
        read_df_1__state <= 2'b01;
      end 
    end 
    if(read_df_1__state == 2'b01) begin
      if(read_df_1__ap_ready) begin
        if(read_df_1__ap_done) begin
          read_df_1__state <= 2'b10;
        end else begin
          read_df_1__state <= 2'b11;
        end
      end 
    end 
    if(read_df_1__state == 2'b11) begin
      if(read_df_1__ap_done) begin
        read_df_1__state <= 2'b10;
      end 
    end 
    if(read_df_1__state == 2'b10) begin
      if(read_df_1__ap_done_global__q0) begin
        read_df_1__state <= 2'b00;
      end 
    end 
  end
end
  assign read_df_1__ap_start = (read_df_1__state == 2'b01);
  wire read_df_1__ap_start;
  wire read_df_1__ap_ready;
  wire read_df_1__ap_done;
  wire read_df_1__ap_idle;
  reg [1:0] read_df_1__state;
  wire [31:0] read_doc_dict_0___L_doc_total__q0;
  assign read_doc_dict_0___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_0___doc_mem_0__q0;
  assign read_doc_dict_0___doc_mem_0__q0 = doc_mem_0;
  wire read_doc_dict_0__ap_start_global__q0;
  assign read_doc_dict_0__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_0__is_done__q0;
  assign read_doc_dict_0__is_done__q0 = (read_doc_dict_0__state == 2'b10);
  wire read_doc_dict_0__ap_done_global__q0;
  assign read_doc_dict_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_0__state <= 2'b00;
  end else begin
    if(read_doc_dict_0__state == 2'b00) begin
      if(read_doc_dict_0__ap_start_global__q0) begin
        read_doc_dict_0__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_0__state == 2'b01) begin
      if(read_doc_dict_0__ap_ready) begin
        if(read_doc_dict_0__ap_done) begin
          read_doc_dict_0__state <= 2'b10;
        end else begin
          read_doc_dict_0__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_0__state == 2'b11) begin
      if(read_doc_dict_0__ap_done) begin
        read_doc_dict_0__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_0__state == 2'b10) begin
      if(read_doc_dict_0__ap_done_global__q0) begin
        read_doc_dict_0__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_0__ap_start = (read_doc_dict_0__state == 2'b01);
  wire read_doc_dict_0__ap_start;
  wire read_doc_dict_0__ap_ready;
  wire read_doc_dict_0__ap_done;
  wire read_doc_dict_0__ap_idle;
  reg [1:0] read_doc_dict_0__state;
  wire [31:0] read_doc_dict_1___L_doc_total__q0;
  assign read_doc_dict_1___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_1___doc_mem_1__q0;
  assign read_doc_dict_1___doc_mem_1__q0 = doc_mem_1;
  wire read_doc_dict_1__ap_start_global__q0;
  assign read_doc_dict_1__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_1__is_done__q0;
  assign read_doc_dict_1__is_done__q0 = (read_doc_dict_1__state == 2'b10);
  wire read_doc_dict_1__ap_done_global__q0;
  assign read_doc_dict_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_1__state <= 2'b00;
  end else begin
    if(read_doc_dict_1__state == 2'b00) begin
      if(read_doc_dict_1__ap_start_global__q0) begin
        read_doc_dict_1__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_1__state == 2'b01) begin
      if(read_doc_dict_1__ap_ready) begin
        if(read_doc_dict_1__ap_done) begin
          read_doc_dict_1__state <= 2'b10;
        end else begin
          read_doc_dict_1__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_1__state == 2'b11) begin
      if(read_doc_dict_1__ap_done) begin
        read_doc_dict_1__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_1__state == 2'b10) begin
      if(read_doc_dict_1__ap_done_global__q0) begin
        read_doc_dict_1__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_1__ap_start = (read_doc_dict_1__state == 2'b01);
  wire read_doc_dict_1__ap_start;
  wire read_doc_dict_1__ap_ready;
  wire read_doc_dict_1__ap_done;
  wire read_doc_dict_1__ap_idle;
  reg [1:0] read_doc_dict_1__state;
  wire [31:0] read_doc_dict_2___L_doc_total__q0;
  assign read_doc_dict_2___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_2___doc_mem_2__q0;
  assign read_doc_dict_2___doc_mem_2__q0 = doc_mem_2;
  wire read_doc_dict_2__ap_start_global__q0;
  assign read_doc_dict_2__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_2__is_done__q0;
  assign read_doc_dict_2__is_done__q0 = (read_doc_dict_2__state == 2'b10);
  wire read_doc_dict_2__ap_done_global__q0;
  assign read_doc_dict_2__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_2__state <= 2'b00;
  end else begin
    if(read_doc_dict_2__state == 2'b00) begin
      if(read_doc_dict_2__ap_start_global__q0) begin
        read_doc_dict_2__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_2__state == 2'b01) begin
      if(read_doc_dict_2__ap_ready) begin
        if(read_doc_dict_2__ap_done) begin
          read_doc_dict_2__state <= 2'b10;
        end else begin
          read_doc_dict_2__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_2__state == 2'b11) begin
      if(read_doc_dict_2__ap_done) begin
        read_doc_dict_2__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_2__state == 2'b10) begin
      if(read_doc_dict_2__ap_done_global__q0) begin
        read_doc_dict_2__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_2__ap_start = (read_doc_dict_2__state == 2'b01);
  wire read_doc_dict_2__ap_start;
  wire read_doc_dict_2__ap_ready;
  wire read_doc_dict_2__ap_done;
  wire read_doc_dict_2__ap_idle;
  reg [1:0] read_doc_dict_2__state;
  wire [31:0] read_doc_dict_3___L_doc_total__q0;
  assign read_doc_dict_3___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_3___doc_mem_3__q0;
  assign read_doc_dict_3___doc_mem_3__q0 = doc_mem_3;
  wire read_doc_dict_3__ap_start_global__q0;
  assign read_doc_dict_3__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_3__is_done__q0;
  assign read_doc_dict_3__is_done__q0 = (read_doc_dict_3__state == 2'b10);
  wire read_doc_dict_3__ap_done_global__q0;
  assign read_doc_dict_3__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_3__state <= 2'b00;
  end else begin
    if(read_doc_dict_3__state == 2'b00) begin
      if(read_doc_dict_3__ap_start_global__q0) begin
        read_doc_dict_3__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_3__state == 2'b01) begin
      if(read_doc_dict_3__ap_ready) begin
        if(read_doc_dict_3__ap_done) begin
          read_doc_dict_3__state <= 2'b10;
        end else begin
          read_doc_dict_3__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_3__state == 2'b11) begin
      if(read_doc_dict_3__ap_done) begin
        read_doc_dict_3__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_3__state == 2'b10) begin
      if(read_doc_dict_3__ap_done_global__q0) begin
        read_doc_dict_3__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_3__ap_start = (read_doc_dict_3__state == 2'b01);
  wire read_doc_dict_3__ap_start;
  wire read_doc_dict_3__ap_ready;
  wire read_doc_dict_3__ap_done;
  wire read_doc_dict_3__ap_idle;
  reg [1:0] read_doc_dict_3__state;
  wire [31:0] read_doc_dict_4___L_doc_total__q0;
  assign read_doc_dict_4___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_4___doc_mem_4__q0;
  assign read_doc_dict_4___doc_mem_4__q0 = doc_mem_4;
  wire read_doc_dict_4__ap_start_global__q0;
  assign read_doc_dict_4__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_4__is_done__q0;
  assign read_doc_dict_4__is_done__q0 = (read_doc_dict_4__state == 2'b10);
  wire read_doc_dict_4__ap_done_global__q0;
  assign read_doc_dict_4__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_4__state <= 2'b00;
  end else begin
    if(read_doc_dict_4__state == 2'b00) begin
      if(read_doc_dict_4__ap_start_global__q0) begin
        read_doc_dict_4__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_4__state == 2'b01) begin
      if(read_doc_dict_4__ap_ready) begin
        if(read_doc_dict_4__ap_done) begin
          read_doc_dict_4__state <= 2'b10;
        end else begin
          read_doc_dict_4__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_4__state == 2'b11) begin
      if(read_doc_dict_4__ap_done) begin
        read_doc_dict_4__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_4__state == 2'b10) begin
      if(read_doc_dict_4__ap_done_global__q0) begin
        read_doc_dict_4__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_4__ap_start = (read_doc_dict_4__state == 2'b01);
  wire read_doc_dict_4__ap_start;
  wire read_doc_dict_4__ap_ready;
  wire read_doc_dict_4__ap_done;
  wire read_doc_dict_4__ap_idle;
  reg [1:0] read_doc_dict_4__state;
  wire [31:0] read_doc_dict_5___L_doc_total__q0;
  assign read_doc_dict_5___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_5___doc_mem_5__q0;
  assign read_doc_dict_5___doc_mem_5__q0 = doc_mem_5;
  wire read_doc_dict_5__ap_start_global__q0;
  assign read_doc_dict_5__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_5__is_done__q0;
  assign read_doc_dict_5__is_done__q0 = (read_doc_dict_5__state == 2'b10);
  wire read_doc_dict_5__ap_done_global__q0;
  assign read_doc_dict_5__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_5__state <= 2'b00;
  end else begin
    if(read_doc_dict_5__state == 2'b00) begin
      if(read_doc_dict_5__ap_start_global__q0) begin
        read_doc_dict_5__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_5__state == 2'b01) begin
      if(read_doc_dict_5__ap_ready) begin
        if(read_doc_dict_5__ap_done) begin
          read_doc_dict_5__state <= 2'b10;
        end else begin
          read_doc_dict_5__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_5__state == 2'b11) begin
      if(read_doc_dict_5__ap_done) begin
        read_doc_dict_5__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_5__state == 2'b10) begin
      if(read_doc_dict_5__ap_done_global__q0) begin
        read_doc_dict_5__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_5__ap_start = (read_doc_dict_5__state == 2'b01);
  wire read_doc_dict_5__ap_start;
  wire read_doc_dict_5__ap_ready;
  wire read_doc_dict_5__ap_done;
  wire read_doc_dict_5__ap_idle;
  reg [1:0] read_doc_dict_5__state;
  wire [31:0] read_doc_dict_6___L_doc_total__q0;
  assign read_doc_dict_6___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_6___doc_mem_6__q0;
  assign read_doc_dict_6___doc_mem_6__q0 = doc_mem_6;
  wire read_doc_dict_6__ap_start_global__q0;
  assign read_doc_dict_6__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_6__is_done__q0;
  assign read_doc_dict_6__is_done__q0 = (read_doc_dict_6__state == 2'b10);
  wire read_doc_dict_6__ap_done_global__q0;
  assign read_doc_dict_6__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_6__state <= 2'b00;
  end else begin
    if(read_doc_dict_6__state == 2'b00) begin
      if(read_doc_dict_6__ap_start_global__q0) begin
        read_doc_dict_6__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_6__state == 2'b01) begin
      if(read_doc_dict_6__ap_ready) begin
        if(read_doc_dict_6__ap_done) begin
          read_doc_dict_6__state <= 2'b10;
        end else begin
          read_doc_dict_6__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_6__state == 2'b11) begin
      if(read_doc_dict_6__ap_done) begin
        read_doc_dict_6__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_6__state == 2'b10) begin
      if(read_doc_dict_6__ap_done_global__q0) begin
        read_doc_dict_6__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_6__ap_start = (read_doc_dict_6__state == 2'b01);
  wire read_doc_dict_6__ap_start;
  wire read_doc_dict_6__ap_ready;
  wire read_doc_dict_6__ap_done;
  wire read_doc_dict_6__ap_idle;
  reg [1:0] read_doc_dict_6__state;
  wire [31:0] read_doc_dict_7___L_doc_total__q0;
  assign read_doc_dict_7___L_doc_total__q0 = L_doc_total;
  wire [63:0] read_doc_dict_7___doc_mem_7__q0;
  assign read_doc_dict_7___doc_mem_7__q0 = doc_mem_7;
  wire read_doc_dict_7__ap_start_global__q0;
  assign read_doc_dict_7__ap_start_global__q0 = ap_start__q0;
  wire read_doc_dict_7__is_done__q0;
  assign read_doc_dict_7__is_done__q0 = (read_doc_dict_7__state == 2'b10);
  wire read_doc_dict_7__ap_done_global__q0;
  assign read_doc_dict_7__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_doc_dict_7__state <= 2'b00;
  end else begin
    if(read_doc_dict_7__state == 2'b00) begin
      if(read_doc_dict_7__ap_start_global__q0) begin
        read_doc_dict_7__state <= 2'b01;
      end 
    end 
    if(read_doc_dict_7__state == 2'b01) begin
      if(read_doc_dict_7__ap_ready) begin
        if(read_doc_dict_7__ap_done) begin
          read_doc_dict_7__state <= 2'b10;
        end else begin
          read_doc_dict_7__state <= 2'b11;
        end
      end 
    end 
    if(read_doc_dict_7__state == 2'b11) begin
      if(read_doc_dict_7__ap_done) begin
        read_doc_dict_7__state <= 2'b10;
      end 
    end 
    if(read_doc_dict_7__state == 2'b10) begin
      if(read_doc_dict_7__ap_done_global__q0) begin
        read_doc_dict_7__state <= 2'b00;
      end 
    end 
  end
end
  assign read_doc_dict_7__ap_start = (read_doc_dict_7__state == 2'b01);
  wire read_doc_dict_7__ap_start;
  wire read_doc_dict_7__ap_ready;
  wire read_doc_dict_7__ap_done;
  wire read_doc_dict_7__ap_idle;
  reg [1:0] read_doc_dict_7__state;
  wire [31:0] read_inst_0___L__q0;
  assign read_inst_0___L__q0 = L;
  wire [63:0] read_inst_0___inst_mem__q0;
  assign read_inst_0___inst_mem__q0 = inst_mem;
  wire read_inst_0__ap_start_global__q0;
  assign read_inst_0__ap_start_global__q0 = ap_start__q0;
  wire read_inst_0__is_done__q0;
  assign read_inst_0__is_done__q0 = (read_inst_0__state == 2'b10);
  wire read_inst_0__ap_done_global__q0;
  assign read_inst_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_inst_0__state <= 2'b00;
  end else begin
    if(read_inst_0__state == 2'b00) begin
      if(read_inst_0__ap_start_global__q0) begin
        read_inst_0__state <= 2'b01;
      end 
    end 
    if(read_inst_0__state == 2'b01) begin
      if(read_inst_0__ap_ready) begin
        if(read_inst_0__ap_done) begin
          read_inst_0__state <= 2'b10;
        end else begin
          read_inst_0__state <= 2'b11;
        end
      end 
    end 
    if(read_inst_0__state == 2'b11) begin
      if(read_inst_0__ap_done) begin
        read_inst_0__state <= 2'b10;
      end 
    end 
    if(read_inst_0__state == 2'b10) begin
      if(read_inst_0__ap_done_global__q0) begin
        read_inst_0__state <= 2'b00;
      end 
    end 
  end
end
  assign read_inst_0__ap_start = (read_inst_0__state == 2'b01);
  wire read_inst_0__ap_start;
  wire read_inst_0__ap_ready;
  wire read_inst_0__ap_done;
  wire read_inst_0__ap_idle;
  reg [1:0] read_inst_0__state;
  wire [63:0] read_query_0___query_bitmap_mem_0__q0;
  assign read_query_0___query_bitmap_mem_0__q0 = query_bitmap_mem_0;
  wire read_query_0__ap_start_global__q0;
  assign read_query_0__ap_start_global__q0 = ap_start__q0;
  wire read_query_0__is_done__q0;
  assign read_query_0__is_done__q0 = (read_query_0__state == 2'b10);
  wire read_query_0__ap_done_global__q0;
  assign read_query_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_query_0__state <= 2'b00;
  end else begin
    if(read_query_0__state == 2'b00) begin
      if(read_query_0__ap_start_global__q0) begin
        read_query_0__state <= 2'b01;
      end 
    end 
    if(read_query_0__state == 2'b01) begin
      if(read_query_0__ap_ready) begin
        if(read_query_0__ap_done) begin
          read_query_0__state <= 2'b10;
        end else begin
          read_query_0__state <= 2'b11;
        end
      end 
    end 
    if(read_query_0__state == 2'b11) begin
      if(read_query_0__ap_done) begin
        read_query_0__state <= 2'b10;
      end 
    end 
    if(read_query_0__state == 2'b10) begin
      if(read_query_0__ap_done_global__q0) begin
        read_query_0__state <= 2'b00;
      end 
    end 
  end
end
  assign read_query_0__ap_start = (read_query_0__state == 2'b01);
  wire read_query_0__ap_start;
  wire read_query_0__ap_ready;
  wire read_query_0__ap_done;
  wire read_query_0__ap_idle;
  reg [1:0] read_query_0__state;
  wire [63:0] read_query_1___query_bitmap_mem_1__q0;
  assign read_query_1___query_bitmap_mem_1__q0 = query_bitmap_mem_1;
  wire read_query_1__ap_start_global__q0;
  assign read_query_1__ap_start_global__q0 = ap_start__q0;
  wire read_query_1__is_done__q0;
  assign read_query_1__is_done__q0 = (read_query_1__state == 2'b10);
  wire read_query_1__ap_done_global__q0;
  assign read_query_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    read_query_1__state <= 2'b00;
  end else begin
    if(read_query_1__state == 2'b00) begin
      if(read_query_1__ap_start_global__q0) begin
        read_query_1__state <= 2'b01;
      end 
    end 
    if(read_query_1__state == 2'b01) begin
      if(read_query_1__ap_ready) begin
        if(read_query_1__ap_done) begin
          read_query_1__state <= 2'b10;
        end else begin
          read_query_1__state <= 2'b11;
        end
      end 
    end 
    if(read_query_1__state == 2'b11) begin
      if(read_query_1__ap_done) begin
        read_query_1__state <= 2'b10;
      end 
    end 
    if(read_query_1__state == 2'b10) begin
      if(read_query_1__ap_done_global__q0) begin
        read_query_1__state <= 2'b00;
      end 
    end 
  end
end
  assign read_query_1__ap_start = (read_query_1__state == 2'b01);
  wire read_query_1__ap_start;
  wire read_query_1__ap_ready;
  wire read_query_1__ap_done;
  wire read_query_1__ap_idle;
  reg [1:0] read_query_1__state;
  wire split_id_0__ap_start_global__q0;
  assign split_id_0__ap_start_global__q0 = ap_start__q0;
  wire split_id_0__is_done__q0;
  assign split_id_0__is_done__q0 = (split_id_0__state == 2'b10);
  wire split_id_0__ap_done_global__q0;
  assign split_id_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    split_id_0__state <= 2'b00;
  end else begin
    if(split_id_0__state == 2'b00) begin
      if(split_id_0__ap_start_global__q0) begin
        split_id_0__state <= 2'b01;
      end 
    end 
    if(split_id_0__state == 2'b01) begin
      if(split_id_0__ap_ready) begin
        if(split_id_0__ap_done) begin
          split_id_0__state <= 2'b10;
        end else begin
          split_id_0__state <= 2'b11;
        end
      end 
    end 
    if(split_id_0__state == 2'b11) begin
      if(split_id_0__ap_done) begin
        split_id_0__state <= 2'b10;
      end 
    end 
    if(split_id_0__state == 2'b10) begin
      if(split_id_0__ap_done_global__q0) begin
        split_id_0__state <= 2'b00;
      end 
    end 
  end
end
  assign split_id_0__ap_start = (split_id_0__state == 2'b01);
  wire split_id_0__ap_start;
  wire split_id_0__ap_ready;
  wire split_id_0__ap_done;
  wire split_id_0__ap_idle;
  reg [1:0] split_id_0__state;
  wire [31:0] topk_parallel_cmp_0___L__q0;
  assign topk_parallel_cmp_0___L__q0 = L;
  wire topk_parallel_cmp_0__ap_start_global__q0;
  assign topk_parallel_cmp_0__ap_start_global__q0 = ap_start__q0;
  wire topk_parallel_cmp_0__is_done__q0;
  assign topk_parallel_cmp_0__is_done__q0 = (topk_parallel_cmp_0__state == 2'b10);
  wire topk_parallel_cmp_0__ap_done_global__q0;
  assign topk_parallel_cmp_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    topk_parallel_cmp_0__state <= 2'b00;
  end else begin
    if(topk_parallel_cmp_0__state == 2'b00) begin
      if(topk_parallel_cmp_0__ap_start_global__q0) begin
        topk_parallel_cmp_0__state <= 2'b01;
      end 
    end 
    if(topk_parallel_cmp_0__state == 2'b01) begin
      if(topk_parallel_cmp_0__ap_ready) begin
        if(topk_parallel_cmp_0__ap_done) begin
          topk_parallel_cmp_0__state <= 2'b10;
        end else begin
          topk_parallel_cmp_0__state <= 2'b11;
        end
      end 
    end 
    if(topk_parallel_cmp_0__state == 2'b11) begin
      if(topk_parallel_cmp_0__ap_done) begin
        topk_parallel_cmp_0__state <= 2'b10;
      end 
    end 
    if(topk_parallel_cmp_0__state == 2'b10) begin
      if(topk_parallel_cmp_0__ap_done_global__q0) begin
        topk_parallel_cmp_0__state <= 2'b00;
      end 
    end 
  end
end
  assign topk_parallel_cmp_0__ap_start = (topk_parallel_cmp_0__state == 2'b01);
  wire topk_parallel_cmp_0__ap_start;
  wire topk_parallel_cmp_0__ap_ready;
  wire topk_parallel_cmp_0__ap_done;
  wire topk_parallel_cmp_0__ap_idle;
  reg [1:0] topk_parallel_cmp_0__state;
  wire [63:0] write_id_0___topk_id_mem_0__q0;
  assign write_id_0___topk_id_mem_0__q0 = topk_id_mem_0;
  wire write_id_0__ap_start_global__q0;
  assign write_id_0__ap_start_global__q0 = ap_start__q0;
  wire write_id_0__is_done__q0;
  assign write_id_0__is_done__q0 = (write_id_0__state == 2'b10);
  wire write_id_0__ap_done_global__q0;
  assign write_id_0__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    write_id_0__state <= 2'b00;
  end else begin
    if(write_id_0__state == 2'b00) begin
      if(write_id_0__ap_start_global__q0) begin
        write_id_0__state <= 2'b01;
      end 
    end 
    if(write_id_0__state == 2'b01) begin
      if(write_id_0__ap_ready) begin
        if(write_id_0__ap_done) begin
          write_id_0__state <= 2'b10;
        end else begin
          write_id_0__state <= 2'b11;
        end
      end 
    end 
    if(write_id_0__state == 2'b11) begin
      if(write_id_0__ap_done) begin
        write_id_0__state <= 2'b10;
      end 
    end 
    if(write_id_0__state == 2'b10) begin
      if(write_id_0__ap_done_global__q0) begin
        write_id_0__state <= 2'b00;
      end 
    end 
  end
end
  assign write_id_0__ap_start = (write_id_0__state == 2'b01);
  wire write_id_0__ap_start;
  wire write_id_0__ap_ready;
  wire write_id_0__ap_done;
  wire write_id_0__ap_idle;
  reg [1:0] write_id_0__state;
  wire [63:0] write_id_1___topk_id_mem_1__q0;
  assign write_id_1___topk_id_mem_1__q0 = topk_id_mem_1;
  wire write_id_1__ap_start_global__q0;
  assign write_id_1__ap_start_global__q0 = ap_start__q0;
  wire write_id_1__is_done__q0;
  assign write_id_1__is_done__q0 = (write_id_1__state == 2'b10);
  wire write_id_1__ap_done_global__q0;
  assign write_id_1__ap_done_global__q0 = ap_done__q0;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    write_id_1__state <= 2'b00;
  end else begin
    if(write_id_1__state == 2'b00) begin
      if(write_id_1__ap_start_global__q0) begin
        write_id_1__state <= 2'b01;
      end 
    end 
    if(write_id_1__state == 2'b01) begin
      if(write_id_1__ap_ready) begin
        if(write_id_1__ap_done) begin
          write_id_1__state <= 2'b10;
        end else begin
          write_id_1__state <= 2'b11;
        end
      end 
    end 
    if(write_id_1__state == 2'b11) begin
      if(write_id_1__ap_done) begin
        write_id_1__state <= 2'b10;
      end 
    end 
    if(write_id_1__state == 2'b10) begin
      if(write_id_1__ap_done_global__q0) begin
        write_id_1__state <= 2'b00;
      end 
    end 
  end
end
  assign write_id_1__ap_start = (write_id_1__state == 2'b01);
  wire write_id_1__ap_start;
  wire write_id_1__ap_ready;
  wire write_id_1__ap_done;
  wire write_id_1__ap_idle;
  reg [1:0] write_id_1__state;
  input [31:0] L;
  input [31:0] L_doc_total;
  input [63:0] df_buffer_0;
  input [63:0] df_buffer_1;
  input [63:0] doc_mem_0;
  input [63:0] doc_mem_1;
  input [63:0] doc_mem_2;
  input [63:0] doc_mem_3;
  input [63:0] doc_mem_4;
  input [63:0] doc_mem_5;
  input [63:0] doc_mem_6;
  input [63:0] doc_mem_7;
  input [63:0] inst_mem;
  input [63:0] query_bitmap_mem_0;
  input [63:0] query_bitmap_mem_1;
  input [63:0] topk_id_mem_0;
  input [63:0] topk_id_mem_1;
  output black_hold_int_0__ap_start;
  input black_hold_int_0__ap_ready;
  input black_hold_int_0__ap_done;
  input black_hold_int_0__ap_idle;
  output black_hole_ap_uint512_0__ap_start;
  input black_hole_ap_uint512_0__ap_ready;
  input black_hole_ap_uint512_0__ap_done;
  input black_hole_ap_uint512_0__ap_idle;
  output black_hole_int_vec_0__ap_start;
  input black_hole_int_vec_0__ap_ready;
  input black_hole_int_vec_0__ap_done;
  input black_hole_int_vec_0__ap_idle;
  output bm25_core_0__ap_start;
  input bm25_core_0__ap_ready;
  input bm25_core_0__ap_done;
  input bm25_core_0__ap_idle;
  output bm25_core_1__ap_start;
  input bm25_core_1__ap_ready;
  input bm25_core_1__ap_done;
  input bm25_core_1__ap_idle;
  output bm25_core_2__ap_start;
  input bm25_core_2__ap_ready;
  input bm25_core_2__ap_done;
  input bm25_core_2__ap_idle;
  output bm25_core_3__ap_start;
  input bm25_core_3__ap_ready;
  input bm25_core_3__ap_done;
  input bm25_core_3__ap_idle;
  output [31:0] bm25_idf_0___L__q0;
  output bm25_idf_0__ap_start;
  input bm25_idf_0__ap_ready;
  input bm25_idf_0__ap_done;
  input bm25_idf_0__ap_idle;
  output [31:0] bm25_idf_1___L__q0;
  output bm25_idf_1__ap_start;
  input bm25_idf_1__ap_ready;
  input bm25_idf_1__ap_done;
  input bm25_idf_1__ap_idle;
  output [31:0] bm25_idf_2___L__q0;
  output bm25_idf_2__ap_start;
  input bm25_idf_2__ap_ready;
  input bm25_idf_2__ap_done;
  input bm25_idf_2__ap_idle;
  output [31:0] bm25_idf_3___L__q0;
  output bm25_idf_3__ap_start;
  input bm25_idf_3__ap_ready;
  input bm25_idf_3__ap_done;
  input bm25_idf_3__ap_idle;
  output bm25_score_acc_0__ap_start;
  input bm25_score_acc_0__ap_ready;
  input bm25_score_acc_0__ap_done;
  input bm25_score_acc_0__ap_idle;
  output bm25_score_acc_1__ap_start;
  input bm25_score_acc_1__ap_ready;
  input bm25_score_acc_1__ap_done;
  input bm25_score_acc_1__ap_idle;
  output bm25_score_acc_2__ap_start;
  input bm25_score_acc_2__ap_ready;
  input bm25_score_acc_2__ap_done;
  input bm25_score_acc_2__ap_idle;
  output bm25_score_acc_3__ap_start;
  input bm25_score_acc_3__ap_ready;
  input bm25_score_acc_3__ap_done;
  input bm25_score_acc_3__ap_idle;
  output bm25_score_mul_0__ap_start;
  input bm25_score_mul_0__ap_ready;
  input bm25_score_mul_0__ap_done;
  input bm25_score_mul_0__ap_idle;
  output bm25_score_mul_1__ap_start;
  input bm25_score_mul_1__ap_ready;
  input bm25_score_mul_1__ap_done;
  input bm25_score_mul_1__ap_idle;
  output bm25_score_mul_2__ap_start;
  input bm25_score_mul_2__ap_ready;
  input bm25_score_mul_2__ap_done;
  input bm25_score_mul_2__ap_idle;
  output bm25_score_mul_3__ap_start;
  input bm25_score_mul_3__ap_ready;
  input bm25_score_mul_3__ap_done;
  input bm25_score_mul_3__ap_idle;
  output bm25_tf_weight_0__ap_start;
  input bm25_tf_weight_0__ap_ready;
  input bm25_tf_weight_0__ap_done;
  input bm25_tf_weight_0__ap_idle;
  output bm25_tf_weight_1__ap_start;
  input bm25_tf_weight_1__ap_ready;
  input bm25_tf_weight_1__ap_done;
  input bm25_tf_weight_1__ap_idle;
  output bm25_tf_weight_2__ap_start;
  input bm25_tf_weight_2__ap_ready;
  input bm25_tf_weight_2__ap_done;
  input bm25_tf_weight_2__ap_idle;
  output bm25_tf_weight_3__ap_start;
  input bm25_tf_weight_3__ap_ready;
  input bm25_tf_weight_3__ap_done;
  input bm25_tf_weight_3__ap_idle;
  output merge_df_0__ap_start;
  input merge_df_0__ap_ready;
  input merge_df_0__ap_done;
  input merge_df_0__ap_idle;
  output [31:0] merge_doc_dict_0___L_doc_total__q0;
  output merge_doc_dict_0__ap_start;
  input merge_doc_dict_0__ap_ready;
  input merge_doc_dict_0__ap_done;
  input merge_doc_dict_0__ap_idle;
  output [31:0] merge_doc_dict_1___L_doc_total__q0;
  output merge_doc_dict_1__ap_start;
  input merge_doc_dict_1__ap_ready;
  input merge_doc_dict_1__ap_done;
  input merge_doc_dict_1__ap_idle;
  output [31:0] merge_doc_dict_2___L_doc_total__q0;
  output merge_doc_dict_2__ap_start;
  input merge_doc_dict_2__ap_ready;
  input merge_doc_dict_2__ap_done;
  input merge_doc_dict_2__ap_idle;
  output [31:0] merge_doc_dict_3___L_doc_total__q0;
  output merge_doc_dict_3__ap_start;
  input merge_doc_dict_3__ap_ready;
  input merge_doc_dict_3__ap_done;
  input merge_doc_dict_3__ap_idle;
  output merge_query_0__ap_start;
  input merge_query_0__ap_ready;
  input merge_query_0__ap_done;
  input merge_query_0__ap_idle;
  output merge_score_0__ap_start;
  input merge_score_0__ap_ready;
  input merge_score_0__ap_done;
  input merge_score_0__ap_idle;
  output [63:0] read_df_0___df_buffer_0__q0;
  output read_df_0__ap_start;
  input read_df_0__ap_ready;
  input read_df_0__ap_done;
  input read_df_0__ap_idle;
  output [63:0] read_df_1___df_buffer_1__q0;
  output read_df_1__ap_start;
  input read_df_1__ap_ready;
  input read_df_1__ap_done;
  input read_df_1__ap_idle;
  output [31:0] read_doc_dict_0___L_doc_total__q0;
  output [63:0] read_doc_dict_0___doc_mem_0__q0;
  output read_doc_dict_0__ap_start;
  input read_doc_dict_0__ap_ready;
  input read_doc_dict_0__ap_done;
  input read_doc_dict_0__ap_idle;
  output [31:0] read_doc_dict_1___L_doc_total__q0;
  output [63:0] read_doc_dict_1___doc_mem_1__q0;
  output read_doc_dict_1__ap_start;
  input read_doc_dict_1__ap_ready;
  input read_doc_dict_1__ap_done;
  input read_doc_dict_1__ap_idle;
  output [31:0] read_doc_dict_2___L_doc_total__q0;
  output [63:0] read_doc_dict_2___doc_mem_2__q0;
  output read_doc_dict_2__ap_start;
  input read_doc_dict_2__ap_ready;
  input read_doc_dict_2__ap_done;
  input read_doc_dict_2__ap_idle;
  output [31:0] read_doc_dict_3___L_doc_total__q0;
  output [63:0] read_doc_dict_3___doc_mem_3__q0;
  output read_doc_dict_3__ap_start;
  input read_doc_dict_3__ap_ready;
  input read_doc_dict_3__ap_done;
  input read_doc_dict_3__ap_idle;
  output [31:0] read_doc_dict_4___L_doc_total__q0;
  output [63:0] read_doc_dict_4___doc_mem_4__q0;
  output read_doc_dict_4__ap_start;
  input read_doc_dict_4__ap_ready;
  input read_doc_dict_4__ap_done;
  input read_doc_dict_4__ap_idle;
  output [31:0] read_doc_dict_5___L_doc_total__q0;
  output [63:0] read_doc_dict_5___doc_mem_5__q0;
  output read_doc_dict_5__ap_start;
  input read_doc_dict_5__ap_ready;
  input read_doc_dict_5__ap_done;
  input read_doc_dict_5__ap_idle;
  output [31:0] read_doc_dict_6___L_doc_total__q0;
  output [63:0] read_doc_dict_6___doc_mem_6__q0;
  output read_doc_dict_6__ap_start;
  input read_doc_dict_6__ap_ready;
  input read_doc_dict_6__ap_done;
  input read_doc_dict_6__ap_idle;
  output [31:0] read_doc_dict_7___L_doc_total__q0;
  output [63:0] read_doc_dict_7___doc_mem_7__q0;
  output read_doc_dict_7__ap_start;
  input read_doc_dict_7__ap_ready;
  input read_doc_dict_7__ap_done;
  input read_doc_dict_7__ap_idle;
  output [31:0] read_inst_0___L__q0;
  output [63:0] read_inst_0___inst_mem__q0;
  output read_inst_0__ap_start;
  input read_inst_0__ap_ready;
  input read_inst_0__ap_done;
  input read_inst_0__ap_idle;
  output [63:0] read_query_0___query_bitmap_mem_0__q0;
  output read_query_0__ap_start;
  input read_query_0__ap_ready;
  input read_query_0__ap_done;
  input read_query_0__ap_idle;
  output [63:0] read_query_1___query_bitmap_mem_1__q0;
  output read_query_1__ap_start;
  input read_query_1__ap_ready;
  input read_query_1__ap_done;
  input read_query_1__ap_idle;
  output split_id_0__ap_start;
  input split_id_0__ap_ready;
  input split_id_0__ap_done;
  input split_id_0__ap_idle;
  output [31:0] topk_parallel_cmp_0___L__q0;
  output topk_parallel_cmp_0__ap_start;
  input topk_parallel_cmp_0__ap_ready;
  input topk_parallel_cmp_0__ap_done;
  input topk_parallel_cmp_0__ap_idle;
  output [63:0] write_id_0___topk_id_mem_0__q0;
  output write_id_0__ap_start;
  input write_id_0__ap_ready;
  input write_id_0__ap_done;
  input write_id_0__ap_idle;
  output [63:0] write_id_1___topk_id_mem_1__q0;
  output write_id_1__ap_start;
  input write_id_1__ap_ready;
  input write_id_1__ap_done;
  input write_id_1__ap_idle;
// pragma RS clk port=ap_clk
// pragma RS rst port=ap_rst_n active=low
// pragma RS ap-ctrl ap_start=ap_start ap_done=ap_done ap_idle=ap_idle ap_ready=ap_ready scalar=(L|L_doc_total|df_buffer_0|df_buffer_1|query_bitmap_mem_0|query_bitmap_mem_1|inst_mem|doc_mem_0|doc_mem_1|doc_mem_2|doc_mem_3|doc_mem_4|doc_mem_5|doc_mem_6|doc_mem_7|topk_id_mem_0|topk_id_mem_1)
// pragma RS ap-ctrl ap_start=black_hold_int_0__ap_start ap_done=black_hold_int_0__ap_done ap_idle=black_hold_int_0__ap_idle ap_ready=black_hold_int_0__ap_ready
// pragma RS ap-ctrl ap_start=black_hole_ap_uint512_0__ap_start ap_done=black_hole_ap_uint512_0__ap_done ap_idle=black_hole_ap_uint512_0__ap_idle ap_ready=black_hole_ap_uint512_0__ap_ready
// pragma RS ap-ctrl ap_start=black_hole_int_vec_0__ap_start ap_done=black_hole_int_vec_0__ap_done ap_idle=black_hole_int_vec_0__ap_idle ap_ready=black_hole_int_vec_0__ap_ready
// pragma RS ap-ctrl ap_start=bm25_core_0__ap_start ap_done=bm25_core_0__ap_done ap_idle=bm25_core_0__ap_idle ap_ready=bm25_core_0__ap_ready
// pragma RS ap-ctrl ap_start=bm25_core_1__ap_start ap_done=bm25_core_1__ap_done ap_idle=bm25_core_1__ap_idle ap_ready=bm25_core_1__ap_ready
// pragma RS ap-ctrl ap_start=bm25_core_2__ap_start ap_done=bm25_core_2__ap_done ap_idle=bm25_core_2__ap_idle ap_ready=bm25_core_2__ap_ready
// pragma RS ap-ctrl ap_start=bm25_core_3__ap_start ap_done=bm25_core_3__ap_done ap_idle=bm25_core_3__ap_idle ap_ready=bm25_core_3__ap_ready
// pragma RS ap-ctrl ap_start=bm25_idf_0__ap_start ap_done=bm25_idf_0__ap_done ap_idle=bm25_idf_0__ap_idle ap_ready=bm25_idf_0__ap_ready scalar=bm25_idf_0___.*
// pragma RS ap-ctrl ap_start=bm25_idf_1__ap_start ap_done=bm25_idf_1__ap_done ap_idle=bm25_idf_1__ap_idle ap_ready=bm25_idf_1__ap_ready scalar=bm25_idf_1___.*
// pragma RS ap-ctrl ap_start=bm25_idf_2__ap_start ap_done=bm25_idf_2__ap_done ap_idle=bm25_idf_2__ap_idle ap_ready=bm25_idf_2__ap_ready scalar=bm25_idf_2___.*
// pragma RS ap-ctrl ap_start=bm25_idf_3__ap_start ap_done=bm25_idf_3__ap_done ap_idle=bm25_idf_3__ap_idle ap_ready=bm25_idf_3__ap_ready scalar=bm25_idf_3___.*
// pragma RS ap-ctrl ap_start=bm25_score_acc_0__ap_start ap_done=bm25_score_acc_0__ap_done ap_idle=bm25_score_acc_0__ap_idle ap_ready=bm25_score_acc_0__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_acc_1__ap_start ap_done=bm25_score_acc_1__ap_done ap_idle=bm25_score_acc_1__ap_idle ap_ready=bm25_score_acc_1__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_acc_2__ap_start ap_done=bm25_score_acc_2__ap_done ap_idle=bm25_score_acc_2__ap_idle ap_ready=bm25_score_acc_2__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_acc_3__ap_start ap_done=bm25_score_acc_3__ap_done ap_idle=bm25_score_acc_3__ap_idle ap_ready=bm25_score_acc_3__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_mul_0__ap_start ap_done=bm25_score_mul_0__ap_done ap_idle=bm25_score_mul_0__ap_idle ap_ready=bm25_score_mul_0__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_mul_1__ap_start ap_done=bm25_score_mul_1__ap_done ap_idle=bm25_score_mul_1__ap_idle ap_ready=bm25_score_mul_1__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_mul_2__ap_start ap_done=bm25_score_mul_2__ap_done ap_idle=bm25_score_mul_2__ap_idle ap_ready=bm25_score_mul_2__ap_ready
// pragma RS ap-ctrl ap_start=bm25_score_mul_3__ap_start ap_done=bm25_score_mul_3__ap_done ap_idle=bm25_score_mul_3__ap_idle ap_ready=bm25_score_mul_3__ap_ready
// pragma RS ap-ctrl ap_start=bm25_tf_weight_0__ap_start ap_done=bm25_tf_weight_0__ap_done ap_idle=bm25_tf_weight_0__ap_idle ap_ready=bm25_tf_weight_0__ap_ready
// pragma RS ap-ctrl ap_start=bm25_tf_weight_1__ap_start ap_done=bm25_tf_weight_1__ap_done ap_idle=bm25_tf_weight_1__ap_idle ap_ready=bm25_tf_weight_1__ap_ready
// pragma RS ap-ctrl ap_start=bm25_tf_weight_2__ap_start ap_done=bm25_tf_weight_2__ap_done ap_idle=bm25_tf_weight_2__ap_idle ap_ready=bm25_tf_weight_2__ap_ready
// pragma RS ap-ctrl ap_start=bm25_tf_weight_3__ap_start ap_done=bm25_tf_weight_3__ap_done ap_idle=bm25_tf_weight_3__ap_idle ap_ready=bm25_tf_weight_3__ap_ready
// pragma RS ap-ctrl ap_start=merge_df_0__ap_start ap_done=merge_df_0__ap_done ap_idle=merge_df_0__ap_idle ap_ready=merge_df_0__ap_ready
// pragma RS ap-ctrl ap_start=merge_doc_dict_0__ap_start ap_done=merge_doc_dict_0__ap_done ap_idle=merge_doc_dict_0__ap_idle ap_ready=merge_doc_dict_0__ap_ready scalar=merge_doc_dict_0___.*
// pragma RS ap-ctrl ap_start=merge_doc_dict_1__ap_start ap_done=merge_doc_dict_1__ap_done ap_idle=merge_doc_dict_1__ap_idle ap_ready=merge_doc_dict_1__ap_ready scalar=merge_doc_dict_1___.*
// pragma RS ap-ctrl ap_start=merge_doc_dict_2__ap_start ap_done=merge_doc_dict_2__ap_done ap_idle=merge_doc_dict_2__ap_idle ap_ready=merge_doc_dict_2__ap_ready scalar=merge_doc_dict_2___.*
// pragma RS ap-ctrl ap_start=merge_doc_dict_3__ap_start ap_done=merge_doc_dict_3__ap_done ap_idle=merge_doc_dict_3__ap_idle ap_ready=merge_doc_dict_3__ap_ready scalar=merge_doc_dict_3___.*
// pragma RS ap-ctrl ap_start=merge_query_0__ap_start ap_done=merge_query_0__ap_done ap_idle=merge_query_0__ap_idle ap_ready=merge_query_0__ap_ready
// pragma RS ap-ctrl ap_start=merge_score_0__ap_start ap_done=merge_score_0__ap_done ap_idle=merge_score_0__ap_idle ap_ready=merge_score_0__ap_ready
// pragma RS ap-ctrl ap_start=read_df_0__ap_start ap_done=read_df_0__ap_done ap_idle=read_df_0__ap_idle ap_ready=read_df_0__ap_ready scalar=read_df_0___.*
// pragma RS ap-ctrl ap_start=read_df_1__ap_start ap_done=read_df_1__ap_done ap_idle=read_df_1__ap_idle ap_ready=read_df_1__ap_ready scalar=read_df_1___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_0__ap_start ap_done=read_doc_dict_0__ap_done ap_idle=read_doc_dict_0__ap_idle ap_ready=read_doc_dict_0__ap_ready scalar=read_doc_dict_0___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_1__ap_start ap_done=read_doc_dict_1__ap_done ap_idle=read_doc_dict_1__ap_idle ap_ready=read_doc_dict_1__ap_ready scalar=read_doc_dict_1___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_2__ap_start ap_done=read_doc_dict_2__ap_done ap_idle=read_doc_dict_2__ap_idle ap_ready=read_doc_dict_2__ap_ready scalar=read_doc_dict_2___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_3__ap_start ap_done=read_doc_dict_3__ap_done ap_idle=read_doc_dict_3__ap_idle ap_ready=read_doc_dict_3__ap_ready scalar=read_doc_dict_3___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_4__ap_start ap_done=read_doc_dict_4__ap_done ap_idle=read_doc_dict_4__ap_idle ap_ready=read_doc_dict_4__ap_ready scalar=read_doc_dict_4___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_5__ap_start ap_done=read_doc_dict_5__ap_done ap_idle=read_doc_dict_5__ap_idle ap_ready=read_doc_dict_5__ap_ready scalar=read_doc_dict_5___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_6__ap_start ap_done=read_doc_dict_6__ap_done ap_idle=read_doc_dict_6__ap_idle ap_ready=read_doc_dict_6__ap_ready scalar=read_doc_dict_6___.*
// pragma RS ap-ctrl ap_start=read_doc_dict_7__ap_start ap_done=read_doc_dict_7__ap_done ap_idle=read_doc_dict_7__ap_idle ap_ready=read_doc_dict_7__ap_ready scalar=read_doc_dict_7___.*
// pragma RS ap-ctrl ap_start=read_inst_0__ap_start ap_done=read_inst_0__ap_done ap_idle=read_inst_0__ap_idle ap_ready=read_inst_0__ap_ready scalar=read_inst_0___.*
// pragma RS ap-ctrl ap_start=read_query_0__ap_start ap_done=read_query_0__ap_done ap_idle=read_query_0__ap_idle ap_ready=read_query_0__ap_ready scalar=read_query_0___.*
// pragma RS ap-ctrl ap_start=read_query_1__ap_start ap_done=read_query_1__ap_done ap_idle=read_query_1__ap_idle ap_ready=read_query_1__ap_ready scalar=read_query_1___.*
// pragma RS ap-ctrl ap_start=split_id_0__ap_start ap_done=split_id_0__ap_done ap_idle=split_id_0__ap_idle ap_ready=split_id_0__ap_ready
// pragma RS ap-ctrl ap_start=topk_parallel_cmp_0__ap_start ap_done=topk_parallel_cmp_0__ap_done ap_idle=topk_parallel_cmp_0__ap_idle ap_ready=topk_parallel_cmp_0__ap_ready scalar=topk_parallel_cmp_0___.*
// pragma RS ap-ctrl ap_start=write_id_0__ap_start ap_done=write_id_0__ap_done ap_idle=write_id_0__ap_idle ap_ready=write_id_0__ap_ready scalar=write_id_0___.*
// pragma RS ap-ctrl ap_start=write_id_1__ap_start ap_done=write_id_1__ap_done ap_idle=write_id_1__ap_idle ap_ready=write_id_1__ap_ready scalar=write_id_1___.*
  reg [1:0] tapa_state;
  
always @(posedge ap_clk) begin
  if(~ap_rst_n) begin
    tapa_state <= 2'b00;
  end else begin
    case(tapa_state)
      2'b00: begin
        if(ap_start__q0) begin
          tapa_state <= 2'b01;
        end 
      end
      2'b01: begin
        if(black_hold_int_0__is_done__q0 && black_hole_ap_uint512_0__is_done__q0 && black_hole_int_vec_0__is_done__q0 && bm25_core_0__is_done__q0 && bm25_core_1__is_done__q0 && bm25_core_2__is_done__q0 && bm25_core_3__is_done__q0 && bm25_idf_0__is_done__q0 && bm25_idf_1__is_done__q0 && bm25_idf_2__is_done__q0 && bm25_idf_3__is_done__q0 && bm25_score_acc_0__is_done__q0 && bm25_score_acc_1__is_done__q0 && bm25_score_acc_2__is_done__q0 && bm25_score_acc_3__is_done__q0 && bm25_score_mul_0__is_done__q0 && bm25_score_mul_1__is_done__q0 && bm25_score_mul_2__is_done__q0 && bm25_score_mul_3__is_done__q0 && bm25_tf_weight_0__is_done__q0 && bm25_tf_weight_1__is_done__q0 && bm25_tf_weight_2__is_done__q0 && bm25_tf_weight_3__is_done__q0 && merge_df_0__is_done__q0 && merge_doc_dict_0__is_done__q0 && merge_doc_dict_1__is_done__q0 && merge_doc_dict_2__is_done__q0 && merge_doc_dict_3__is_done__q0 && merge_query_0__is_done__q0 && merge_score_0__is_done__q0 && read_df_0__is_done__q0 && read_df_1__is_done__q0 && read_doc_dict_0__is_done__q0 && read_doc_dict_1__is_done__q0 && read_doc_dict_2__is_done__q0 && read_doc_dict_3__is_done__q0 && read_doc_dict_4__is_done__q0 && read_doc_dict_5__is_done__q0 && read_doc_dict_6__is_done__q0 && read_doc_dict_7__is_done__q0 && read_inst_0__is_done__q0 && read_query_0__is_done__q0 && read_query_1__is_done__q0 && split_id_0__is_done__q0 && topk_parallel_cmp_0__is_done__q0 && write_id_0__is_done__q0 && write_id_1__is_done__q0) begin
          tapa_state <= 2'b10;
        end 
      end
      2'b10: begin
        tapa_state <= 2'b00;
      end
    endcase
  end
end
  assign ap_idle = (tapa_state == 2'b00);
  assign ap_done = ap_done__q0;
  assign ap_ready = ap_done__q0;
  wire ap_start__q0;
  assign ap_start__q0 = ap_start;
  wire ap_done__q0;
  assign ap_done__q0 = (tapa_state == 2'b10); endmodule