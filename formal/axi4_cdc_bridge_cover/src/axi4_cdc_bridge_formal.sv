module axi4_cdc_bridge_formal (
  input logic        src_clk_i,
  input logic        src_rst_ni,
  input logic        s_axi_awvalid_i,
  input logic [3:0]  s_axi_awid_i,
  input logic [31:0] s_axi_awaddr_i,
  input logic [1:0]  s_axi_awlen_i,
  input logic        s_axi_wvalid_i,
  input logic [31:0] s_axi_wdata_i,
  input logic [3:0]  s_axi_wstrb_i,
  input logic        s_axi_wlast_i,
  input logic        s_axi_bready_i,
  input logic        s_axi_arvalid_i,
  input logic [3:0]  s_axi_arid_i,
  input logic [31:0] s_axi_araddr_i,
  input logic [1:0]  s_axi_arlen_i,
  input logic        s_axi_rready_i,

  input logic        dst_clk_i,
  input logic        dst_rst_ni,
  input logic        quiesce_req_i,
  input logic        m_axi_awready_i,
  input logic        m_axi_wready_i,
  input logic        m_axi_bvalid_i,
  input logic [3:0]  m_axi_bid_i,
  input logic [1:0]  m_axi_bresp_i,
  input logic        m_axi_arready_i,
  input logic        m_axi_rvalid_i,
  input logic [3:0]  m_axi_rid_i,
  input logic [31:0] m_axi_rdata_i,
  input logic [1:0]  m_axi_rresp_i,
  input logic        m_axi_rlast_i
);

  (* gclk *) logic gclk;

  logic        s_axi_awready_o, s_axi_wready_o, s_axi_bvalid_o;
  logic [3:0]  s_axi_bid_o;
  logic [1:0]  s_axi_bresp_o;
  logic        s_axi_arready_o, s_axi_rvalid_o, s_axi_rlast_o;
  logic [3:0]  s_axi_rid_o;
  logic [31:0] s_axi_rdata_o;
  logic [1:0]  s_axi_rresp_o;

  logic        quiesced_o, watchdog_err_o;
  logic        m_axi_awvalid_o, m_axi_wvalid_o, m_axi_wlast_o, m_axi_bready_o;
  logic [3:0]  m_axi_awid_o, m_axi_wstrb_o;
  logic [31:0] m_axi_awaddr_o, m_axi_wdata_o;
  logic [7:0]  m_axi_awlen_o;
  logic [2:0]  m_axi_awsize_o;
  logic [1:0]  m_axi_awburst_o;

  logic        m_axi_arvalid_o, m_axi_rready_o;
  logic [3:0]  m_axi_arid_o;
  logic [31:0] m_axi_araddr_o;
  logic [7:0]  m_axi_arlen_o;
  logic [2:0]  m_axi_arsize_o;
  logic [1:0]  m_axi_arburst_o;

  axi4_cdc_bridge #(
    .ID_W            (4),
    .ADDR_W          (32),
    .DATA_W          (32),
    .FIFO_DEPTH      (2),
    .MAX_OUTSTANDING (4),
    .SETTLE_CYCLES   (2),
    .WATCHDOG_CYCLES (24)
  ) dut (
    .src_clk_i       (src_clk_i),
    .src_rst_ni      (src_rst_ni),
    .s_axi_awvalid_i (s_axi_awvalid_i),
    .s_axi_awready_o (s_axi_awready_o),
    .s_axi_awid_i    (s_axi_awid_i),
    .s_axi_awaddr_i  (s_axi_awaddr_i),
    .s_axi_awlen_i   ({6'd0, s_axi_awlen_i}),
    .s_axi_awsize_i  (3'b010),
    .s_axi_awburst_i (2'b01),
    .s_axi_wvalid_i  (s_axi_wvalid_i),
    .s_axi_wready_o  (s_axi_wready_o),
    .s_axi_wdata_i   (s_axi_wdata_i),
    .s_axi_wstrb_i   (s_axi_wstrb_i),
    .s_axi_wlast_i   (s_axi_wlast_i),
    .s_axi_bvalid_o  (s_axi_bvalid_o),
    .s_axi_bready_i  (s_axi_bready_i),
    .s_axi_bid_o     (s_axi_bid_o),
    .s_axi_bresp_o   (s_axi_bresp_o),
    .s_axi_arvalid_i (s_axi_arvalid_i),
    .s_axi_arready_o (s_axi_arready_o),
    .s_axi_arid_i    (s_axi_arid_i),
    .s_axi_araddr_i  (s_axi_araddr_i),
    .s_axi_arlen_i   ({6'd0, s_axi_arlen_i}),
    .s_axi_arsize_i  (3'b010),
    .s_axi_arburst_i (2'b01),
    .s_axi_rvalid_o  (s_axi_rvalid_o),
    .s_axi_rready_i  (s_axi_rready_i),
    .s_axi_rid_o     (s_axi_rid_o),
    .s_axi_rdata_o   (s_axi_rdata_o),
    .s_axi_rresp_o   (s_axi_rresp_o),
    .s_axi_rlast_o   (s_axi_rlast_o),

    .dst_clk_i       (dst_clk_i),
    .dst_rst_ni      (dst_rst_ni),
    .quiesce_req_i   (quiesce_req_i),
    .quiesced_o      (quiesced_o),
    .watchdog_err_o  (watchdog_err_o),
    .m_axi_awvalid_o (m_axi_awvalid_o),
    .m_axi_awready_i (m_axi_awready_i),
    .m_axi_awid_o    (m_axi_awid_o),
    .m_axi_awaddr_o  (m_axi_awaddr_o),
    .m_axi_awlen_o   (m_axi_awlen_o),
    .m_axi_awsize_o  (m_axi_awsize_o),
    .m_axi_awburst_o (m_axi_awburst_o),
    .m_axi_wvalid_o  (m_axi_wvalid_o),
    .m_axi_wready_i  (m_axi_wready_i),
    .m_axi_wdata_o   (m_axi_wdata_o),
    .m_axi_wstrb_o   (m_axi_wstrb_o),
    .m_axi_wlast_o   (m_axi_wlast_o),
    .m_axi_bvalid_i  (m_axi_bvalid_i),
    .m_axi_bready_o  (m_axi_bready_o),
    .m_axi_bid_i     (m_axi_bid_i),
    .m_axi_bresp_i   (m_axi_bresp_i),
    .m_axi_arvalid_o (m_axi_arvalid_o),
    .m_axi_arready_i (m_axi_arready_i),
    .m_axi_arid_o    (m_axi_arid_o),
    .m_axi_araddr_o  (m_axi_araddr_o),
    .m_axi_arlen_o   (m_axi_arlen_o),
    .m_axi_arsize_o  (m_axi_arsize_o),
    .m_axi_arburst_o (m_axi_arburst_o),
    .m_axi_rvalid_i  (m_axi_rvalid_i),
    .m_axi_rready_o  (m_axi_rready_o),
    .m_axi_rid_i     (m_axi_rid_i),
    .m_axi_rdata_i   (m_axi_rdata_i),
    .m_axi_rresp_i   (m_axi_rresp_i),
    .m_axi_rlast_i   (m_axi_rlast_i)
  );

  logic       f_past_valid = 1'b0;
  logic [2:0] init_cnt     = 3'd0;

  always_ff @(posedge gclk) begin
    f_past_valid <= 1'b1;
    if (init_cnt != 3'd7) init_cnt <= init_cnt + 3'd1;
  end

  // Initial coupled reset, then allow arbitrary mid-operation src_rst_ni assertion
  always_comb begin
    if (!f_past_valid) begin
      assume (!src_clk_i && !dst_clk_i);
      assume (!src_rst_ni && !dst_rst_ni);
    end else if (init_cnt < 3'd2) begin
      assume (!src_rst_ni && !dst_rst_ni);
    end else if (init_cnt < 3'd5) begin
      assume (src_rst_ni && dst_rst_ni);
    end else begin
      assume (dst_rst_ni);
    end
    assume (!quiesce_req_i);
  end

  // Keep source-domain inputs stable between src_clk_i rising edges & honor AXI VALID persistence
  logic        src_aw_stall_q, src_w_stall_q, src_ar_stall_q;
  logic [43:0] src_aw_hold_q, src_ar_hold_q;
  logic [36:0] src_w_hold_q;

  always_ff @(posedge gclk) begin
    if (f_past_valid && src_rst_ni && !$rose(src_clk_i)) begin
      assume ($stable({s_axi_awvalid_i, s_axi_awid_i, s_axi_awaddr_i, s_axi_awlen_i}));
      assume ($stable({s_axi_wvalid_i, s_axi_wdata_i, s_axi_wstrb_i, s_axi_wlast_i}));
      assume ($stable({s_axi_arvalid_i, s_axi_arid_i, s_axi_araddr_i, s_axi_arlen_i}));
    end
  end

  always_ff @(posedge src_clk_i or negedge src_rst_ni) begin
    if (!src_rst_ni) begin
      src_aw_stall_q <= 1'b0;
      src_w_stall_q  <= 1'b0;
      src_ar_stall_q <= 1'b0;
      src_aw_hold_q  <= '0;
      src_w_hold_q   <= '0;
      src_ar_hold_q  <= '0;
    end else begin
      if (src_aw_stall_q) begin
        assume (s_axi_awvalid_i);
        assume ({s_axi_awid_i, s_axi_awaddr_i, s_axi_awlen_i} == src_aw_hold_q[37:0]);
      end
      if (src_w_stall_q) begin
        assume (s_axi_wvalid_i);
        assume ({s_axi_wdata_i, s_axi_wstrb_i, s_axi_wlast_i} == src_w_hold_q);
      end
      if (src_ar_stall_q) begin
        assume (s_axi_arvalid_i);
        assume ({s_axi_arid_i, s_axi_araddr_i, s_axi_arlen_i} == src_ar_hold_q[37:0]);
      end
      src_aw_stall_q <= s_axi_awvalid_i && !s_axi_awready_o;
      src_aw_hold_q  <= {6'd0, s_axi_awid_i, s_axi_awaddr_i, s_axi_awlen_i};
      src_w_stall_q  <= s_axi_wvalid_i && !s_axi_wready_o;
      src_w_hold_q   <= {s_axi_wdata_i, s_axi_wstrb_i, s_axi_wlast_i};
      src_ar_stall_q <= s_axi_arvalid_i && !s_axi_arready_o;
      src_ar_hold_q  <= {6'd0, s_axi_arid_i, s_axi_araddr_i, s_axi_arlen_i};
    end
  end

  // AXI-compliant responsive crossbar slaves on dst_clk_i (no unsolicited BVALID/RVALID)
  always_comb begin
    assume (m_axi_awready_i);
    assume (m_axi_wready_i);
    assume (m_axi_arready_i);
    if (dut.dst_out_b_q == '0) assume (!m_axi_bvalid_i);
    else                       assume (m_axi_bvalid_i);
    if (dut.dst_out_r_q == '0) assume (!m_axi_rvalid_i);
    else                       assume (m_axi_rvalid_i && m_axi_rlast_i);
  end

  // Safety & Drain Invariants on Core Domain (explicit dst_clk_i state tracking)
  logic        dst_aw_stall_q, dst_w_stall_q, dst_ar_stall_q;
  logic [43:0] dst_aw_hold_q, dst_ar_hold_q;
  logic [36:0] dst_w_hold_q;

  always_ff @(posedge dst_clk_i or negedge dst_rst_ni) begin
    if (!dst_rst_ni) begin
      dst_aw_stall_q <= 1'b0;
      dst_w_stall_q  <= 1'b0;
      dst_ar_stall_q <= 1'b0;
      dst_aw_hold_q  <= '0;
      dst_w_hold_q   <= '0;
      dst_ar_hold_q  <= '0;
    end else begin
      // 1. AXI4 VALID persistence on crossbar side even when src_rst_ni drops asynchronously
      if (dst_aw_stall_q) begin
        assert (m_axi_awvalid_o);
        assert ({m_axi_awid_o, m_axi_awaddr_o, m_axi_awlen_o} == dst_aw_hold_q);
      end
      if (dst_w_stall_q) begin
        assert (m_axi_wvalid_o);
        assert ({m_axi_wdata_o, m_axi_wstrb_o, m_axi_wlast_o} == dst_w_hold_q);
      end
      if (dst_ar_stall_q) begin
        assert (m_axi_arvalid_o);
        assert ({m_axi_arid_o, m_axi_araddr_o, m_axi_arlen_o} == dst_ar_hold_q);
      end

      dst_aw_stall_q <= m_axi_awvalid_o && !m_axi_awready_i;
      dst_aw_hold_q  <= {m_axi_awid_o, m_axi_awaddr_o, m_axi_awlen_o};
      dst_w_stall_q  <= m_axi_wvalid_o && !m_axi_wready_i;
      dst_w_hold_q   <= {m_axi_wdata_o, m_axi_wstrb_o, m_axi_wlast_o};
      dst_ar_stall_q <= m_axi_arvalid_o && !m_axi_arready_i;
      dst_ar_hold_q  <= {m_axi_arid_o, m_axi_araddr_o, m_axi_arlen_o};

      // 2. Dummy padding beats in ST_DRAIN strictly enforce WSTRB == 0 and WDATA == 0
      if (dut.dummy_w_active) begin
        assert (dut.state_q == 2'd2); // ST_DRAIN
        assert (m_axi_wvalid_o);
        assert (m_axi_wstrb_o == 4'h0);
        assert (m_axi_wdata_o == 32'h0);
      end

      // 3. Watchdog never fires under responsive slaves
      assert (!watchdog_err_o);

      // 4. Once quiesced, all crossbar outputs remain idle and counters are zero
      if (quiesced_o) begin
        assert (!m_axi_awvalid_o && !m_axi_wvalid_o && !m_axi_arvalid_o);
        assert (dut.dst_aw_pend_q == '0);
        assert (dut.dst_out_b_q   == '0);
        assert (dut.dst_out_r_q   == '0);
      end

      // Reachability covers: dummy WSTRB=0 beat injection + clean post-reset quiesce
      cover (dut.dummy_w_active && m_axi_wlast_o);
      cover (quiesced_o && !src_rst_ni);
    end
  end

endmodule
