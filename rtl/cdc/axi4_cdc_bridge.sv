module axi4_cdc_bridge #(
  parameter int unsigned ID_W            = 4,
  parameter int unsigned ADDR_W          = 32,
  parameter int unsigned DATA_W          = 32,
  parameter int unsigned FIFO_DEPTH      = 4,
  parameter int unsigned MAX_OUTSTANDING = 8,
  parameter int unsigned SETTLE_CYCLES   = 4,
  parameter int unsigned WATCHDOG_CYCLES = 256,
  localparam int unsigned STRB_W         = DATA_W / 8
) (
  // Source Domain (Master 0)
  input  logic              src_clk_i,
  input  logic              src_rst_ni,

  input  logic              s_axi_awvalid_i,
  output logic              s_axi_awready_o,
  input  logic [ID_W-1:0]   s_axi_awid_i,
  input  logic [ADDR_W-1:0] s_axi_awaddr_i,
  input  logic [7:0]        s_axi_awlen_i,
  input  logic [2:0]        s_axi_awsize_i,
  input  logic [1:0]        s_axi_awburst_i,

  input  logic              s_axi_wvalid_i,
  output logic              s_axi_wready_o,
  input  logic [DATA_W-1:0] s_axi_wdata_i,
  input  logic [STRB_W-1:0] s_axi_wstrb_i,
  input  logic              s_axi_wlast_i,

  output logic              s_axi_bvalid_o,
  input  logic              s_axi_bready_i,
  output logic [ID_W-1:0]   s_axi_bid_o,
  output logic [1:0]        s_axi_bresp_o,

  input  logic              s_axi_arvalid_i,
  output logic              s_axi_arready_o,
  input  logic [ID_W-1:0]   s_axi_arid_i,
  input  logic [ADDR_W-1:0] s_axi_araddr_i,
  input  logic [7:0]        s_axi_arlen_i,
  input  logic [2:0]        s_axi_arsize_i,
  input  logic [1:0]        s_axi_arburst_i,

  output logic              s_axi_rvalid_o,
  input  logic              s_axi_rready_i,
  output logic [ID_W-1:0]   s_axi_rid_o,
  output logic [DATA_W-1:0] s_axi_rdata_o,
  output logic [1:0]        s_axi_rresp_o,
  output logic              s_axi_rlast_o,

  // Destination Domain (Crossbar Core)
  input  logic              dst_clk_i,
  input  logic              dst_rst_ni,
  input  logic              quiesce_req_i,
  output logic              quiesced_o,
  output logic              watchdog_err_o,

  output logic              m_axi_awvalid_o,
  input  logic              m_axi_awready_i,
  output logic [ID_W-1:0]   m_axi_awid_o,
  output logic [ADDR_W-1:0] m_axi_awaddr_o,
  output logic [7:0]        m_axi_awlen_o,
  output logic [2:0]        m_axi_awsize_o,
  output logic [1:0]        m_axi_awburst_o,

  output logic              m_axi_wvalid_o,
  input  logic              m_axi_wready_i,
  output logic [DATA_W-1:0] m_axi_wdata_o,
  output logic [STRB_W-1:0] m_axi_wstrb_o,
  output logic              m_axi_wlast_o,

  input  logic              m_axi_bvalid_i,
  output logic              m_axi_bready_o,
  input  logic [ID_W-1:0]   m_axi_bid_i,
  input  logic [1:0]        m_axi_bresp_i,

  output logic              m_axi_arvalid_o,
  input  logic              m_axi_arready_i,
  output logic [ID_W-1:0]   m_axi_arid_o,
  output logic [ADDR_W-1:0] m_axi_araddr_o,
  output logic [7:0]        m_axi_arlen_o,
  output logic [2:0]        m_axi_arsize_o,
  output logic [1:0]        m_axi_arburst_o,

  input  logic              m_axi_rvalid_i,
  output logic              m_axi_rready_o,
  input  logic [ID_W-1:0]   m_axi_rid_i,
  input  logic [DATA_W-1:0] m_axi_rdata_i,
  input  logic [1:0]        m_axi_rresp_i,
  input  logic              m_axi_rlast_i
);

