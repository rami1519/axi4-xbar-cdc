module axi4_xbar_cdc_top
  import axi4_xbar_pkg::*;
#(
  parameter int unsigned NO_RULES          = 3,
  parameter int unsigned ADDR_W            = 32,
  parameter int unsigned DATA_W            = 32,
  parameter int unsigned SLV_ID_W          = 4,
  parameter int unsigned CDC_FIFO_DEPTH    = 4,
  parameter int unsigned SETTLE_CYCLES     = 4,
  parameter int unsigned WATCHDOG_CYCLES   = 256,
  parameter slice_mode_e M_AW_SLICE        = SLICE_FWD,
  parameter slice_mode_e M_W_SLICE         = SLICE_NONE,
  parameter slice_mode_e M_B_SLICE         = SLICE_NONE,
  parameter slice_mode_e M_AR_SLICE        = SLICE_FWD,
  parameter slice_mode_e M_R_SLICE         = SLICE_NONE,
  parameter slice_mode_e S_AW_SLICE        = SLICE_NONE,
  parameter slice_mode_e S_W_SLICE         = SLICE_NONE,
  parameter slice_mode_e S_B_SLICE         = SLICE_NONE,
  parameter slice_mode_e S_AR_SLICE        = SLICE_NONE,
  parameter slice_mode_e S_R_SLICE         = SLICE_NONE,

  localparam int unsigned NO_MASTERS       = 3,
  localparam int unsigned NO_SLAVES        = 3,
  localparam int unsigned STRB_W           = DATA_W / 8,
  localparam int unsigned MST_ID_W         = SLV_ID_W + 2
) (
  // Asynchronous Master 0 Clock & Reset
  input  logic                               m0_clk_i,
  input  logic                               m0_rst_ni,

  // Core Crossbar Clock, Reset, Address Map & CDC Control
  input  logic                               clk_i,
  input  logic                               rst_ni,
  input  addr_rule_t [NO_RULES-1:0]          addr_map_i,
  input  logic                               m0_quiesce_req_i,
  output logic                               m0_quiesced_o,
  output logic                               m0_watchdog_err_o,

  // Master 0 AXI4 Port (m0_clk_i domain)
  input  logic                               m0_axi_awvalid_i,
  output logic                               m0_axi_awready_o,
  input  logic [SLV_ID_W-1:0]                m0_axi_awid_i,
  input  logic [ADDR_W-1:0]                  m0_axi_awaddr_i,
  input  logic [7:0]                         m0_axi_awlen_i,
  input  logic [2:0]                         m0_axi_awsize_i,
  input  logic [1:0]                         m0_axi_awburst_i,

  input  logic                               m0_axi_wvalid_i,
  output logic                               m0_axi_wready_o,
  input  logic [DATA_W-1:0]                  m0_axi_wdata_i,
  input  logic [STRB_W-1:0]                  m0_axi_wstrb_i,
  input  logic                               m0_axi_wlast_i,

  output logic                               m0_axi_bvalid_o,
  input  logic                               m0_axi_bready_i,
  output logic [SLV_ID_W-1:0]                m0_axi_bid_o,
  output logic [1:0]                         m0_axi_bresp_o,

  input  logic                               m0_axi_arvalid_i,
  output logic                               m0_axi_arready_o,
  input  logic [SLV_ID_W-1:0]                m0_axi_arid_i,
  input  logic [ADDR_W-1:0]                  m0_axi_araddr_i,
  input  logic [7:0]                         m0_axi_arlen_i,
  input  logic [2:0]                         m0_axi_arsize_i,
  input  logic [1:0]                         m0_axi_arburst_i,

  output logic                               m0_axi_rvalid_o,
  input  logic                               m0_axi_rready_i,
  output logic [SLV_ID_W-1:0]                m0_axi_rid_o,
  output logic [DATA_W-1:0]                  m0_axi_rdata_o,
  output logic [1:0]                         m0_axi_rresp_o,
  output logic                               m0_axi_rlast_o,

  // Masters 1 & 2 AXI4 Ports (clk_i domain, indices 0->M1, 1->M2)
  input  logic [1:0]                         m12_axi_awvalid_i,
  output logic [1:0]                         m12_axi_awready_o,
  input  logic [1:0][SLV_ID_W-1:0]           m12_axi_awid_i,
  input  logic [1:0][ADDR_W-1:0]             m12_axi_awaddr_i,
  input  logic [1:0][7:0]                    m12_axi_awlen_i,
  input  logic [1:0][2:0]                    m12_axi_awsize_i,
  input  logic [1:0][1:0]                    m12_axi_awburst_i,

  input  logic [1:0]                         m12_axi_wvalid_i,
  output logic [1:0]                         m12_axi_wready_o,
  input  logic [1:0][DATA_W-1:0]             m12_axi_wdata_i,
  input  logic [1:0][STRB_W-1:0]             m12_axi_wstrb_i,
  input  logic [1:0]                         m12_axi_wlast_i,

  output logic [1:0]                         m12_axi_bvalid_o,
  input  logic [1:0]                         m12_axi_bready_i,
  output logic [1:0][SLV_ID_W-1:0]           m12_axi_bid_o,
  output logic [1:0][1:0]                    m12_axi_bresp_o,

  input  logic [1:0]                         m12_axi_arvalid_i,
  output logic [1:0]                         m12_axi_arready_o,
  input  logic [1:0][SLV_ID_W-1:0]           m12_axi_arid_i,
  input  logic [1:0][ADDR_W-1:0]             m12_axi_araddr_i,
  input  logic [1:0][7:0]                    m12_axi_arlen_i,
  input  logic [1:0][2:0]                    m12_axi_arsize_i,
  input  logic [1:0][1:0]                    m12_axi_arburst_i,

  output logic [1:0]                         m12_axi_rvalid_o,
  input  logic [1:0]                         m12_axi_rready_i,
  output logic [1:0][SLV_ID_W-1:0]           m12_axi_rid_o,
  output logic [1:0][DATA_W-1:0]             m12_axi_rdata_o,
  output logic [1:0][1:0]                    m12_axi_rresp_o,
  output logic [1:0]                         m12_axi_rlast_o,

  // Downstream Slaves 0, 1, 2 AXI4 Ports (clk_i domain)
  output logic [NO_SLAVES-1:0]               s_axi_awvalid_o,
  input  logic [NO_SLAVES-1:0]               s_axi_awready_i,
  output logic [NO_SLAVES-1:0][MST_ID_W-1:0] s_axi_awid_o,
  output logic [NO_SLAVES-1:0][ADDR_W-1:0]   s_axi_awaddr_o,
  output logic [NO_SLAVES-1:0][7:0]          s_axi_awlen_o,
  output logic [NO_SLAVES-1:0][2:0]          s_axi_awsize_o,
  output logic [NO_SLAVES-1:0][1:0]          s_axi_awburst_o,

  output logic [NO_SLAVES-1:0]               s_axi_wvalid_o,
  input  logic [NO_SLAVES-1:0]               s_axi_wready_i,
  output logic [NO_SLAVES-1:0][DATA_W-1:0]   s_axi_wdata_o,
  output logic [NO_SLAVES-1:0][STRB_W-1:0]   s_axi_wstrb_o,
  output logic [NO_SLAVES-1:0]               s_axi_wlast_o,

  input  logic [NO_SLAVES-1:0]               s_axi_bvalid_i,
  output logic [NO_SLAVES-1:0]               s_axi_bready_o,
  input  logic [NO_SLAVES-1:0][MST_ID_W-1:0] s_axi_bid_i,
  input  logic [NO_SLAVES-1:0][1:0]          s_axi_bresp_i,

  output logic [NO_SLAVES-1:0]               s_axi_arvalid_o,
  input  logic [NO_SLAVES-1:0]               s_axi_arready_i,
  output logic [NO_SLAVES-1:0][MST_ID_W-1:0] s_axi_arid_o,
  output logic [NO_SLAVES-1:0][ADDR_W-1:0]   s_axi_araddr_o,
  output logic [NO_SLAVES-1:0][7:0]          s_axi_arlen_o,
  output logic [NO_SLAVES-1:0][2:0]          s_axi_arsize_o,
  output logic [NO_SLAVES-1:0][1:0]          s_axi_arburst_o,

  input  logic [NO_SLAVES-1:0]               s_axi_rvalid_i,
  output logic [NO_SLAVES-1:0]               s_axi_rready_o,
  input  logic [NO_SLAVES-1:0][MST_ID_W-1:0] s_axi_rid_i,
  input  logic [NO_SLAVES-1:0][DATA_W-1:0]   s_axi_rdata_i,
  input  logic [NO_SLAVES-1:0][1:0]          s_axi_rresp_i,
  input  logic [NO_SLAVES-1:0]               s_axi_rlast_i
);

  // Bridged Master 0 signals in clk_i domain
  logic                m0_br_awvalid, m0_br_awready;
  logic [SLV_ID_W-1:0] m0_br_awid;
  logic [ADDR_W-1:0]   m0_br_awaddr;
  logic [7:0]          m0_br_awlen;
  logic [2:0]          m0_br_awsize;
  logic [1:0]          m0_br_awburst;

  logic                m0_br_wvalid, m0_br_wready;
  logic [DATA_W-1:0]   m0_br_wdata;
  logic [STRB_W-1:0]   m0_br_wstrb;
  logic                m0_br_wlast;

  logic                m0_br_bvalid, m0_br_bready;
  logic [SLV_ID_W-1:0] m0_br_bid;
  logic [1:0]          m0_br_bresp;

  logic                m0_br_arvalid, m0_br_arready;
  logic [SLV_ID_W-1:0] m0_br_arid;
  logic [ADDR_W-1:0]   m0_br_araddr;
  logic [7:0]          m0_br_arlen;
  logic [2:0]          m0_br_arsize;
  logic [1:0]          m0_br_arburst;

  logic                m0_br_rvalid, m0_br_rready;
  logic [SLV_ID_W-1:0] m0_br_rid;
  logic [DATA_W-1:0]   m0_br_rdata;
  logic [1:0]          m0_br_rresp;
  logic                m0_br_rlast;

  axi4_cdc_bridge #(
    .ID_W            (SLV_ID_W),
    .ADDR_W          (ADDR_W),
    .DATA_W          (DATA_W),
    .FIFO_DEPTH      (CDC_FIFO_DEPTH),
    .MAX_OUTSTANDING (8),
    .SETTLE_CYCLES   (SETTLE_CYCLES),
    .WATCHDOG_CYCLES (WATCHDOG_CYCLES)
  ) u_m0_cdc_bridge (
    .src_clk_i       (m0_clk_i),
    .src_rst_ni      (m0_rst_ni),
    .s_axi_awvalid_i (m0_axi_awvalid_i),
    .s_axi_awready_o (m0_axi_awready_o),
    .s_axi_awid_i    (m0_axi_awid_i),
    .s_axi_awaddr_i  (m0_axi_awaddr_i),
    .s_axi_awlen_i   (m0_axi_awlen_i),
    .s_axi_awsize_i  (m0_axi_awsize_i),
    .s_axi_awburst_i (m0_axi_awburst_i),
    .s_axi_wvalid_i  (m0_axi_wvalid_i),
    .s_axi_wready_o  (m0_axi_wready_o),
    .s_axi_wdata_i   (m0_axi_wdata_i),
    .s_axi_wstrb_i   (m0_axi_wstrb_i),
    .s_axi_wlast_i   (m0_axi_wlast_i),
    .s_axi_bvalid_o  (m0_axi_bvalid_o),
    .s_axi_bready_i  (m0_axi_bready_i),
    .s_axi_bid_o     (m0_axi_bid_o),
    .s_axi_bresp_o   (m0_axi_bresp_o),
    .s_axi_arvalid_i (m0_axi_arvalid_i),
    .s_axi_arready_o (m0_axi_arready_o),
    .s_axi_arid_i    (m0_axi_arid_i),
    .s_axi_araddr_i  (m0_axi_araddr_i),
    .s_axi_arlen_i   (m0_axi_arlen_i),
    .s_axi_arsize_i  (m0_axi_arsize_i),
    .s_axi_arburst_i (m0_axi_arburst_i),
    .s_axi_rvalid_o  (m0_axi_rvalid_o),
    .s_axi_rready_i  (m0_axi_rready_i),
    .s_axi_rid_o     (m0_axi_rid_o),
    .s_axi_rdata_o   (m0_axi_rdata_o),
    .s_axi_rresp_o   (m0_axi_rresp_o),
    .s_axi_rlast_o   (m0_axi_rlast_o),

    .dst_clk_i       (clk_i),
    .dst_rst_ni      (rst_ni),
    .quiesce_req_i   (m0_quiesce_req_i),
    .quiesced_o      (m0_quiesced_o),
    .watchdog_err_o  (m0_watchdog_err_o),
    .m_axi_awvalid_o (m0_br_awvalid),
    .m_axi_awready_i (m0_br_awready),
    .m_axi_awid_o    (m0_br_awid),
    .m_axi_awaddr_o  (m0_br_awaddr),
    .m_axi_awlen_o   (m0_br_awlen),
    .m_axi_awsize_o  (m0_br_awsize),
    .m_axi_awburst_o (m0_br_awburst),
    .m_axi_wvalid_o  (m0_br_wvalid),
    .m_axi_wready_i  (m0_br_wready),
    .m_axi_wdata_o   (m0_br_wdata),
    .m_axi_wstrb_o   (m0_br_wstrb),
    .m_axi_wlast_o   (m0_br_wlast),
    .m_axi_bvalid_i  (m0_br_bvalid),
    .m_axi_bready_o  (m0_br_bready),
    .m_axi_bid_i     (m0_br_bid),
    .m_axi_bresp_i   (m0_br_bresp),
    .m_axi_arvalid_o (m0_br_arvalid),
    .m_axi_arready_i (m0_br_arready),
    .m_axi_arid_o    (m0_br_arid),
    .m_axi_araddr_o  (m0_br_araddr),
    .m_axi_arlen_o   (m0_br_arlen),
    .m_axi_arsize_o  (m0_br_arsize),
    .m_axi_arburst_o (m0_br_arburst),
    .m_axi_rvalid_i  (m0_br_rvalid),
    .m_axi_rready_o  (m0_br_rready),
    .m_axi_rid_i     (m0_br_rid),
    .m_axi_rdata_i   (m0_br_rdata),
    .m_axi_rresp_i   (m0_br_rresp),
    .m_axi_rlast_i   (m0_br_rlast)
  );

  // Concatenate M0 (bridged) + M1 + M2 into 3-master crossbar arrays
  logic [NO_MASTERS-1:0]                xbar_m_awvalid, xbar_m_awready;
  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]  xbar_m_awid;
  logic [NO_MASTERS-1:0][ADDR_W-1:0]    xbar_m_awaddr;
  logic [NO_MASTERS-1:0][7:0]           xbar_m_awlen;
  logic [NO_MASTERS-1:0][2:0]           xbar_m_awsize;
  logic [NO_MASTERS-1:0][1:0]           xbar_m_awburst;

  logic [NO_MASTERS-1:0]                xbar_m_wvalid, xbar_m_wready;
  logic [NO_MASTERS-1:0][DATA_W-1:0]    xbar_m_wdata;
  logic [NO_MASTERS-1:0][STRB_W-1:0]    xbar_m_wstrb;
  logic [NO_MASTERS-1:0]                xbar_m_wlast;

  logic [NO_MASTERS-1:0]                xbar_m_bvalid, xbar_m_bready;
  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]  xbar_m_bid;
  logic [NO_MASTERS-1:0][1:0]           xbar_m_bresp;

  logic [NO_MASTERS-1:0]                xbar_m_arvalid, xbar_m_arready;
  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]  xbar_m_arid;
  logic [NO_MASTERS-1:0][ADDR_W-1:0]    xbar_m_araddr;
  logic [NO_MASTERS-1:0][7:0]           xbar_m_arlen;
  logic [NO_MASTERS-1:0][2:0]           xbar_m_arsize;
  logic [NO_MASTERS-1:0][1:0]           xbar_m_arburst;

  logic [NO_MASTERS-1:0]                xbar_m_rvalid, xbar_m_rready;
  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]  xbar_m_rid;
  logic [NO_MASTERS-1:0][DATA_W-1:0]    xbar_m_rdata;
  logic [NO_MASTERS-1:0][1:0]           xbar_m_rresp;
  logic [NO_MASTERS-1:0]                xbar_m_rlast;

  assign xbar_m_awvalid   = {m12_axi_awvalid_i, m0_br_awvalid};
  assign m12_axi_awready_o = xbar_m_awready[2:1];
  assign m0_br_awready    = xbar_m_awready[0];
  assign xbar_m_awid      = {m12_axi_awid_i,    m0_br_awid};
  assign xbar_m_awaddr    = {m12_axi_awaddr_i,  m0_br_awaddr};
  assign xbar_m_awlen     = {m12_axi_awlen_i,   m0_br_awlen};
  assign xbar_m_awsize    = {m12_axi_awsize_i,  m0_br_awsize};
  assign xbar_m_awburst   = {m12_axi_awburst_i, m0_br_awburst};

  assign xbar_m_wvalid    = {m12_axi_wvalid_i,  m0_br_wvalid};
  assign m12_axi_wready_o = xbar_m_wready[2:1];
  assign m0_br_wready     = xbar_m_wready[0];
  assign xbar_m_wdata     = {m12_axi_wdata_i,   m0_br_wdata};
  assign xbar_m_wstrb     = {m12_axi_wstrb_i,   m0_br_wstrb};
  assign xbar_m_wlast     = {m12_axi_wlast_i,   m0_br_wlast};

  assign m12_axi_bvalid_o = xbar_m_bvalid[2:1];
  assign m0_br_bvalid     = xbar_m_bvalid[0];
  assign xbar_m_bready    = {m12_axi_bready_i,  m0_br_bready};
  assign m12_axi_bid_o    = xbar_m_bid[2:1];
  assign m0_br_bid        = xbar_m_bid[0];
  assign m12_axi_bresp_o  = xbar_m_bresp[2:1];
  assign m0_br_bresp      = xbar_m_bresp[0];

  assign xbar_m_arvalid   = {m12_axi_arvalid_i, m0_br_arvalid};
  assign m12_axi_arready_o = xbar_m_arready[2:1];
  assign m0_br_arready    = xbar_m_arready[0];
  assign xbar_m_arid      = {m12_axi_arid_i,    m0_br_arid};
  assign xbar_m_araddr    = {m12_axi_araddr_i,  m0_br_araddr};
  assign xbar_m_arlen     = {m12_axi_arlen_i,   m0_br_arlen};
  assign xbar_m_arsize    = {m12_axi_arsize_i,  m0_br_arsize};
  assign xbar_m_arburst   = {m12_axi_arburst_i, m0_br_arburst};

  assign m12_axi_rvalid_o = xbar_m_rvalid[2:1];
  assign m0_br_rvalid     = xbar_m_rvalid[0];
  assign xbar_m_rready    = {m12_axi_rready_i,  m0_br_rready};
  assign m12_axi_rid_o    = xbar_m_rid[2:1];
  assign m0_br_rid        = xbar_m_rid[0];
  assign m12_axi_rdata_o  = xbar_m_rdata[2:1];
  assign m0_br_rdata      = xbar_m_rdata[0];
  assign m12_axi_rresp_o  = xbar_m_rresp[2:1];
  assign m0_br_rresp      = xbar_m_rresp[0];
  assign m12_axi_rlast_o  = xbar_m_rlast[2:1];
  assign m0_br_rlast      = xbar_m_rlast[0];

  axi4_xbar_top #(
    .NO_MASTERS (NO_MASTERS),
    .NO_SLAVES  (NO_SLAVES),
    .NO_RULES   (NO_RULES),
    .ADDR_W     (ADDR_W),
    .DATA_W     (DATA_W),
    .SLV_ID_W   (SLV_ID_W),
    .M_AW_SLICE (M_AW_SLICE),
    .M_W_SLICE  (M_W_SLICE),
    .M_B_SLICE  (M_B_SLICE),
    .M_AR_SLICE (M_AR_SLICE),
    .M_R_SLICE  (M_R_SLICE),
    .S_AW_SLICE (S_AW_SLICE),
    .S_W_SLICE  (S_W_SLICE),
    .S_B_SLICE  (S_B_SLICE),
    .S_AR_SLICE (S_AR_SLICE),
    .S_R_SLICE  (S_R_SLICE)
  ) u_xbar (
    .clk_i           (clk_i),
    .rst_ni          (rst_ni),
    .addr_map_i      (addr_map_i),
    .m_axi_awvalid_i (xbar_m_awvalid),
    .m_axi_awready_o (xbar_m_awready),
    .m_axi_awid_i    (xbar_m_awid),
    .m_axi_awaddr_i  (xbar_m_awaddr),
    .m_axi_awlen_i   (xbar_m_awlen),
    .m_axi_awsize_i  (xbar_m_awsize),
    .m_axi_awburst_i (xbar_m_awburst),
    .m_axi_wvalid_i  (xbar_m_wvalid),
    .m_axi_wready_o  (xbar_m_wready),
    .m_axi_wdata_i   (xbar_m_wdata),
    .m_axi_wstrb_i   (xbar_m_wstrb),
    .m_axi_wlast_i   (xbar_m_wlast),
    .m_axi_bvalid_o  (xbar_m_bvalid),
    .m_axi_bready_i  (xbar_m_bready),
    .m_axi_bid_o     (xbar_m_bid),
    .m_axi_bresp_o   (xbar_m_bresp),
    .m_axi_arvalid_i (xbar_m_arvalid),
    .m_axi_arready_o (xbar_m_arready),
    .m_axi_arid_i    (xbar_m_arid),
    .m_axi_araddr_i  (xbar_m_araddr),
    .m_axi_arlen_i   (xbar_m_arlen),
    .m_axi_arsize_i  (xbar_m_arsize),
    .m_axi_arburst_i (xbar_m_arburst),
    .m_axi_rvalid_o  (xbar_m_rvalid),
    .m_axi_rready_i  (xbar_m_rready),
    .m_axi_rid_o     (xbar_m_rid),
    .m_axi_rdata_o   (xbar_m_rdata),
    .m_axi_rresp_o   (xbar_m_rresp),
    .m_axi_rlast_o   (xbar_m_rlast),
    .s_axi_awvalid_o (s_axi_awvalid_o),
    .s_axi_awready_i (s_axi_awready_i),
    .s_axi_awid_o    (s_axi_awid_o),
    .s_axi_awaddr_o  (s_axi_awaddr_o),
    .s_axi_awlen_o   (s_axi_awlen_o),
    .s_axi_awsize_o  (s_axi_awsize_o),
    .s_axi_awburst_o (s_axi_awburst_o),
    .s_axi_wvalid_o  (s_axi_wvalid_o),
    .s_axi_wready_i  (s_axi_wready_i),
    .s_axi_wdata_o   (s_axi_wdata_o),
    .s_axi_wstrb_o   (s_axi_wstrb_o),
    .s_axi_wlast_o   (s_axi_wlast_o),
    .s_axi_bvalid_i  (s_axi_bvalid_i),
    .s_axi_bready_o  (s_axi_bready_o),
    .s_axi_bid_i     (s_axi_bid_i),
    .s_axi_bresp_i   (s_axi_bresp_i),
    .s_axi_arvalid_o (s_axi_arvalid_o),
    .s_axi_arready_i (s_axi_arready_i),
    .s_axi_arid_o    (s_axi_arid_o),
    .s_axi_araddr_o  (s_axi_araddr_o),
    .s_axi_arlen_o   (s_axi_arlen_o),
    .s_axi_arsize_o  (s_axi_arsize_o),
    .s_axi_arburst_o (s_axi_arburst_o),
    .s_axi_rvalid_i  (s_axi_rvalid_i),
    .s_axi_rready_o  (s_axi_rready_o),
    .s_axi_rid_i     (s_axi_rid_i),
    .s_axi_rdata_i   (s_axi_rdata_i),
    .s_axi_rresp_i   (s_axi_rresp_i),
    .s_axi_rlast_i   (s_axi_rlast_i)
  );

endmodule
