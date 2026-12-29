`timescale 1ns/1ps

module tb_axi4_xbar_rand;
  import axi4_xbar_pkg::*;

  localparam int unsigned NO_RULES = 3;
  localparam int unsigned ADDR_W   = 32;
  localparam int unsigned DATA_W   = 32;
  localparam int unsigned SLV_ID_W = 4;
  localparam int unsigned MST_ID_W = 6;
  localparam int unsigned STRB_W   = 4;

  realtime m0_half_period = 3.1ns;
  logic m0_clk;
  logic clk;
  initial begin
    m0_clk = 1'b0;
    clk    = 1'b0;
  end
  /* verilator lint_off ZERODLY */
  always #(m0_half_period) m0_clk = ~m0_clk;
  /* verilator lint_on ZERODLY */
  always #5.0ns            clk    = ~clk;

  logic m0_rst_n = 1'b0;
  /* verilator lint_off SYNCASYNCNET */
  logic rst_n    = 1'b0;
  /* verilator lint_on SYNCASYNCNET */

  logic m0_quiesce_req = 1'b0;
  logic m0_quiesced;
  logic m0_watchdog_err;

  addr_rule_t [NO_RULES-1:0] addr_map;
  initial begin
    addr_map[0] = '{idx: 0, start_addr: 64'h0000_0000, end_addr: 64'h0001_0000};
    addr_map[1] = '{idx: 1, start_addr: 64'h0001_0000, end_addr: 64'h0002_0000};
    addr_map[2] = '{idx: 2, start_addr: 64'h0002_0000, end_addr: 64'h0003_0000};
  end

  // Master 0 signals
  logic                m0_awvalid = 1'b0, m0_awready;
  logic [SLV_ID_W-1:0] m0_awid    = '0;
  logic [ADDR_W-1:0]   m0_awaddr  = '0;
  logic [7:0]          m0_awlen   = '0;
  logic [2:0]          m0_awsize  = 3'b010;
  logic [1:0]          m0_awburst = BURST_INCR;

  logic                m0_wvalid  = 1'b0, m0_wready;
  logic [DATA_W-1:0]   m0_wdata   = '0;
  logic [STRB_W-1:0]   m0_wstrb   = 4'hF;
  logic                m0_wlast   = 1'b0;

  logic                m0_bvalid, m0_bready = 1'b1;
  logic [SLV_ID_W-1:0] m0_bid;
  logic [1:0]          m0_bresp;

  logic                m0_arvalid = 1'b0, m0_arready;
  logic [SLV_ID_W-1:0] m0_arid    = '0;
  logic [ADDR_W-1:0]   m0_araddr  = '0;
  logic [7:0]          m0_arlen   = '0;
  logic [2:0]          m0_arsize  = 3'b010;
  logic [1:0]          m0_arburst = BURST_INCR;

  logic                m0_rvalid, m0_rready = 1'b1;
  logic [SLV_ID_W-1:0] m0_rid;
  logic [DATA_W-1:0]   m0_rdata;
  logic [1:0]          m0_rresp;
  logic                m0_rlast;

  // Masters 1 & 2 signals
  logic [1:0]                m12_awvalid = '0, m12_awready;
  logic [1:0][SLV_ID_W-1:0]  m12_awid    = '0;
  logic [1:0][ADDR_W-1:0]    m12_awaddr  = '0;
  logic [1:0][7:0]           m12_awlen   = '0;
  logic [1:0][2:0]           m12_awsize  = '{3'b010, 3'b010};
  logic [1:0][1:0]           m12_awburst = '{BURST_INCR, BURST_INCR};

  logic [1:0]                m12_wvalid  = '0, m12_wready;
  logic [1:0][DATA_W-1:0]    m12_wdata   = '0;
  logic [1:0][STRB_W-1:0]    m12_wstrb   = '{4'hF, 4'hF};
  logic [1:0]                m12_wlast   = '0;

  logic [1:0]                m12_bvalid, m12_bready = 2'b11;
  logic [1:0][SLV_ID_W-1:0]  m12_bid;
  logic [1:0][1:0]           m12_bresp;

  logic [1:0]                m12_arvalid = '0, m12_arready;
  logic [1:0][SLV_ID_W-1:0]  m12_arid    = '0;
  logic [1:0][ADDR_W-1:0]    m12_araddr  = '0;
  logic [1:0][7:0]           m12_arlen   = '0;
  logic [1:0][2:0]           m12_arsize  = '{3'b010, 3'b010};
  logic [1:0][1:0]           m12_arburst = '{BURST_INCR, BURST_INCR};

  logic [1:0]                m12_rvalid, m12_rready = 2'b11;
  logic [1:0][SLV_ID_W-1:0]  m12_rid;
  logic [1:0][DATA_W-1:0]    m12_rdata;
  logic [1:0][1:0]           m12_rresp;
  logic [1:0]                m12_rlast;

  // Slaves 0, 1, 2 signals
  logic [2:0]                s_awvalid, s_awready;
  logic [2:0][MST_ID_W-1:0]  s_awid;
  logic [2:0][ADDR_W-1:0]    s_awaddr;
  logic [2:0][7:0]           s_awlen;
  logic [2:0][2:0]           s_awsize;
  logic [2:0][1:0]           s_awburst;

  logic [2:0]                s_wvalid, s_wready;
  logic [2:0][DATA_W-1:0]    s_wdata;
  logic [2:0][STRB_W-1:0]    s_wstrb;
  logic [2:0]                s_wlast;

  logic [2:0]                s_bvalid, s_bready;
  logic [2:0][MST_ID_W-1:0]  s_bid;
  logic [2:0][1:0]           s_bresp;

  logic [2:0]                s_arvalid, s_arready;
  logic [2:0][MST_ID_W-1:0]  s_arid;
  logic [2:0][ADDR_W-1:0]    s_araddr;
  logic [2:0][7:0]           s_arlen;
  logic [2:0][2:0]           s_arsize;
  logic [2:0][1:0]           s_arburst;

  logic [2:0]                s_rvalid, s_rready;
  logic [2:0][MST_ID_W-1:0]  s_rid;
  logic [2:0][DATA_W-1:0]    s_rdata;
  logic [2:0][1:0]           s_rresp;
  logic [2:0]                s_rlast;

  logic _unused_tb;
  assign _unused_tb = &{1'b0, s_awsize, s_awburst, s_arsize, s_arburst};

  axi4_xbar_cdc_top #(
    .NO_RULES        (NO_RULES),
    .ADDR_W          (ADDR_W),
    .DATA_W          (DATA_W),
    .SLV_ID_W        (SLV_ID_W),
    .CDC_FIFO_DEPTH  (4),
    .SETTLE_CYCLES   (4),
    .WATCHDOG_CYCLES (256)
  ) dut (
    .m0_clk_i          (m0_clk),
    .m0_rst_ni         (m0_rst_n),
    .clk_i             (clk),
    .rst_ni            (rst_n),
    .addr_map_i        (addr_map),
    .m0_quiesce_req_i  (m0_quiesce_req),
    .m0_quiesced_o     (m0_quiesced),
    .m0_watchdog_err_o (m0_watchdog_err),

    .m0_axi_awvalid_i  (m0_awvalid),
    .m0_axi_awready_o  (m0_awready),
    .m0_axi_awid_i     (m0_awid),
    .m0_axi_awaddr_i   (m0_awaddr),
    .m0_axi_awlen_i    (m0_awlen),
    .m0_axi_awsize_i   (m0_awsize),
    .m0_axi_awburst_i  (m0_awburst),
    .m0_axi_wvalid_i   (m0_wvalid),
    .m0_axi_wready_o   (m0_wready),
    .m0_axi_wdata_i    (m0_wdata),
    .m0_axi_wstrb_i    (m0_wstrb),
    .m0_axi_wlast_i    (m0_wlast),
    .m0_axi_bvalid_o   (m0_bvalid),
    .m0_axi_bready_i   (m0_bready),
    .m0_axi_bid_o      (m0_bid),
    .m0_axi_bresp_o    (m0_bresp),
    .m0_axi_arvalid_i  (m0_arvalid),
    .m0_axi_arready_o  (m0_arready),
    .m0_axi_arid_i     (m0_arid),
    .m0_axi_araddr_i   (m0_araddr),
    .m0_axi_arlen_i    (m0_arlen),
    .m0_axi_arsize_i   (m0_arsize),
    .m0_axi_arburst_i  (m0_arburst),
    .m0_axi_rvalid_o   (m0_rvalid),
    .m0_axi_rready_i   (m0_rready),
    .m0_axi_rid_o      (m0_rid),
    .m0_axi_rdata_o    (m0_rdata),
    .m0_axi_rresp_o    (m0_rresp),
    .m0_axi_rlast_o    (m0_rlast),

    .m12_axi_awvalid_i (m12_awvalid),
    .m12_axi_awready_o (m12_awready),
    .m12_axi_awid_i    (m12_awid),
    .m12_axi_awaddr_i  (m12_awaddr),
    .m12_axi_awlen_i   (m12_awlen),
    .m12_axi_awsize_i  (m12_awsize),
    .m12_axi_awburst_i (m12_awburst),
    .m12_axi_wvalid_i  (m12_wvalid),
    .m12_axi_wready_o  (m12_wready),
    .m12_axi_wdata_i   (m12_wdata),
    .m12_axi_wstrb_i   (m12_wstrb),
    .m12_axi_wlast_i   (m12_wlast),
    .m12_axi_bvalid_o  (m12_bvalid),
    .m12_axi_bready_i  (m12_bready),
    .m12_axi_bid_o     (m12_bid),
    .m12_axi_bresp_o   (m12_bresp),
    .m12_axi_arvalid_i (m12_arvalid),
    .m12_axi_arready_o (m12_arready),
    .m12_axi_arid_i    (m12_arid),
    .m12_axi_araddr_i  (m12_araddr),
    .m12_axi_arlen_i   (m12_arlen),
    .m12_axi_arsize_i  (m12_arsize),
    .m12_axi_arburst_i (m12_arburst),
    .m12_axi_rvalid_o  (m12_rvalid),
    .m12_axi_rready_i  (m12_rready),
    .m12_axi_rid_o     (m12_rid),
    .m12_axi_rdata_o   (m12_rdata),
    .m12_axi_rresp_o   (m12_rresp),
    .m12_axi_rlast_o   (m12_rlast),

    .s_axi_awvalid_o   (s_awvalid),
    .s_axi_awready_i   (s_awready),
    .s_axi_awid_o      (s_awid),
    .s_axi_awaddr_o    (s_awaddr),
    .s_axi_awlen_o     (s_awlen),
    .s_axi_awsize_o    (s_awsize),
    .s_axi_awburst_o   (s_awburst),
    .s_axi_wvalid_o    (s_wvalid),
    .s_axi_wready_i    (s_wready),
    .s_axi_wdata_o     (s_wdata),
    .s_axi_wstrb_o     (s_wstrb),
    .s_axi_wlast_o     (s_wlast),
    .s_axi_bvalid_i    (s_bvalid),
    .s_axi_bready_o    (s_bready),
    .s_axi_bid_i       (s_bid),
    .s_axi_bresp_i     (s_bresp),
    .s_axi_arvalid_o   (s_arvalid),
    .s_axi_arready_i   (s_arready),
    .s_axi_arid_o      (s_arid),
    .s_axi_araddr_o    (s_araddr),
    .s_axi_arlen_o     (s_arlen),
    .s_axi_arsize_o    (s_arsize),
    .s_axi_arburst_o   (s_arburst),
    .s_axi_rvalid_i    (s_rvalid),
    .s_axi_rready_o    (s_rready),
    .s_axi_rid_i       (s_rid),
    .s_axi_rdata_i     (s_rdata),
    .s_axi_rresp_i     (s_rresp),
    .s_axi_rlast_i     (s_rlast)
  );

  // ---------------------------------------------------------------------------
  // Memory-Backed AXI4 Subordinate BFMs w/ Randomized Latency & Backpressure
  // ---------------------------------------------------------------------------
  logic [31:0] slv_mem [3][256];
  logic        slv_stall_en = 1'b1;

  for (genvar s = 0; s < 3; s++) begin : gen_slv_bfm
    logic [MST_ID_W-1:0] aw_id_q   [8];
    logic [ADDR_W-1:0]   aw_addr_q [8];
    logic [7:0]          aw_len_q  [8];
    logic [2:0]          aw_wr_ptr, aw_rd_ptr;
    logic [3:0]          aw_cnt;
    logic [7:0]          w_beat_q;

    logic [MST_ID_W-1:0] b_id_q    [8];
    logic [3:0]          b_tmr_q   [8];
    logic [2:0]          b_wr_ptr, b_rd_ptr;
    logic [3:0]          b_cnt;

    logic [MST_ID_W-1:0] ar_id_q   [8];
    logic [ADDR_W-1:0]   ar_addr_q [8];
    logic [7:0]          ar_len_q  [8];
    logic [3:0]          ar_tmr_q  [8];
    logic [2:0]          ar_wr_ptr, ar_rd_ptr;
    logic [3:0]          ar_cnt;
    logic [7:0]          r_beat_q;

    logic aw_stall_q, w_stall_q, ar_stall_q;
    logic aw_push, w_fire, aw_pop, b_pop, ar_push, r_fire, ar_pop;
    logic [7:0] w_word_idx, r_word_idx;

    assign s_awready[s] = (aw_cnt < 4'd8) && (!slv_stall_en || !aw_stall_q);
    assign aw_push      = s_awvalid[s] && s_awready[s];

    assign s_wready[s]  = (aw_cnt > 4'd0) && (b_cnt < 4'd8) && (!slv_stall_en || !w_stall_q);
    assign w_fire       = s_wvalid[s] && s_wready[s];
    assign aw_pop       = w_fire && s_wlast[s];
    assign w_word_idx   = aw_addr_q[aw_rd_ptr][9:2] + w_beat_q;

    assign s_bvalid[s]  = (b_cnt > 4'd0) && (b_tmr_q[b_rd_ptr] == 4'd0);
    assign s_bid[s]     = b_id_q[b_rd_ptr];
    assign s_bresp[s]   = RESP_OKAY;
    assign b_pop        = s_bvalid[s] && s_bready[s];

    assign s_arready[s] = (ar_cnt < 4'd8) && (!slv_stall_en || !ar_stall_q);
    assign ar_push      = s_arvalid[s] && s_arready[s];

    assign s_rvalid[s]  = (ar_cnt > 4'd0) && (ar_tmr_q[ar_rd_ptr] == 4'd0);
    assign r_word_idx   = ar_addr_q[ar_rd_ptr][9:2] + r_beat_q;
    assign s_rid[s]     = ar_id_q[ar_rd_ptr];
    assign s_rdata[s]   = slv_mem[s][r_word_idx];
    assign s_rresp[s]   = RESP_OKAY;
    assign s_rlast[s]   = (r_beat_q == ar_len_q[ar_rd_ptr]);
    assign r_fire       = s_rvalid[s] && s_rready[s];
    assign ar_pop       = r_fire && s_rlast[s];

    always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        aw_wr_ptr  <= 3'd0;
        aw_rd_ptr  <= 3'd0;
        aw_cnt     <= 4'd0;
        w_beat_q   <= 8'd0;
        b_wr_ptr   <= 3'd0;
        b_rd_ptr   <= 3'd0;
        b_cnt      <= 4'd0;
        ar_wr_ptr  <= 3'd0;
        ar_rd_ptr  <= 3'd0;
        ar_cnt     <= 4'd0;
        r_beat_q   <= 8'd0;
        aw_stall_q <= 1'b0;
        w_stall_q  <= 1'b0;
        ar_stall_q <= 1'b0;
        for (int unsigned i = 0; i < 8; i++) begin
          b_tmr_q[i]  <= 4'd0;
          ar_tmr_q[i] <= 4'd0;
        end
      end else begin
        aw_stall_q <= ($urandom_range(3, 0) == 0);
        w_stall_q  <= ($urandom_range(3, 0) == 0);
        ar_stall_q <= ($urandom_range(3, 0) == 0);

        if (aw_push) begin
          aw_id_q[aw_wr_ptr]   <= s_awid[s];
          aw_addr_q[aw_wr_ptr] <= s_awaddr[s];
          aw_len_q[aw_wr_ptr]  <= s_awlen[s];
          aw_wr_ptr            <= aw_wr_ptr + 3'd1;
        end
        if (aw_pop) begin
          aw_rd_ptr <= aw_rd_ptr + 3'd1;
        end
        aw_cnt <= aw_cnt + 4'(aw_push) - 4'(aw_pop);

        if (w_fire) begin
          assert (s_wlast[s] == (w_beat_q == aw_len_q[aw_rd_ptr]))
            else $fatal(1, "Slave %0d WLAST protocol violation on beat %0d (exp len %0d)",
                        s, w_beat_q, aw_len_q[aw_rd_ptr]);
          for (int unsigned b = 0; b < 4; b++) begin
            if (s_wstrb[s][b]) begin
              slv_mem[s][w_word_idx][8*b +: 8] <= s_wdata[s][8*b +: 8];
            end
          end
        end
        if (aw_pop) begin
          w_beat_q <= 8'd0;
        end else if (w_fire) begin
          w_beat_q <= w_beat_q + 8'd1;
        end

        for (int unsigned i = 0; i < 8; i++) begin
          if (b_tmr_q[i] > 4'd0) begin
            b_tmr_q[i] <= b_tmr_q[i] - 4'd1;
          end
        end
        if (aw_pop) begin
          b_id_q[b_wr_ptr]  <= aw_id_q[aw_rd_ptr];
          b_tmr_q[b_wr_ptr] <= 4'($urandom_range(6, 0));
          b_wr_ptr          <= b_wr_ptr + 3'd1;
        end
        if (b_pop) begin
          b_rd_ptr <= b_rd_ptr + 3'd1;
        end
        b_cnt <= b_cnt + 4'(aw_pop) - 4'(b_pop);

        for (int unsigned i = 0; i < 8; i++) begin
          if (ar_tmr_q[i] > 4'd0) begin
            ar_tmr_q[i] <= ar_tmr_q[i] - 4'd1;
          end
        end
        if (ar_push) begin
          ar_id_q[ar_wr_ptr]   <= s_arid[s];
          ar_addr_q[ar_wr_ptr] <= s_araddr[s];
          ar_len_q[ar_wr_ptr]  <= s_arlen[s];
          ar_tmr_q[ar_wr_ptr]  <= 4'($urandom_range(6, 0));
          ar_wr_ptr            <= ar_wr_ptr + 3'd1;
        end
        if (ar_pop) begin
          ar_rd_ptr <= ar_rd_ptr + 3'd1;
        end
        ar_cnt <= ar_cnt + 4'(ar_push) - 4'(ar_pop);

        if (ar_pop) begin
          r_beat_q <= 8'd0;
        end else if (r_fire) begin
          r_beat_q <= r_beat_q + 8'd1;
        end
      end
    end

    assert property (@(posedge clk) disable iff (!rst_n)
      (s_awvalid[s] && !s_awready[s]) |=> (s_awvalid[s] && $stable(s_awid[s]) && $stable(s_awaddr[s])))
      else $fatal(1, "AXI4 S%0d AW stability violation", s);

    assert property (@(posedge clk) disable iff (!rst_n)
      (s_wvalid[s] && !s_wready[s]) |=> (s_wvalid[s] && $stable(s_wdata[s]) && $stable(s_wstrb[s]) && $stable(s_wlast[s])))
      else $fatal(1, "AXI4 S%0d W stability violation", s);

    assert property (@(posedge clk) disable iff (!rst_n)
      (s_arvalid[s] && !s_arready[s]) |=> (s_arvalid[s] && $stable(s_arid[s]) && $stable(s_araddr[s])))
      else $fatal(1, "AXI4 S%0d AR stability violation", s);
  end

  // ---------------------------------------------------------------------------
  // Per-(Master, ID) Out-of-Order Scoreboard & Golden Memory Model
  // ---------------------------------------------------------------------------
  typedef struct packed {
    logic [1:0]  resp;
    logic [1:0]  slv;
    logic [7:0]  word_base;
    logic [7:0]  len;
  } b_exp_t;

  typedef struct packed {
    logic [31:0] data;
    logic [1:0]  resp;
    logic        last;
    logic [1:0]  slv;
    logic [7:0]  word;
  } r_exp_t;

  logic [31:0] golden_mem   [3][256];
  int unsigned wr_pending   [3][3][256];
  int unsigned rd_pending   [3][3][256];
  b_exp_t      exp_b_q      [3][16][$];
  r_exp_t      exp_r_q      [3][16][$];
  int unsigned m_b_checked [3];
  int unsigned m_r_checked [3];
  bit          m0_ignore_resp = 1'b0;

  // M0, M1, M2 behavioral response scoreboard monitors
  /* verilator lint_off BLKSEQ */
  always @(posedge m0_clk) begin
    if (m0_rst_n && !m0_ignore_resp) begin
      if (m0_bvalid && m0_bready) begin
        b_exp_t exp_b;
        assert (exp_b_q[0][m0_bid].size() > 0)
          else $fatal(1, "M0 unexpected B response for ID %0h", m0_bid);
        exp_b = exp_b_q[0][m0_bid].pop_front();
        assert (m0_bresp == exp_b.resp)
          else $fatal(1, "M0 BRESP mismatch ID %0h: got %0b exp %0b", m0_bid, m0_bresp, exp_b.resp);
        if (exp_b.slv < 2'd3) begin
          for (int unsigned k = 0; k <= int'(exp_b.len); k++) begin
            wr_pending[0][exp_b.slv][int'(exp_b.word_base) + k]--;
          end
        end
        m_b_checked[0]++;
      end

      if (m0_rvalid && m0_rready) begin
        r_exp_t exp_r;
        assert (exp_r_q[0][m0_rid].size() > 0)
          else $fatal(1, "M0 unexpected R beat for ID %0h", m0_rid);
        exp_r = exp_r_q[0][m0_rid].pop_front();
        assert (m0_rresp == exp_r.resp)
          else $fatal(1, "M0 RRESP mismatch ID %0h: got %0b exp %0b", m0_rid, m0_rresp, exp_r.resp);
        assert (m0_rlast == exp_r.last)
          else $fatal(1, "M0 RLAST mismatch ID %0h: got %0b exp %0b", m0_rid, m0_rlast, exp_r.last);
        if (exp_r.resp == RESP_OKAY) begin
          rd_pending[0][exp_r.slv][exp_r.word]--;
          assert (m0_rdata == exp_r.data)
            else $fatal(1, "M0 RDATA mismatch ID %0h (S%0d word %0d, slv_mem=%08h): got %08h exp %08h",
                        m0_rid, exp_r.slv, exp_r.word, slv_mem[exp_r.slv][exp_r.word], m0_rdata, exp_r.data);
        end
        m_r_checked[0]++;
      end
    end
  end

  // M1 & M2 response scoreboard monitors
  for (genvar m12 = 0; m12 < 2; m12++) begin : gen_m12_sb
    localparam int unsigned M_ID = m12 + 1;
    always @(posedge clk) begin
      if (rst_n) begin
        if (m12_bvalid[m12] && m12_bready[m12]) begin
          b_exp_t exp_b;
          assert (exp_b_q[M_ID][m12_bid[m12]].size() > 0)
            else $fatal(1, "M%0d unexpected B response for ID %0h", M_ID, m12_bid[m12]);
          exp_b = exp_b_q[M_ID][m12_bid[m12]].pop_front();
          assert (m12_bresp[m12] == exp_b.resp)
            else $fatal(1, "M%0d BRESP mismatch ID %0h: got %0b exp %0b",
                        M_ID, m12_bid[m12], m12_bresp[m12], exp_b.resp);
          if (exp_b.slv < 2'd3) begin
            for (int unsigned k = 0; k <= int'(exp_b.len); k++) begin
              wr_pending[M_ID][exp_b.slv][int'(exp_b.word_base) + k]--;
            end
          end
          m_b_checked[M_ID]++;
        end

        if (m12_rvalid[m12] && m12_rready[m12]) begin
          r_exp_t exp_r;
          assert (exp_r_q[M_ID][m12_rid[m12]].size() > 0)
            else $fatal(1, "M%0d unexpected R beat for ID %0h", M_ID, m12_rid[m12]);
          exp_r = exp_r_q[M_ID][m12_rid[m12]].pop_front();
          assert (m12_rresp[m12] == exp_r.resp)
            else $fatal(1, "M%0d RRESP mismatch ID %0h: got %0b exp %0b",
                        M_ID, m12_rid[m12], m12_rresp[m12], exp_r.resp);
          assert (m12_rlast[m12] == exp_r.last)
            else $fatal(1, "M%0d RLAST mismatch ID %0h: got %0b exp %0b",
                        M_ID, m12_rid[m12], m12_rlast[m12], exp_r.last);
          if (exp_r.resp == RESP_OKAY) begin
            rd_pending[M_ID][exp_r.slv][exp_r.word]--;
            assert (m12_rdata[m12] == exp_r.data)
              else $fatal(1, "M%0d RDATA mismatch ID %0h (S%0d word %0d): got %08h exp %08h",
                          M_ID, m12_rid[m12], exp_r.slv, exp_r.word, m12_rdata[m12], exp_r.data);
          end
          m_r_checked[M_ID]++;
        end
      end
    end
  end

  /* verilator lint_on BLKSEQ */

  // ---------------------------------------------------------------------------
  // Constrained-Random Master Traffic Generators
  // ---------------------------------------------------------------------------
  function automatic logic [31:0] make_addr(input int unsigned slv, input logic [7:0] word_off);
    if (slv < 3) begin
      return {12'h000, 4'(slv), 6'h00, word_off, 2'b00};
    end else begin
      return {16'hDEAD, 6'h00, word_off, 2'b00};
    end
  endfunction

  task automatic run_m0_traffic(input int unsigned num_txns);
    for (int unsigned t = 0; t < num_txns; t++) begin
      int unsigned slv, base_off, word_base, len;
      logic [3:0]  id;
      bit          do_write;
      logic [31:0] addr;

      if (!m0_rst_n) begin
        return;
      end

      slv      = $urandom_range(3, 0);
      len      = $urandom_range(5, 0);
      id       = 4'($urandom_range(7, 0));
      base_off = $urandom_range(55, 0);
      word_base = base_off; // M0 owns words [0..63]
      addr     = make_addr(slv, 8'(word_base));

      do_write = ($urandom_range(1, 0) == 1);
      if (slv < 3) begin
        bit has_wr, has_rd;
        has_wr = 1'b0;
        has_rd = 1'b0;
        for (int unsigned b = 0; b <= len; b++) begin
          if (wr_pending[0][slv][word_base + b] != 0) has_wr = 1'b1;
          if (rd_pending[0][slv][word_base + b] != 0) has_rd = 1'b1;
        end
        if (has_wr && has_rd) begin
          @(posedge m0_clk);
          continue;
        end else if (has_wr) begin
          do_write = 1'b1;
        end else if (has_rd) begin
          do_write = 1'b0;
        end
      end

      if (do_write) begin
        b_exp_t exp_b;
        logic [31:0] beat_data [8];
        logic [3:0]  beat_strb [8];

        exp_b = '{resp: (slv == 3) ? RESP_DECERR : RESP_OKAY,
                  slv: 2'(slv), word_base: 8'(word_base), len: 8'(len)};
        for (int unsigned b = 0; b <= len; b++) begin
          beat_data[b] = $urandom();
          beat_strb[b] = 4'($urandom_range(15, 1));
          if (slv < 3) begin
            wr_pending[0][slv][word_base + b]++;
            for (int unsigned lane = 0; lane < 4; lane++) begin
              if (beat_strb[b][lane]) begin
                golden_mem[slv][word_base + b][8*lane +: 8] = beat_data[b][8*lane +: 8];
              end
            end
          end
        end
        exp_b_q[0][id].push_back(exp_b);

        fork
          begin
            @(posedge m0_clk);
            if (!m0_rst_n) begin
              m0_awvalid <= 1'b0;
            end else begin
              #1ns;
              m0_awvalid <= 1'b1;
              m0_awid    <= id;
              m0_awaddr  <= addr;
              m0_awlen   <= 8'(len);
              do @(posedge m0_clk); while (m0_rst_n && !m0_awready);
              #1ns;
              m0_awvalid <= 1'b0;
            end
          end
          begin
            for (int unsigned b = 0; b <= len; b++) begin
              repeat ($urandom_range(1, 0)) @(posedge m0_clk);
              if (!m0_rst_n) begin
                break;
              end
              @(posedge m0_clk);
              if (!m0_rst_n) begin
                break;
              end
              #1ns;
              m0_wvalid <= 1'b1;
              m0_wdata  <= beat_data[b];
              m0_wstrb  <= beat_strb[b];
              m0_wlast  <= (b == len);
              do @(posedge m0_clk); while (m0_rst_n && !m0_wready);
              #1ns;
              m0_wvalid <= 1'b0;
              m0_wlast  <= 1'b0;
            end
            m0_wvalid <= 1'b0;
            m0_wlast  <= 1'b0;
          end
        join
      end else begin
        for (int unsigned b = 0; b <= len; b++) begin
          r_exp_t exp_r;
          if (slv < 3) rd_pending[0][slv][word_base + b]++;
          exp_r = '{data: (slv < 3) ? golden_mem[slv][word_base + b] : 32'h0,
                    resp: (slv == 3) ? RESP_DECERR : RESP_OKAY,
                    last: (b == len),
                    slv:  2'(slv),
                    word: 8'(word_base + b)};
          exp_r_q[0][id].push_back(exp_r);
        end
        @(posedge m0_clk);
        if (!m0_rst_n) begin
          m0_arvalid <= 1'b0;
          return;
        end
        #1ns;
        m0_arvalid <= 1'b1;
        m0_arid    <= id;
        m0_araddr  <= addr;
        m0_arlen   <= 8'(len);
        do @(posedge m0_clk); while (m0_rst_n && !m0_arready);
        #1ns;
        m0_arvalid <= 1'b0;
      end
    end
  endtask

  task automatic run_m12_traffic(input int unsigned m12, input int unsigned num_txns);
    int unsigned M_ID;
    M_ID = m12 + 1;
    for (int unsigned t = 0; t < num_txns; t++) begin
      int unsigned slv, base_off, word_base, len;
      logic [3:0]  id;
      bit          do_write;
      logic [31:0] addr;

      slv       = $urandom_range(3, 0);
      len       = $urandom_range(6, 0);
      id        = 4'($urandom_range(7, 0));
      base_off  = $urandom_range(55, 0);
      word_base = (M_ID * 64) + base_off; // M1 owns [64..127], M2 owns [128..191]
      addr      = make_addr(slv, 8'(word_base));

      do_write = ($urandom_range(1, 0) == 1);
      if (slv < 3) begin
        bit has_wr, has_rd;
        has_wr = 1'b0;
        has_rd = 1'b0;
        for (int unsigned b = 0; b <= len; b++) begin
          if (wr_pending[M_ID][slv][word_base + b] != 0) has_wr = 1'b1;
          if (rd_pending[M_ID][slv][word_base + b] != 0) has_rd = 1'b1;
        end
        if (has_wr && has_rd) begin
          @(posedge clk);
          continue;
        end else if (has_wr) begin
          do_write = 1'b1;
        end else if (has_rd) begin
          do_write = 1'b0;
        end
      end

      if (do_write) begin
        b_exp_t exp_b;
        logic [31:0] beat_data [8];
        logic [3:0]  beat_strb [8];

        exp_b = '{resp: (slv == 3) ? RESP_DECERR : RESP_OKAY,
                  slv: 2'(slv), word_base: 8'(word_base), len: 8'(len)};
        for (int unsigned b = 0; b <= len; b++) begin
          beat_data[b] = $urandom();
          beat_strb[b] = 4'($urandom_range(15, 1));
          if (slv < 3) begin
            wr_pending[M_ID][slv][word_base + b]++;
            for (int unsigned lane = 0; lane < 4; lane++) begin
              if (beat_strb[b][lane]) begin
                golden_mem[slv][word_base + b][8*lane +: 8] = beat_data[b][8*lane +: 8];
              end
            end
          end
        end
        exp_b_q[M_ID][id].push_back(exp_b);

        fork
          begin
            @(posedge clk); #1ns;
            m12_awvalid[m12] <= 1'b1;
            m12_awid[m12]    <= id;
            m12_awaddr[m12]  <= addr;
            m12_awlen[m12]   <= 8'(len);
            do @(posedge clk); while (!m12_awready[m12]);
            #1ns;
            m12_awvalid[m12] <= 1'b0;
          end
          begin
            for (int unsigned b = 0; b <= len; b++) begin
              repeat ($urandom_range(1, 0)) @(posedge clk);
              @(posedge clk); #1ns;
              m12_wvalid[m12] <= 1'b1;
              m12_wdata[m12]  <= beat_data[b];
              m12_wstrb[m12]  <= beat_strb[b];
              m12_wlast[m12]  <= (b == len);
              do @(posedge clk); while (!m12_wready[m12]);
              #1ns;
              m12_wvalid[m12] <= 1'b0;
              m12_wlast[m12]  <= 1'b0;
            end
          end
        join
      end else begin
        for (int unsigned b = 0; b <= len; b++) begin
          r_exp_t exp_r;
          if (slv < 3) rd_pending[M_ID][slv][word_base + b]++;
          exp_r = '{data: (slv < 3) ? golden_mem[slv][word_base + b] : 32'h0,
                    resp: (slv == 3) ? RESP_DECERR : RESP_OKAY,
                    last: (b == len),
                    slv:  2'(slv),
                    word: 8'(word_base + b)};
          exp_r_q[M_ID][id].push_back(exp_r);
        end
        @(posedge clk); #1ns;
        m12_arvalid[m12] <= 1'b1;
        m12_arid[m12]    <= id;
        m12_araddr[m12]  <= addr;
        m12_arlen[m12]   <= 8'(len);
        do @(posedge clk); while (!m12_arready[m12]);
        #1ns;
        m12_arvalid[m12] <= 1'b0;
      end
    end
  endtask

  task automatic wait_all_drained(input int unsigned max_cycles);
    int unsigned cyc;
    bit busy;
    cyc = 0;
    do begin
      @(posedge clk);
      busy = 1'b0;
      for (int unsigned m = 0; m < 3; m++) begin
        for (int unsigned id = 0; id < 16; id++) begin
          if (exp_b_q[m][id].size() != 0 || exp_r_q[m][id].size() != 0) begin
            busy = 1'b1;
          end
        end
      end
      cyc++;
    end while (busy && cyc < max_cycles);
    assert (!busy) else $fatal(1, "Timeout waiting for in-flight scoreboard transactions to drain!");
  endtask

  // ---------------------------------------------------------------------------
  // Main Constrained-Random Campaign
  // ---------------------------------------------------------------------------
  initial begin
    for (int unsigned s = 0; s < 3; s++) begin
      for (int unsigned w = 0; w < 256; w++) begin
        slv_mem[s][w]    = 32'h0;
        golden_mem[s][w] = 32'h0;
      end
    end

    repeat (5) @(posedge clk);
    rst_n    = 1'b1;
    m0_rst_n = 1'b1;
    repeat (5) @(posedge clk);

    // Phase A: Fast M0 (6.2ns vs 10ns core) - 120 concurrent bursts
    $display("[RAND PHASE A] Fast M0 (6.2ns) vs 10ns Core: 120 concurrent random bursts...");
    m0_half_period = 3.1ns;
    fork
      run_m0_traffic (40);
      run_m12_traffic(0, 40);
      run_m12_traffic(1, 40);
    join
    wait_all_drained(2000);

    // Phase B: Slow Prime M0 (17.3ns vs 10ns core) + Deterministic Mid-Burst M0 Reset & Drain
    $display("[RAND PHASE B] Slow Prime M0 (17.3ns) + Mid-Burst M0 Reset & Drain...");
    m0_half_period = 8.65ns;
    fork
      begin
        run_m0_traffic(15);
        // Drain M0's prior bursts before launching an explicit mid-burst reset victim
        begin
          int unsigned d_cyc;
          bit m0_busy;
          d_cyc = 0;
          do begin
            @(posedge clk);
            m0_busy = 1'b0;
            for (int unsigned id = 0; id < 16; id++) begin
              if (exp_b_q[0][id].size() != 0 || exp_r_q[0][id].size() != 0) m0_busy = 1'b1;
            end
            d_cyc++;
          end while (m0_busy && d_cyc < 1000);
        end

        // Pre-populate words [18..19] with non-zero sentinels so dummy beats with non-zero WSTRB corrupt them
        slv_mem[2][18]    = 32'hDEAD_BEEF;
        slv_mem[2][19]    = 32'hCAFE_BABE;
        golden_mem[2][18] = 32'hDEAD_BEEF;
        golden_mem[2][19] = 32'hCAFE_BABE;

        // Launch a 4-beat write to S2 words [16..19]; update golden_mem ONLY for beats [0..1]
        golden_mem[2][16] = 32'hFACE_0010;
        golden_mem[2][17] = 32'hFACE_0011;
        @(posedge m0_clk); #1ns;
        m0_awvalid <= 1'b1;
        m0_awid    <= 4'hE;
        m0_awaddr  <= make_addr(2, 8'd16);
        m0_awlen   <= 8'd3;
        do @(posedge m0_clk); while (!m0_awready);
        #1ns;
        m0_awvalid <= 1'b0;

        m0_wvalid <= 1'b1; m0_wdata <= 32'hFACE_0010; m0_wstrb <= 4'hF; m0_wlast <= 1'b0;
        do @(posedge m0_clk); while (!m0_wready);
        #1ns;
        m0_wvalid <= 1'b1; m0_wdata <= 32'hFACE_0011; m0_wstrb <= 4'hF; m0_wlast <= 1'b0;
        do @(posedge m0_clk); while (!m0_wready);
        #1ns;
        m0_wvalid <= 1'b0;

        // Wait for beat 1 to land in slave 2 (bounded) before mid-burst M0 reset
        begin
          int unsigned w_cyc;
          w_cyc = 0;
          while ((slv_mem[2][17] !== 32'hFACE_0011) && (w_cyc < 200)) begin
            @(posedge clk);
            w_cyc++;
          end
          assert (w_cyc < 200)
            else $fatal(1, "beat 1 never reached slave 2 within 200 cycles");
        end
        m0_ignore_resp = 1'b1;
        m0_rst_n       = 1'b0;
        begin
          int unsigned q_cyc;
          q_cyc = 0;
          while (!m0_quiesced && q_cyc < 200) begin
            @(posedge clk);
            q_cyc++;
          end
          assert (m0_quiesced && !m0_watchdog_err)
            else $fatal(1, "Phase B M0 CDC bridge failed to quiesce cleanly!");
        end
        repeat (5) @(posedge m0_clk);
        m0_rst_n       = 1'b1;
        m0_ignore_resp = 1'b0;
        repeat (6) @(posedge clk);
        run_m0_traffic(25);
      end
      run_m12_traffic(0, 45);
      run_m12_traffic(1, 45);
    join
    wait_all_drained(2500);

    // Phase C: Near-Harmonic M0 (10.1ns vs 10.0ns core - beat-frequency CDC stress)
    $display("[RAND PHASE C] Near-Harmonic M0 (10.1ns vs 10.0ns): 120 concurrent random bursts...");
    m0_half_period = 5.05ns;
    fork
      run_m0_traffic (40);
      run_m12_traffic(0, 40);
      run_m12_traffic(1, 40);
    join
    wait_all_drained(2500);

    // Final Full-Memory Golden Integrity Sweep across S0, S1, S2
    for (int unsigned s = 0; s < 3; s++) begin
      for (int unsigned w = 0; w < 192; w++) begin
        assert (slv_mem[s][w] == golden_mem[s][w])
          else $fatal(1, "Final Memory Mismatch S%0d word %0d: got %08h exp %08h",
                      s, w, slv_mem[s][w], golden_mem[s][w]);
      end
    end

    $display("==========================================================");
    $display("RANDOMIZED SUITE PASSED: %0d B-resps, %0d R-beats checked!",
             m_b_checked[0] + m_b_checked[1] + m_b_checked[2], m_r_checked[0] + m_r_checked[1] + m_r_checked[2]);
    $display("==========================================================");
    $finish;
  end


endmodule