`ifndef SYNTHESIS
`ifndef FORMAL
  initial begin
    if (SETTLE_CYCLES < 2) begin
      $fatal(1, "axi4_cdc_bridge SETTLE_CYCLES (%0d) must be >= 2", SETTLE_CYCLES);
    end
    if (WATCHDOG_CYCLES < 8) begin
      $fatal(1, "axi4_cdc_bridge WATCHDOG_CYCLES (%0d) must be >= 8", WATCHDOG_CYCLES);
    end
  end
`endif
`endif

  typedef struct packed {
    logic [ID_W-1:0]   id;
    logic [ADDR_W-1:0] addr;
    logic [7:0]        len;
    logic [2:0]        size;
    logic [1:0]        burst;
  } ax_pay_t;

  typedef struct packed {
    logic [DATA_W-1:0] data;
    logic [STRB_W-1:0] strb;
    logic              last;
  } w_pay_t;

  typedef struct packed {
    logic [ID_W-1:0] id;
    logic [1:0]      resp;
  } b_pay_t;

  typedef struct packed {
    logic [ID_W-1:0]   id;
    logic [DATA_W-1:0] data;
    logic [1:0]        resp;
    logic              last;
  } r_pay_t;

  // ---------------------------------------------------------------------------
  // 1. Coupled FIFO Reset & Synchronized Domain Reset Release
  // ---------------------------------------------------------------------------
  logic fifo_rst_n;
  assign fifo_rst_n = src_rst_ni && dst_rst_ni;

  (* ASYNC_REG = "TRUE" *) logic [1:0] src_rst_sync_q;
  (* ASYNC_REG = "TRUE" *) logic [1:0] src_alive_dst_q;

  logic src_rst_sync_n;
  logic src_alive_in_dst;

  always_ff @(posedge src_clk_i or negedge fifo_rst_n) begin
    if (!fifo_rst_n) begin
      src_rst_sync_q <= 2'b00;
    end else begin
      src_rst_sync_q <= {src_rst_sync_q[0], 1'b1};
    end
  end
  assign src_rst_sync_n = src_rst_sync_q[1];

  logic src_fifo_rst_n, dst_fifo_rst_n;
  rst_sync_2ff u_src_rst_sync (
    .clk         (src_clk_i),
    .async_rst_n (fifo_rst_n),
    .sync_rst_n  (src_fifo_rst_n)
  );
  rst_sync_2ff u_dst_rst_sync (
    .clk         (dst_clk_i),
    .async_rst_n (fifo_rst_n),
    .sync_rst_n  (dst_fifo_rst_n)
  );

  // Tracks source domain reset status inside destination clock domain
  always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) begin
      src_alive_dst_q <= 2'b00;
    end else begin
      src_alive_dst_q <= {src_alive_dst_q[0], src_rst_ni};
    end
  end
  assign src_alive_in_dst = src_alive_dst_q[1];

  // ---------------------------------------------------------------------------
  // 2. Five Asynchronous Gray-Code FIFOs (AW, W, AR forward; B, R backward)
  // ---------------------------------------------------------------------------
  ax_pay_t aw_src_in, aw_dst_out;
  logic    aw_wfull, aw_rempty, aw_winc, aw_rinc;

  w_pay_t  w_src_in, w_dst_out;
  logic    w_wfull, w_rempty, w_winc, w_rinc;

  b_pay_t  b_dst_in, b_src_out;
  logic    b_wfull, b_rempty, b_winc, b_rinc;

  ax_pay_t ar_src_in, ar_dst_out;
  logic    ar_wfull, ar_rempty, ar_winc, ar_rinc;

  r_pay_t  r_dst_in, r_src_out;
  logic    r_wfull, r_rempty, r_winc, r_rinc;

  // Source-domain channel connections
  assign aw_src_in       = '{id: s_axi_awid_i, addr: s_axi_awaddr_i, len: s_axi_awlen_i,
                             size: s_axi_awsize_i, burst: s_axi_awburst_i};
  assign s_axi_awready_o = src_rst_sync_n && !aw_wfull;
  assign aw_winc         = s_axi_awvalid_i && s_axi_awready_o;

  assign w_src_in        = '{data: s_axi_wdata_i, strb: s_axi_wstrb_i, last: s_axi_wlast_i};
  assign s_axi_wready_o  = src_rst_sync_n && !w_wfull;
  assign w_winc          = s_axi_wvalid_i && s_axi_wready_o;

  assign s_axi_bvalid_o  = src_rst_sync_n && !b_rempty;
  assign s_axi_bid_o     = b_src_out.id;
  assign s_axi_bresp_o   = b_src_out.resp;
  assign b_rinc          = s_axi_bvalid_o && s_axi_bready_i;

  assign ar_src_in       = '{id: s_axi_arid_i, addr: s_axi_araddr_i, len: s_axi_arlen_i,
                             size: s_axi_arsize_i, burst: s_axi_arburst_i};
  assign s_axi_arready_o = src_rst_sync_n && !ar_wfull;
  assign ar_winc         = s_axi_arvalid_i && s_axi_arready_o;

  assign s_axi_rvalid_o  = src_rst_sync_n && !r_rempty;
  assign s_axi_rid_o     = r_src_out.id;
  assign s_axi_rdata_o   = r_src_out.data;
  assign s_axi_rresp_o   = r_src_out.resp;
  assign s_axi_rlast_o   = r_src_out.last;
  assign r_rinc          = s_axi_rvalid_o && s_axi_rready_i;

  async_gray_fifo #(.DATA_W($bits(ax_pay_t)), .DEPTH(FIFO_DEPTH)) u_aw_afifo (
    .wclk_i(src_clk_i), .wrst_ni(src_fifo_rst_n), .winc_i(aw_winc), .wdata_i(aw_src_in), .wfull_o(aw_wfull),
    .rclk_i(dst_clk_i), .rrst_ni(dst_fifo_rst_n), .rinc_i(aw_rinc), .rdata_o(aw_dst_out), .rempty_o(aw_rempty)
  );

  async_gray_fifo #(.DATA_W($bits(w_pay_t)), .DEPTH(FIFO_DEPTH)) u_w_afifo (
    .wclk_i(src_clk_i), .wrst_ni(src_fifo_rst_n), .winc_i(w_winc), .wdata_i(w_src_in), .wfull_o(w_wfull),
    .rclk_i(dst_clk_i), .rrst_ni(dst_fifo_rst_n), .rinc_i(w_rinc), .rdata_o(w_dst_out), .rempty_o(w_rempty)
  );

  async_gray_fifo #(.DATA_W($bits(b_pay_t)), .DEPTH(FIFO_DEPTH)) u_b_afifo (
    .wclk_i(dst_clk_i), .wrst_ni(dst_fifo_rst_n), .winc_i(b_winc), .wdata_i(b_dst_in), .wfull_o(b_wfull),
    .rclk_i(src_clk_i), .rrst_ni(src_fifo_rst_n), .rinc_i(b_rinc), .rdata_o(b_src_out), .rempty_o(b_rempty)
  );

  async_gray_fifo #(.DATA_W($bits(ax_pay_t)), .DEPTH(FIFO_DEPTH)) u_ar_afifo (
    .wclk_i(src_clk_i), .wrst_ni(src_fifo_rst_n), .winc_i(ar_winc), .wdata_i(ar_src_in), .wfull_o(ar_wfull),
    .rclk_i(dst_clk_i), .rrst_ni(dst_fifo_rst_n), .rinc_i(ar_rinc), .rdata_o(ar_dst_out), .rempty_o(ar_rempty)
  );

  async_gray_fifo #(.DATA_W($bits(r_pay_t)), .DEPTH(FIFO_DEPTH)) u_r_afifo (
    .wclk_i(dst_clk_i), .wrst_ni(dst_fifo_rst_n), .winc_i(r_winc), .wdata_i(r_dst_in), .wfull_o(r_wfull),
    .rclk_i(src_clk_i), .rrst_ni(src_fifo_rst_n), .rinc_i(r_rinc), .rdata_o(r_src_out), .rempty_o(r_rempty)
  );

  // ---------------------------------------------------------------------------
  // 3. Core-Side Quiesce & Drain FSM + Holding Registers + WSTRB=0 Padding
  // ---------------------------------------------------------------------------
  typedef enum logic [1:0] {
    ST_RUN      = 2'd0,
    ST_SETTLE   = 2'd1,
    ST_DRAIN    = 2'd2,
    ST_QUIESCED = 2'd3
  } fsm_state_e;

  localparam int unsigned OUT_CNT_W = $clog2(MAX_OUTSTANDING + 1);
  localparam int unsigned SETTLE_W  = $clog2(SETTLE_CYCLES + 1);
  localparam int unsigned WD_W      = $clog2(WATCHDOG_CYCLES + 1);

  fsm_state_e           state_q;
  logic [SETTLE_W-1:0]  settle_cnt_q;
  logic [WD_W-1:0]      wd_cnt_q;
  logic                 wd_err_q;

  // Holding registers isolate AXI VALID persistence from async FIFO reset
  logic    aw_hold_valid_q;
  ax_pay_t aw_hold_pay_q;
  logic    w_hold_valid_q;
  w_pay_t  w_hold_pay_q;
  logic    ar_hold_valid_q;
  ax_pay_t ar_hold_pay_q;

  // Core-side transaction & burst tracking counters
  logic [OUT_CNT_W-1:0] dst_aw_pend_q;    // Accepted AWs awaiting WLAST
  logic [OUT_CNT_W-1:0] dst_out_b_q;      // Accepted AWs awaiting B response
  logic [OUT_CNT_W-1:0] dst_out_r_q;      // Accepted ARs awaiting RLAST
  logic [7:0]           dst_w_beat_cnt_q; // Current beat index within active W burst

  logic       aw_len_fifo_full, aw_len_fifo_empty;
  logic [7:0] aw_len_head;

  logic need_quiesce;
  logic all_drained;
  logic dst_aw_fire, dst_w_fire, dst_w_last_fire, dst_b_fire, dst_ar_fire, dst_r_last_fire;

  assign need_quiesce = !src_alive_in_dst || quiesce_req_i;
  assign all_drained  = (dst_aw_pend_q == '0) && (dst_out_b_q == '0) && (dst_out_r_q == '0) &&
                        !aw_hold_valid_q && !ar_hold_valid_q;

  // Pop from async FIFOs only during ST_RUN when holding register can accept
  assign aw_rinc = (state_q == ST_RUN) && !need_quiesce && !aw_rempty && !aw_len_fifo_full &&
                   (!aw_hold_valid_q || m_axi_awready_i);
  assign w_rinc  = (state_q == ST_RUN) && !need_quiesce && !w_rempty &&
                   (!w_hold_valid_q  || m_axi_wready_i);
  assign ar_rinc = (state_q == ST_RUN) && !need_quiesce && !ar_rempty &&
                   (!ar_hold_valid_q || m_axi_arready_i);

  always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) begin
      aw_hold_valid_q <= 1'b0;
      aw_hold_pay_q   <= '0;
      w_hold_valid_q  <= 1'b0;
      w_hold_pay_q    <= '0;
      ar_hold_valid_q <= 1'b0;
      ar_hold_pay_q   <= '0;
    end else begin
      // AW holding register
      if (aw_rinc) begin
        aw_hold_valid_q <= 1'b1;
        aw_hold_pay_q   <= aw_dst_out;
      end else if (m_axi_awready_i) begin
        aw_hold_valid_q <= 1'b0;
      end

      // W holding register (drains any already-popped beat before dummy WSTRB=0 padding starts)
      if (w_rinc) begin
        w_hold_valid_q <= 1'b1;
        w_hold_pay_q   <= w_dst_out;
      end else if (m_axi_wready_i) begin
        w_hold_valid_q <= 1'b0;
      end

      // AR holding register
      if (ar_rinc) begin
        ar_hold_valid_q <= 1'b1;
        ar_hold_pay_q   <= ar_dst_out;
      end else if (m_axi_arready_i) begin
        ar_hold_valid_q <= 1'b0;
      end
    end
  end

  // Drive Crossbar Master 0 outputs
  assign m_axi_awvalid_o = aw_hold_valid_q;
  assign m_axi_awid_o    = aw_hold_pay_q.id;
  assign m_axi_awaddr_o  = aw_hold_pay_q.addr;
  assign m_axi_awlen_o   = aw_hold_pay_q.len;
  assign m_axi_awsize_o  = aw_hold_pay_q.size;
  assign m_axi_awburst_o = aw_hold_pay_q.burst;

  assign m_axi_arvalid_o = ar_hold_valid_q;
  assign m_axi_arid_o    = ar_hold_pay_q.id;
  assign m_axi_araddr_o  = ar_hold_pay_q.addr;
  assign m_axi_arlen_o   = ar_hold_pay_q.len;
  assign m_axi_arsize_o  = ar_hold_pay_q.size;
  assign m_axi_arburst_o = ar_hold_pay_q.burst;

  // W channel mux: normal holding register vs. dummy WSTRB=0 burst padding in ST_DRAIN
  logic dummy_w_active;
  logic dummy_w_last;

  assign dummy_w_active = (state_q == ST_DRAIN) && !w_hold_valid_q && (dst_aw_pend_q != '0) && !aw_len_fifo_empty;
  assign dummy_w_last   = (dst_w_beat_cnt_q == aw_len_head);

  always_comb begin
    if (dummy_w_active) begin
      m_axi_wvalid_o = 1'b1;
      m_axi_wdata_o  = '0;
      m_axi_wstrb_o  = '0;
      m_axi_wlast_o  = dummy_w_last;
    end else begin
      m_axi_wvalid_o = w_hold_valid_q;
      m_axi_wdata_o  = w_hold_pay_q.data;
      m_axi_wstrb_o  = w_hold_pay_q.strb;
      m_axi_wlast_o  = w_hold_pay_q.last;
    end
  end

  // B and R backward channels: push to async FIFOs in RUN/SETTLE; sink & discard in DRAIN/QUIESCED
  logic sink_responses;
  assign sink_responses = (state_q == ST_DRAIN) || (state_q == ST_QUIESCED);

  assign b_dst_in       = '{id: m_axi_bid_i, resp: m_axi_bresp_i};
  assign m_axi_bready_o = sink_responses ? 1'b1 : (dst_rst_ni && !b_wfull);
  assign b_winc         = !sink_responses && m_axi_bvalid_i && m_axi_bready_o;

  assign r_dst_in       = '{id: m_axi_rid_i, data: m_axi_rdata_i,
                            resp: m_axi_rresp_i, last: m_axi_rlast_i};
  assign m_axi_rready_o = sink_responses ? 1'b1 : (dst_rst_ni && !r_wfull);
  assign r_winc         = !sink_responses && m_axi_rvalid_i && m_axi_rready_o;

  // Handshake monitors on crossbar side
  assign dst_aw_fire     = m_axi_awvalid_o && m_axi_awready_i;
  assign dst_w_fire      = m_axi_wvalid_o  && m_axi_wready_i;
  assign dst_w_last_fire = dst_w_fire      && m_axi_wlast_o;
  assign dst_b_fire      = m_axi_bvalid_i  && m_axi_bready_o;
  assign dst_ar_fire     = m_axi_arvalid_o && m_axi_arready_i;
  assign dst_r_last_fire = m_axi_rvalid_i  && m_axi_rready_o && m_axi_rlast_i;

  // Stores AWLEN of every accepted AW burst so ST_DRAIN knows exact padding beat count
  sync_fifo #(
    .DATA_W      (8),
    .DEPTH       (MAX_OUTSTANDING),
    .FALLTHROUGH (1'b1)
  ) u_dst_aw_len_fifo (
    .clk_i   (dst_clk_i),
    .rst_ni  (dst_rst_ni),
    .flush_i (1'b0),
    .push_i  (dst_aw_fire),
    .data_i  (m_axi_awlen_o),
    .full_o  (aw_len_fifo_full),
    .pop_i   (dst_w_last_fire),
    .data_o  (aw_len_head),
    .empty_o (aw_len_fifo_empty)
  );

  // Outstanding transaction & beat counters
  always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) begin
      dst_aw_pend_q    <= '0;
      dst_out_b_q      <= '0;
      dst_out_r_q      <= '0;
      dst_w_beat_cnt_q <= 8'd0;
    end else begin
      case ({dst_aw_fire, dst_w_last_fire})
        2'b10:   dst_aw_pend_q <= dst_aw_pend_q + OUT_CNT_W'(1);
        2'b01:   dst_aw_pend_q <= dst_aw_pend_q - OUT_CNT_W'(1);
        default: dst_aw_pend_q <= dst_aw_pend_q;
      endcase

      case ({dst_aw_fire, dst_b_fire})
        2'b10:   dst_out_b_q <= dst_out_b_q + OUT_CNT_W'(1);
        2'b01:   dst_out_b_q <= dst_out_b_q - OUT_CNT_W'(1);
        default: dst_out_b_q <= dst_out_b_q;
      endcase

      case ({dst_ar_fire, dst_r_last_fire})
        2'b10:   dst_out_r_q <= dst_out_r_q + OUT_CNT_W'(1);
        2'b01:   dst_out_r_q <= dst_out_r_q - OUT_CNT_W'(1);
        default: dst_out_r_q <= dst_out_r_q;
      endcase

      if (dst_w_last_fire) begin
        dst_w_beat_cnt_q <= 8'd0;
      end else if (dst_w_fire) begin
        dst_w_beat_cnt_q <= dst_w_beat_cnt_q + 8'd1;
      end
    end
  end

  // Quiesce & Drain State Machine
  always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) begin
      state_q      <= ST_RUN;
      settle_cnt_q <= '0;
      wd_cnt_q     <= '0;
      wd_err_q     <= 1'b0;
    end else begin
      case (state_q)
        ST_RUN: begin
          settle_cnt_q <= '0;
          wd_cnt_q     <= '0;
          if (need_quiesce) begin
            state_q <= ST_SETTLE;
          end
        end

        ST_SETTLE: begin
          if (settle_cnt_q == SETTLE_W'(SETTLE_CYCLES - 1)) begin
            state_q  <= ST_DRAIN;
            wd_cnt_q <= '0;
          end else begin
            settle_cnt_q <= settle_cnt_q + SETTLE_W'(1);
          end
        end

        ST_DRAIN: begin
          if (all_drained) begin
            state_q <= ST_QUIESCED;
          end else if (wd_cnt_q == WD_W'(WATCHDOG_CYCLES - 1)) begin
            wd_err_q <= 1'b1;
            state_q  <= ST_QUIESCED;
          end else begin
            wd_cnt_q <= wd_cnt_q + WD_W'(1);
          end
        end

        ST_QUIESCED: begin
          if (!need_quiesce) begin
            state_q <= ST_RUN;
          end
        end

        default: state_q <= ST_RUN;
      endcase
    end
  end

  assign quiesced_o     = (state_q == ST_QUIESCED);
  assign watchdog_err_o = wd_err_q;

endmodule
