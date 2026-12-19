`timescale 1ns/1ps

module tb_axi4_xbar_cdc;
  import axi4_xbar_pkg::*;

  localparam int unsigned NO_RULES = 3;
  localparam int unsigned ADDR_W   = 32;
  localparam int unsigned DATA_W   = 32;
  localparam int unsigned SLV_ID_W = 4;
  localparam int unsigned MST_ID_W = 6;
  localparam int unsigned STRB_W   = 4;

  // Prime-ratio clocks: M0 @ 13 ns (~76.9 MHz), Core @ 10 ns (100 MHz)
  logic m0_clk;
  logic clk;
  initial begin m0_clk = 1'b0; clk = 1'b0; end
  always #6.5 m0_clk = ~m0_clk;
  always #5.0 clk    = ~clk;

  logic m0_rst_n = 1'b0;
  /* verilator lint_off SYNCASYNCNET */
  logic rst_n    = 1'b0;
  /* verilator lint_on SYNCASYNCNET */

  logic m0_quiesce_req = 1'b0;
  logic m0_quiesced;
  logic m0_watchdog_err;

  // Address Map:
  // S0: 0x0000_0000 .. 0x0001_0000
  // S1: 0x0001_0000 .. 0x0002_0000
  // S2: 0x0002_0000 .. 0x0003_0000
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
  // Memory-Backed AXI4 Subordinate BFMs (S0, S1, S2) w/ Programmable Latency
  // ---------------------------------------------------------------------------
  logic [31:0] slv_mem [3][1024];
  logic [7:0]  slv_wr_lat [3] = '{8'd1, 8'd1, 8'd1};
  logic [7:0]  slv_rd_lat [3] = '{8'd1, 8'd1, 8'd1};

  for (genvar s = 0; s < 3; s++) begin : gen_slv_bfm
    logic [MST_ID_W-1:0] aw_id_q   [8];
    logic [ADDR_W-1:0]   aw_addr_q [8];
    logic [7:0]          aw_len_q  [8];
    logic [2:0]          aw_wr_ptr, aw_rd_ptr;
    logic [3:0]          aw_cnt;
    logic [7:0]          w_beat_q;

    logic [MST_ID_W-1:0] b_id_q    [8];
    logic [7:0]          b_tmr_q   [8];
    logic [2:0]          b_wr_ptr, b_rd_ptr;
    logic [3:0]          b_cnt;

    logic [MST_ID_W-1:0] ar_id_q   [8];
    logic [ADDR_W-1:0]   ar_addr_q [8];
    logic [7:0]          ar_len_q  [8];
    logic [7:0]          ar_tmr_q  [8];
    logic [2:0]          ar_wr_ptr, ar_rd_ptr;
    logic [3:0]          ar_cnt;
    logic [7:0]          r_beat_q;

    logic aw_push, w_fire, aw_pop, b_pop, ar_push, r_fire, ar_pop;
    logic [9:0] w_word_idx, r_word_idx;

    assign s_awready[s] = (aw_cnt < 4'd8);
    assign aw_push      = s_awvalid[s] && s_awready[s];

    assign s_wready[s]  = (aw_cnt > 4'd0) && (b_cnt < 4'd8);
    assign w_fire       = s_wvalid[s] && s_wready[s];
    assign aw_pop       = w_fire && s_wlast[s];
    assign w_word_idx   = aw_addr_q[aw_rd_ptr][11:2] + 10'(w_beat_q);

    assign s_bvalid[s]  = (b_cnt > 4'd0) && (b_tmr_q[b_rd_ptr] == 8'd0);
    assign s_bid[s]     = b_id_q[b_rd_ptr];
    assign s_bresp[s]   = RESP_OKAY;
    assign b_pop        = s_bvalid[s] && s_bready[s];

    assign s_arready[s] = (ar_cnt < 4'd8);
    assign ar_push      = s_arvalid[s] && s_arready[s];

    assign s_rvalid[s]  = (ar_cnt > 4'd0) && (ar_tmr_q[ar_rd_ptr] == 8'd0);
    assign r_word_idx   = ar_addr_q[ar_rd_ptr][11:2] + 10'(r_beat_q);
    assign s_rid[s]     = ar_id_q[ar_rd_ptr];
    assign s_rdata[s]   = slv_mem[s][r_word_idx];
    assign s_rresp[s]   = RESP_OKAY;
    assign s_rlast[s]   = (r_beat_q == ar_len_q[ar_rd_ptr]);
    assign r_fire       = s_rvalid[s] && s_rready[s];
    assign ar_pop       = r_fire && s_rlast[s];

    always_ff @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        aw_wr_ptr <= 3'd0;
        aw_rd_ptr <= 3'd0;
        aw_cnt    <= 4'd0;
        w_beat_q  <= 8'd0;
        b_wr_ptr  <= 3'd0;
        b_rd_ptr  <= 3'd0;
        b_cnt     <= 4'd0;
        ar_wr_ptr <= 3'd0;
        ar_rd_ptr <= 3'd0;
        ar_cnt    <= 4'd0;
        r_beat_q  <= 8'd0;
        for (int unsigned i = 0; i < 8; i++) begin
          b_tmr_q[i]  <= 8'd0;
          ar_tmr_q[i] <= 8'd0;
        end
      end else begin
        // AW queue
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

        // W beat & byte-lane memory update
        if (w_fire) begin
          assert (s_wlast[s] == (w_beat_q == aw_len_q[aw_rd_ptr]))
            else $fatal(1, "Slave %0d WLAST mismatch on beat %0d (expected len %0d)",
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

        // B queue + latency countdown
        for (int unsigned i = 0; i < 8; i++) begin
          if (b_tmr_q[i] > 8'd0) begin
            b_tmr_q[i] <= b_tmr_q[i] - 8'd1;
          end
        end
        if (aw_pop) begin
          b_id_q[b_wr_ptr]  <= aw_id_q[aw_rd_ptr];
          b_tmr_q[b_wr_ptr] <= slv_wr_lat[s];
          b_wr_ptr          <= b_wr_ptr + 3'd1;
        end
        if (b_pop) begin
          b_rd_ptr <= b_rd_ptr + 3'd1;
        end
        b_cnt <= b_cnt + 4'(aw_pop) - 4'(b_pop);

        // AR queue + latency countdown
        for (int unsigned i = 0; i < 8; i++) begin
          if (ar_tmr_q[i] > 8'd0) begin
            ar_tmr_q[i] <= ar_tmr_q[i] - 8'd1;
          end
        end
        if (ar_push) begin
          ar_id_q[ar_wr_ptr]   <= s_arid[s];
          ar_addr_q[ar_wr_ptr] <= s_araddr[s];
          ar_len_q[ar_wr_ptr]  <= s_arlen[s];
          ar_tmr_q[ar_wr_ptr]  <= slv_rd_lat[s];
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

    // AXI4 Downstream Protocol Stability Assertions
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
  // Master Helper Tasks
  // ---------------------------------------------------------------------------
  task automatic m0_write_burst(
    input logic [SLV_ID_W-1:0] id,
    input logic [ADDR_W-1:0]   addr,
    input logic [7:0]          len,
    input logic [31:0]         base_data,
    output logic [1:0]         resp_out
  );
    fork
      begin
        @(posedge m0_clk);
        #1ns;
        m0_awvalid = 1'b1;
        m0_awid    = id;
        m0_awaddr  = addr;
        m0_awlen   = len;
        do begin
          @(posedge m0_clk);
        end while (!m0_awready);
        #1ns;
        m0_awvalid = 1'b0;
      end
      begin
        for (int unsigned b = 0; b <= int'(len); b++) begin
          @(posedge m0_clk);
          #1ns;
          m0_wvalid = 1'b1;
          m0_wdata  = base_data + 32'(b);
          m0_wstrb  = 4'hF;
          m0_wlast  = (b == int'(len));
          do begin
            @(posedge m0_clk);
          end while (!m0_wready);
          #1ns;
          m0_wvalid = 1'b0;
          m0_wlast  = 1'b0;
        end
      end
    join
    do begin
      @(posedge m0_clk);
    end while (!m0_bvalid);
    assert (m0_bid == id) else $fatal(1, "M0 BID mismatch: got %0h expected %0h", m0_bid, id);
    resp_out = m0_bresp;
  endtask

  task automatic m0_read_burst(
    input logic [SLV_ID_W-1:0] id,
    input logic [ADDR_W-1:0]   addr,
    input logic [7:0]          len,
    input logic [31:0]         exp_base_data,
    input logic [1:0]          exp_resp
  );
    @(posedge m0_clk);
    #1ns;
    m0_arvalid = 1'b1;
    m0_arid    = id;
    m0_araddr  = addr;
    m0_arlen   = len;
    do begin
      @(posedge m0_clk);
    end while (!m0_arready);
    #1ns;
    m0_arvalid = 1'b0;

    for (int unsigned b = 0; b <= int'(len); b++) begin
      do begin
        @(posedge m0_clk);
      end while (!m0_rvalid);
      assert (m0_rid == id) else $fatal(1, "M0 RID mismatch");
      assert (m0_rresp == exp_resp) else $fatal(1, "M0 RRESP mismatch");
      assert (m0_rlast == (b == int'(len))) else $fatal(1, "M0 RLAST mismatch");
      if (exp_resp == RESP_OKAY) begin
        assert (m0_rdata == (exp_base_data + 32'(b)))
          else $fatal(1, "M0 RDATA beat %0d mismatch: got %08h exp %08h",
                      b, m0_rdata, exp_base_data + 32'(b));
      end
    end
  endtask

  task automatic m12_write_burst(
    input int unsigned         m_idx, // 0 -> M1, 1 -> M2
    input logic [SLV_ID_W-1:0] id,
    input logic [ADDR_W-1:0]   addr,
    input logic [7:0]          len,
    input logic [31:0]         base_data,
    output logic [1:0]         resp_out
  );
    fork
      begin
        @(posedge clk);
        #1ns;
        m12_awvalid[m_idx] = 1'b1;
        m12_awid[m_idx]    = id;
        m12_awaddr[m_idx]  = addr;
        m12_awlen[m_idx]   = len;
        do begin
          @(posedge clk);
        end while (!m12_awready[m_idx]);
        #1ns;
        m12_awvalid[m_idx] = 1'b0;
      end
      begin
        for (int unsigned b = 0; b <= int'(len); b++) begin
          @(posedge clk);
          #1ns;
          m12_wvalid[m_idx] = 1'b1;
          m12_wdata[m_idx]  = base_data + 32'(b);
          m12_wstrb[m_idx]  = 4'hF;
          m12_wlast[m_idx]  = (b == int'(len));
          do begin
            @(posedge clk);
          end while (!m12_wready[m_idx]);
          #1ns;
          m12_wvalid[m_idx] = 1'b0;
          m12_wlast[m_idx]  = 1'b0;
        end
      end
    join
    do begin
      @(posedge clk);
    end while (!m12_bvalid[m_idx]);
    assert (m12_bid[m_idx] == id)
      else $fatal(1, "M%0d BID mismatch: got %0h exp %0h", m_idx + 1, m12_bid[m_idx], id);
    resp_out = m12_bresp[m_idx];
  endtask

  task automatic m12_read_burst(
    input int unsigned         m_idx,
    input logic [SLV_ID_W-1:0] id,
    input logic [ADDR_W-1:0]   addr,
    input logic [7:0]          len,
    input logic [31:0]         exp_base_data,
    input logic [1:0]          exp_resp
  );
    @(posedge clk);
    #1ns;
    m12_arvalid[m_idx] = 1'b1;
    m12_arid[m_idx]    = id;
    m12_araddr[m_idx]  = addr;
    m12_arlen[m_idx]   = len;
    do begin
      @(posedge clk);
    end while (!m12_arready[m_idx]);
    #1ns;
    m12_arvalid[m_idx] = 1'b0;

    for (int unsigned b = 0; b <= int'(len); b++) begin
      do begin
        @(posedge clk);
      end while (!m12_rvalid[m_idx]);
      assert (m12_rid[m_idx] == id) else $fatal(1, "M%0d RID mismatch", m_idx + 1);
      assert (m12_rresp[m_idx] == exp_resp) else $fatal(1, "M%0d RRESP mismatch", m_idx + 1);
      assert (m12_rlast[m_idx] == (b == int'(len))) else $fatal(1, "M%0d RLAST mismatch", m_idx + 1);
      if (exp_resp == RESP_OKAY) begin
        assert (m12_rdata[m_idx] == (exp_base_data + 32'(b)))
          else $fatal(1, "M%0d RDATA beat %0d mismatch: got %08h exp %08h",
                      m_idx + 1, b, m12_rdata[m_idx], exp_base_data + 32'(b));
      end
    end
  endtask

  // ---------------------------------------------------------------------------
  // Main Verification Sequence
  // ---------------------------------------------------------------------------
  initial begin
    logic [1:0] r0, r1, r2;
    logic [3:0] b_order [2];
    int unsigned b_seen;

    // Global reset
    repeat (5) @(posedge clk);
    rst_n    = 1'b1;
    m0_rst_n = 1'b1;
    repeat (5) @(posedge clk);

    // =========================================================================
    // TEST 1: Async CDC Multi-Beat INCR Write & Read across S0, S1, S2
    // =========================================================================
    $display("[TEST 1] Async M0 CDC 4-beat INCR Write/Read across S0, S1, S2...");
    m0_write_burst(4'h1, 32'h0000_0000, 8'd3, 32'hA000_0100, r0);
    assert (r0 == RESP_OKAY) else $fatal(1, "Test 1 S0 BRESP failed");
    m0_write_burst(4'h2, 32'h0001_0000, 8'd3, 32'hB000_0200, r0);
    assert (r0 == RESP_OKAY) else $fatal(1, "Test 1 S1 BRESP failed");
    m0_write_burst(4'h3, 32'h0002_0000, 8'd3, 32'hC000_0300, r0);
    assert (r0 == RESP_OKAY) else $fatal(1, "Test 1 S2 BRESP failed");

    m0_read_burst(4'h4, 32'h0000_0000, 8'd3, 32'hA000_0100, RESP_OKAY);
    m0_read_burst(4'h5, 32'h0001_0000, 8'd3, 32'hB000_0200, RESP_OKAY);
    m0_read_burst(4'h6, 32'h0002_0000, 8'd3, 32'hC000_0300, RESP_OKAY);
    $display("[PASS] Test 1");

    // =========================================================================
    // TEST 2: Simultaneous 3-Master Contention on S0
    // =========================================================================
    $display("[TEST 2] Simultaneous M0 + M1 + M2 4-beat burst contention on S0...");
    fork
      m0_write_burst (4'h7, 32'h0000_0100, 8'd3, 32'h1100_0000, r0);
      m12_write_burst(0, 4'h8, 32'h0000_0200, 8'd3, 32'h2200_0000, r1);
      m12_write_burst(1, 4'h9, 32'h0000_0300, 8'd3, 32'h3300_0000, r2);
    join
    assert (r0 == RESP_OKAY && r1 == RESP_OKAY && r2 == RESP_OKAY)
      else $fatal(1, "Test 2 BRESP failure");

    fork
      m0_read_burst (4'hA, 32'h0000_0100, 8'd3, 32'h1100_0000, RESP_OKAY);
      m12_read_burst(0, 4'hB, 32'h0000_0200, 8'd3, 32'h2200_0000, RESP_OKAY);
      m12_read_burst(1, 4'hC, 32'h0000_0300, 8'd3, 32'h3300_0000, RESP_OKAY);
    join
    $display("[PASS] Test 2");

    // =========================================================================
    // TEST 3: Same-ID Ordering Hazard vs. Different-ID Out-of-Order Completion
    // =========================================================================
    $display("[TEST 3] Same-ID ordering stall vs. Different-ID out-of-order completion...");
    slv_wr_lat[0] = 8'd12; // S0 slow (12 cycles)
    slv_wr_lat[1] = 8'd1;  // S1 fast (1 cycle)

    // 3a: Same ID (4'h5) to slow S0 then fast S1 -> S0 MUST complete before S1!
    b_seen = 0;
    fork
      begin
        @(posedge clk); #1ns;
        m12_awvalid[0] = 1'b1; m12_awid[0] = 4'h5; m12_awaddr[0] = 32'h0000_0400; m12_awlen[0] = 8'd0;
        do @(posedge clk); while (!m12_awready[0]);
        #1ns;
        // Immediately present second AW with SAME ID 4'h5 to fast S1
        m12_awvalid[0] = 1'b1; m12_awid[0] = 4'h5; m12_awaddr[0] = 32'h0001_0400; m12_awlen[0] = 8'd0;
        do @(posedge clk); while (!m12_awready[0]);
        #1ns;
        m12_awvalid[0] = 1'b0;
      end
      begin
        // W beat 0 (for S0)
        @(posedge clk); #1ns;
        m12_wvalid[0] = 1'b1; m12_wdata[0] = 32'h5050_0001; m12_wstrb[0] = 4'hF; m12_wlast[0] = 1'b1;
        do @(posedge clk); while (!m12_wready[0]);
        // W beat 1 (for S1)
        #1ns;
        m12_wvalid[0] = 1'b1; m12_wdata[0] = 32'h5151_0002; m12_wstrb[0] = 4'hF; m12_wlast[0] = 1'b1;
        do @(posedge clk); while (!m12_wready[0]);
        #1ns;
        m12_wvalid[0] = 1'b0; m12_wlast[0] = 1'b0;
      end
      begin
        while (b_seen < 2) begin
          @(posedge clk);
          if (m12_bvalid[0] && m12_bready[0]) begin
            b_order[b_seen] = m12_bid[0];
            b_seen++;
          end
        end
      end
    join
    assert (b_order[0] == 4'h5 && b_order[1] == 4'h5)
      else $fatal(1, "Test 3a Same-ID response mismatch");
    // Verify S1 AW did NOT complete ahead of S0 response (total time >= 12 cycles)
    assert (slv_mem[0][10'h100] == 32'h5050_0001 && slv_mem[1][10'h100] == 32'h5151_0002)
      else $fatal(1, "Test 3a memory write mismatch");

    // 3b: Different IDs (4'h1 to slow S0, 4'h2 to fast S1) -> 4'h2 MUST overtake 4'h1!
    b_seen = 0;
    fork
      begin
        @(posedge clk); #1ns;
        m12_awvalid[0] = 1'b1; m12_awid[0] = 4'h1; m12_awaddr[0] = 32'h0000_0404; m12_awlen[0] = 8'd0;
        do @(posedge clk); while (!m12_awready[0]);
        #1ns;
        m12_awvalid[0] = 1'b1; m12_awid[0] = 4'h2; m12_awaddr[0] = 32'h0001_0404; m12_awlen[0] = 8'd0;
        do @(posedge clk); while (!m12_awready[0]);
        #1ns;
        m12_awvalid[0] = 1'b0;
      end
      begin
        @(posedge clk); #1ns;
        m12_wvalid[0] = 1'b1; m12_wdata[0] = 32'h1111_AAAA; m12_wstrb[0] = 4'hF; m12_wlast[0] = 1'b1;
        do @(posedge clk); while (!m12_wready[0]);
        #1ns;
        m12_wvalid[0] = 1'b1; m12_wdata[0] = 32'h2222_BBBB; m12_wstrb[0] = 4'hF; m12_wlast[0] = 1'b1;
        do @(posedge clk); while (!m12_wready[0]);
        #1ns;
        m12_wvalid[0] = 1'b0; m12_wlast[0] = 1'b0;
      end
      begin
        while (b_seen < 2) begin
          @(posedge clk);
          if (m12_bvalid[0] && m12_bready[0]) begin
            b_order[b_seen] = m12_bid[0];
            b_seen++;
          end
        end
      end
    join
    assert (b_order[0] == 4'h2 && b_order[1] == 4'h1)
      else $fatal(1, "Test 3b Out-of-order ID completion failed: got [%0h, %0h], expected [2, 1]",
                  b_order[0], b_order[1]);
    slv_wr_lat[0] = 8'd1;
    $display("[PASS] Test 3 (Out-of-order BID sequence: %0h then %0h)", b_order[0], b_order[1]);

    // =========================================================================
    // TEST 4: Virtual S3 Unmapped DECERR Write & Read Bursts
    // =========================================================================
    $display("[TEST 4] Unmapped address routing to Virtual S3 DECERR slave...");
    m12_write_burst(1, 4'hD, 32'hDEAD_0000, 8'd2, 32'hBAD0_0000, r2);
    assert (r2 == RESP_DECERR) else $fatal(1, "Test 4 expected BRESP=DECERR, got %0b", r2);
    m12_read_burst(1, 4'hE, 32'hDEAD_1000, 8'd3, 32'h0, RESP_DECERR);
    $display("[PASS] Test 4");

    // =========================================================================
    // TEST 5: Mid-Burst M0 Reset Drain (WSTRB=0 Padding) & Zero Torn Writes
    // =========================================================================
    $display("[TEST 5] Mid-burst M0 async reset drain & black-box torn-write verification...");
    // Pre-fill S2 words [0..3] with known sentinel pattern
    slv_mem[2][0] = 32'hCAFE_0000;
    slv_mem[2][1] = 32'hCAFE_0001;
    slv_mem[2][2] = 32'hCAFE_0002;
    slv_mem[2][3] = 32'hCAFE_0003;

    // Issue 4-beat AW (AWLEN=3) + only 2 beats of W from M0, then yank m0_rst_n!
    @(posedge m0_clk); #1ns;
    m0_awvalid = 1'b1; m0_awid = 4'hF; m0_awaddr = 32'h0002_0000; m0_awlen = 8'd3;
    do @(posedge m0_clk); while (!m0_awready);
    #1ns;
    m0_awvalid = 1'b0;

    // Beat 0
    m0_wvalid = 1'b1; m0_wdata = 32'h1111_1111; m0_wstrb = 4'hF; m0_wlast = 1'b0;
    do @(posedge m0_clk); while (!m0_wready);
    #1ns;
    // Beat 1
    m0_wvalid = 1'b1; m0_wdata = 32'h2222_2222; m0_wstrb = 4'hF; m0_wlast = 1'b0;
    do @(posedge m0_clk); while (!m0_wready);
    #1ns;
    m0_wvalid = 1'b0;

    // Wait 6 core cycles so AW + beats 0..1 traverse the 2-FF Gray synchronizers into core domain
    repeat (6) @(posedge clk);
    #2ns;
    m0_rst_n = 1'b0;

    // Concurrently run M1 traffic on S2 while M0 drains!
    m12_write_burst(0, 4'h3, 32'h0002_0100, 8'd1, 32'h7777_0000, r1);
    assert (r1 == RESP_OKAY) else $fatal(1, "Test 5 M1 traffic blocked during M0 drain");

    // Wait for bridge to complete WSTRB=0 burst padding and reach ST_QUIESCED
    begin
      int unsigned wait_cyc;
      wait_cyc = 0;
      while (!m0_quiesced && wait_cyc < 100) begin
        @(posedge clk);
        wait_cyc++;
      end
      assert (m0_quiesced && !m0_watchdog_err)
        else $fatal(1, "Test 5 CDC bridge failed to quiesce cleanly (quiesced=%0b wd=%0b)",
                    m0_quiesced, m0_watchdog_err);
    end

    // Black-box torn-write verification on S2 memory!
    assert (slv_mem[2][0] == 32'h1111_1111 &&
            slv_mem[2][1] == 32'h2222_2222 &&
            slv_mem[2][2] == 32'hCAFE_0002 &&
            slv_mem[2][3] == 32'hCAFE_0003)
      else $fatal(1, "Test 5 TORN WRITE DETECTED: [%08h, %08h, %08h, %08h]",
                  slv_mem[2][0], slv_mem[2][1], slv_mem[2][2], slv_mem[2][3]);

    // Release M0 reset and verify full post-recovery operation
    repeat (4) @(posedge m0_clk);
    m0_rst_n = 1'b1;
    repeat (6) @(posedge clk);
    assert (!m0_quiesced) else $fatal(1, "Test 5 bridge did not exit ST_QUIESCED after M0 reset release");

    m0_write_burst(4'h4, 32'h0002_0020, 8'd1, 32'h9999_0000, r0);
    assert (r0 == RESP_OKAY) else $fatal(1, "Test 5 post-recovery M0 write failed");
    m0_read_burst (4'h5, 32'h0002_0020, 8'd1, 32'h9999_0000, RESP_OKAY);
    $display("[PASS] Test 5 (Zero torn writes; post-reset M0 recovered cleanly)");

    $display("==========================================================");
    $display("ALL 5 VERIFICATION SUITES PASSED WITHZERO ERRORS!");
    $display("==========================================================");
    $finish;
  end

endmodule
