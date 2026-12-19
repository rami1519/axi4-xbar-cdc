module axi4_xbar_top
  import axi4_xbar_pkg::*;
#(
  parameter int unsigned NO_MASTERS       = 3,
  parameter int unsigned NO_SLAVES        = 3,
  parameter int unsigned NO_RULES         = 3,
  parameter int unsigned ADDR_W           = 32,
  parameter int unsigned DATA_W           = 32,
  parameter int unsigned SLV_ID_W         = 4,
  parameter int unsigned MAX_TRANS_PER_ID = 4,
  parameter int unsigned MAX_TOTAL_TRANS  = 8,
  parameter int unsigned W_FIFO_DEPTH     = 8,

  // Per-channel register slice configuration (NONE, FWD, FULL)
  parameter slice_mode_e M_AW_SLICE       = SLICE_FWD,
  parameter slice_mode_e M_W_SLICE        = SLICE_NONE,
  parameter slice_mode_e M_B_SLICE        = SLICE_NONE,
  parameter slice_mode_e M_AR_SLICE       = SLICE_FWD,
  parameter slice_mode_e M_R_SLICE        = SLICE_NONE,
  parameter slice_mode_e S_AW_SLICE       = SLICE_NONE,
  parameter slice_mode_e S_W_SLICE        = SLICE_NONE,
  parameter slice_mode_e S_B_SLICE        = SLICE_NONE,
  parameter slice_mode_e S_AR_SLICE       = SLICE_NONE,
  parameter slice_mode_e S_R_SLICE        = SLICE_NONE,

  localparam int unsigned STRB_W          = DATA_W / 8,
  localparam int unsigned M_IDX_W         = (NO_MASTERS > 1) ? $clog2(NO_MASTERS) : 1,
  localparam int unsigned S_IDX_W         = $clog2(NO_SLAVES + 1),
  localparam int unsigned MST_ID_W        = SLV_ID_W + M_IDX_W
) (
  input  logic                                   clk_i,
  input  logic                                   rst_ni,
  input  addr_rule_t [NO_RULES-1:0]              addr_map_i,

  // ---------------------------------------------------------------------------
  // Upstream Master Ports (M0 .. M[NO_MASTERS-1])
  // ---------------------------------------------------------------------------
  input  logic [NO_MASTERS-1:0]                  m_axi_awvalid_i,
  output logic [NO_MASTERS-1:0]                  m_axi_awready_o,
  input  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]    m_axi_awid_i,
  input  logic [NO_MASTERS-1:0][ADDR_W-1:0]      m_axi_awaddr_i,
  input  logic [NO_MASTERS-1:0][7:0]             m_axi_awlen_i,
  input  logic [NO_MASTERS-1:0][2:0]             m_axi_awsize_i,
  input  logic [NO_MASTERS-1:0][1:0]             m_axi_awburst_i,

  input  logic [NO_MASTERS-1:0]                  m_axi_wvalid_i,
  output logic [NO_MASTERS-1:0]                  m_axi_wready_o,
  input  logic [NO_MASTERS-1:0][DATA_W-1:0]      m_axi_wdata_i,
  input  logic [NO_MASTERS-1:0][STRB_W-1:0]      m_axi_wstrb_i,
  input  logic [NO_MASTERS-1:0]                  m_axi_wlast_i,

  output logic [NO_MASTERS-1:0]                  m_axi_bvalid_o,
  input  logic [NO_MASTERS-1:0]                  m_axi_bready_i,
  output logic [NO_MASTERS-1:0][SLV_ID_W-1:0]    m_axi_bid_o,
  output logic [NO_MASTERS-1:0][1:0]             m_axi_bresp_o,

  input  logic [NO_MASTERS-1:0]                  m_axi_arvalid_i,
  output logic [NO_MASTERS-1:0]                  m_axi_arready_o,
  input  logic [NO_MASTERS-1:0][SLV_ID_W-1:0]    m_axi_arid_i,
  input  logic [NO_MASTERS-1:0][ADDR_W-1:0]      m_axi_araddr_i,
  input  logic [NO_MASTERS-1:0][7:0]             m_axi_arlen_i,
  input  logic [NO_MASTERS-1:0][2:0]             m_axi_arsize_i,
  input  logic [NO_MASTERS-1:0][1:0]             m_axi_arburst_i,

  output logic [NO_MASTERS-1:0]                  m_axi_rvalid_o,
  input  logic [NO_MASTERS-1:0]                  m_axi_rready_i,
  output logic [NO_MASTERS-1:0][SLV_ID_W-1:0]    m_axi_rid_o,
  output logic [NO_MASTERS-1:0][DATA_W-1:0]      m_axi_rdata_o,
  output logic [NO_MASTERS-1:0][1:0]             m_axi_rresp_o,
  output logic [NO_MASTERS-1:0]                  m_axi_rlast_o,

  // ---------------------------------------------------------------------------
  // Downstream Slave Ports (S0 .. S[NO_SLAVES-1])
  // ---------------------------------------------------------------------------
  output logic [NO_SLAVES-1:0]                   s_axi_awvalid_o,
  input  logic [NO_SLAVES-1:0]                   s_axi_awready_i,
  output logic [NO_SLAVES-1:0][MST_ID_W-1:0]     s_axi_awid_o,
  output logic [NO_SLAVES-1:0][ADDR_W-1:0]       s_axi_awaddr_o,
  output logic [NO_SLAVES-1:0][7:0]              s_axi_awlen_o,
  output logic [NO_SLAVES-1:0][2:0]              s_axi_awsize_o,
  output logic [NO_SLAVES-1:0][1:0]              s_axi_awburst_o,

  output logic [NO_SLAVES-1:0]                   s_axi_wvalid_o,
  input  logic [NO_SLAVES-1:0]                   s_axi_wready_i,
  output logic [NO_SLAVES-1:0][DATA_W-1:0]       s_axi_wdata_o,
  output logic [NO_SLAVES-1:0][STRB_W-1:0]       s_axi_wstrb_o,
  output logic [NO_SLAVES-1:0]                   s_axi_wlast_o,

  input  logic [NO_SLAVES-1:0]                   s_axi_bvalid_i,
  output logic [NO_SLAVES-1:0]                   s_axi_bready_o,
  input  logic [NO_SLAVES-1:0][MST_ID_W-1:0]     s_axi_bid_i,
  input  logic [NO_SLAVES-1:0][1:0]              s_axi_bresp_i,

  output logic [NO_SLAVES-1:0]                   s_axi_arvalid_o,
  input  logic [NO_SLAVES-1:0]                   s_axi_arready_i,
  output logic [NO_SLAVES-1:0][MST_ID_W-1:0]     s_axi_arid_o,
  output logic [NO_SLAVES-1:0][ADDR_W-1:0]       s_axi_araddr_o,
  output logic [NO_SLAVES-1:0][7:0]              s_axi_arlen_o,
  output logic [NO_SLAVES-1:0][2:0]              s_axi_arsize_o,
  output logic [NO_SLAVES-1:0][1:0]              s_axi_arburst_o,

  input  logic [NO_SLAVES-1:0]                   s_axi_rvalid_i,
  output logic [NO_SLAVES-1:0]                   s_axi_rready_o,
  input  logic [NO_SLAVES-1:0][MST_ID_W-1:0]     s_axi_rid_i,
  input  logic [NO_SLAVES-1:0][DATA_W-1:0]       s_axi_rdata_i,
  input  logic [NO_SLAVES-1:0][1:0]              s_axi_rresp_i,
  input  logic [NO_SLAVES-1:0]                   s_axi_rlast_i
);

  localparam int unsigned TOT_SLAVES = NO_SLAVES + 1; // Includes virtual S3 DECERR slave

  // Packed channel payload structs for register slicing
  typedef struct packed {
    logic [SLV_ID_W-1:0] id;
    logic [ADDR_W-1:0]   addr;
    logic [7:0]          len;
    logic [2:0]          size;
    logic [1:0]          burst;
  } m_ax_t;

  typedef struct packed {
    logic [MST_ID_W-1:0] id;
    logic [ADDR_W-1:0]   addr;
    logic [7:0]          len;
    logic [2:0]          size;
    logic [1:0]          burst;
  } s_ax_t;

  typedef struct packed {
    logic [DATA_W-1:0] data;
    logic [STRB_W-1:0] strb;
    logic              last;
  } w_pay_t;

  typedef struct packed {
    logic [SLV_ID_W-1:0] id;
    logic [1:0]          resp;
  } m_b_t;

  typedef struct packed {
    logic [MST_ID_W-1:0] id;
    logic [1:0]          resp;
  } s_b_t;

  typedef struct packed {
    logic [SLV_ID_W-1:0] id;
    logic [DATA_W-1:0]   data;
    logic [1:0]          resp;
    logic                last;
  } m_r_t;

  typedef struct packed {
    logic [MST_ID_W-1:0] id;
    logic [DATA_W-1:0]   data;
    logic [1:0]          resp;
    logic                last;
  } s_r_t;

  // Internal post-slice master signals
  logic   [NO_MASTERS-1:0] m_aw_valid, m_aw_ready;
  m_ax_t  [NO_MASTERS-1:0] m_aw_pay;
  logic   [NO_MASTERS-1:0] m_w_valid,  m_w_ready;
  w_pay_t [NO_MASTERS-1:0] m_w_pay;
  logic   [NO_MASTERS-1:0] m_b_valid,  m_b_ready;
  m_b_t   [NO_MASTERS-1:0] m_b_pay;
  logic   [NO_MASTERS-1:0] m_ar_valid, m_ar_ready;
  m_ax_t  [NO_MASTERS-1:0] m_ar_pay;
  logic   [NO_MASTERS-1:0] m_r_valid,  m_r_ready;
  m_r_t   [NO_MASTERS-1:0] m_r_pay;

  // Internal pre-slice slave signals (0..NO_SLAVES-1 external + NO_SLAVES virtual DECERR)
  logic   [TOT_SLAVES-1:0] s_aw_valid, s_aw_ready;
  s_ax_t  [TOT_SLAVES-1:0] s_aw_pay;
  logic   [TOT_SLAVES-1:0] s_w_valid,  s_w_ready;
  w_pay_t [TOT_SLAVES-1:0] s_w_pay;
  logic   [TOT_SLAVES-1:0] s_b_valid,  s_b_ready;
  s_b_t   [TOT_SLAVES-1:0] s_b_pay;
  logic   [TOT_SLAVES-1:0] s_ar_valid, s_ar_ready;
  s_ax_t  [TOT_SLAVES-1:0] s_ar_pay;
  logic   [TOT_SLAVES-1:0] s_r_valid,  s_r_ready;
  s_r_t   [TOT_SLAVES-1:0] s_r_pay;

  // ---------------------------------------------------------------------------
  // 1. Master-Side Register Slices
  // ---------------------------------------------------------------------------
  for (genvar m = 0; m < NO_MASTERS; m++) begin : gen_m_slices
    m_ax_t m_aw_in, m_ar_in;
    w_pay_t m_w_in;
    m_b_t m_b_out;
    m_r_t m_r_out;

    assign m_aw_in = '{id: m_axi_awid_i[m], addr: m_axi_awaddr_i[m], len: m_axi_awlen_i[m],
                       size: m_axi_awsize_i[m], burst: m_axi_awburst_i[m]};
    assign m_w_in  = '{data: m_axi_wdata_i[m], strb: m_axi_wstrb_i[m], last: m_axi_wlast_i[m]};
    assign m_ar_in = '{id: m_axi_arid_i[m], addr: m_axi_araddr_i[m], len: m_axi_arlen_i[m],
                       size: m_axi_arsize_i[m], burst: m_axi_arburst_i[m]};

    assign m_axi_bid_o[m]    = m_b_out.id;
    assign m_axi_bresp_o[m]  = m_b_out.resp;
    assign m_axi_rid_o[m]    = m_r_out.id;
    assign m_axi_rdata_o[m]  = m_r_out.data;
    assign m_axi_rresp_o[m]  = m_r_out.resp;
    assign m_axi_rlast_o[m]  = m_r_out.last;

    axi4_reg_slice #(.DATA_W($bits(m_ax_t)), .MODE(M_AW_SLICE)) u_m_aw_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(m_axi_awvalid_i[m]), .s_ready_o(m_axi_awready_o[m]), .s_data_i(m_aw_in),
      .m_valid_o(m_aw_valid[m]),      .m_ready_i(m_aw_ready[m]),      .m_data_o(m_aw_pay[m])
    );

    axi4_reg_slice #(.DATA_W($bits(w_pay_t)), .MODE(M_W_SLICE)) u_m_w_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(m_axi_wvalid_i[m]), .s_ready_o(m_axi_wready_o[m]), .s_data_i(m_w_in),
      .m_valid_o(m_w_valid[m]),      .m_ready_i(m_w_ready[m]),      .m_data_o(m_w_pay[m])
    );

    axi4_reg_slice #(.DATA_W($bits(m_b_t)), .MODE(M_B_SLICE)) u_m_b_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(m_b_valid[m]),      .s_ready_o(m_b_ready[m]),      .s_data_i(m_b_pay[m]),
      .m_valid_o(m_axi_bvalid_o[m]), .m_ready_i(m_axi_bready_i[m]), .m_data_o(m_b_out)
    );

    axi4_reg_slice #(.DATA_W($bits(m_ax_t)), .MODE(M_AR_SLICE)) u_m_ar_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(m_axi_arvalid_i[m]), .s_ready_o(m_axi_arready_o[m]), .s_data_i(m_ar_in),
      .m_valid_o(m_ar_valid[m]),      .m_ready_i(m_ar_ready[m]),      .m_data_o(m_ar_pay[m])
    );

    axi4_reg_slice #(.DATA_W($bits(m_r_t)), .MODE(M_R_SLICE)) u_m_r_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(m_r_valid[m]),      .s_ready_o(m_r_ready[m]),      .s_data_i(m_r_pay[m]),
      .m_valid_o(m_axi_rvalid_o[m]), .m_ready_i(m_axi_rready_i[m]), .m_data_o(m_r_out)
    );
  end

  // ---------------------------------------------------------------------------
  // 2. External Slave-Side Register Slices + Virtual S3 DECERR Subordinate
  // ---------------------------------------------------------------------------
  for (genvar s = 0; s < NO_SLAVES; s++) begin : gen_s_slices
    s_ax_t s_aw_out, s_ar_out;
    w_pay_t s_w_out;
    s_b_t s_b_in;
    s_r_t s_r_in;

    assign s_axi_awid_o[s]    = s_aw_out.id;
    assign s_axi_awaddr_o[s]  = s_aw_out.addr;
    assign s_axi_awlen_o[s]   = s_aw_out.len;
    assign s_axi_awsize_o[s]  = s_aw_out.size;
    assign s_axi_awburst_o[s] = s_aw_out.burst;

    assign s_axi_wdata_o[s]   = s_w_out.data;
    assign s_axi_wstrb_o[s]   = s_w_out.strb;
    assign s_axi_wlast_o[s]   = s_w_out.last;

    assign s_b_in = '{id: s_axi_bid_i[s], resp: s_axi_bresp_i[s]};

    assign s_axi_arid_o[s]    = s_ar_out.id;
    assign s_axi_araddr_o[s]  = s_ar_out.addr;
    assign s_axi_arlen_o[s]   = s_ar_out.len;
    assign s_axi_arsize_o[s]  = s_ar_out.size;
    assign s_axi_arburst_o[s] = s_ar_out.burst;

    assign s_r_in = '{id: s_axi_rid_i[s], data: s_axi_rdata_i[s],
                      resp: s_axi_rresp_i[s], last: s_axi_rlast_i[s]};

    axi4_reg_slice #(.DATA_W($bits(s_ax_t)), .MODE(S_AW_SLICE)) u_s_aw_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(s_aw_valid[s]),      .s_ready_o(s_aw_ready[s]),      .s_data_i(s_aw_pay[s]),
      .m_valid_o(s_axi_awvalid_o[s]), .m_ready_i(s_axi_awready_i[s]), .m_data_o(s_aw_out)
    );

    axi4_reg_slice #(.DATA_W($bits(w_pay_t)), .MODE(S_W_SLICE)) u_s_w_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(s_w_valid[s]),      .s_ready_o(s_w_ready[s]),      .s_data_i(s_w_pay[s]),
      .m_valid_o(s_axi_wvalid_o[s]), .m_ready_i(s_axi_wready_i[s]), .m_data_o(s_w_out)
    );

    axi4_reg_slice #(.DATA_W($bits(s_b_t)), .MODE(S_B_SLICE)) u_s_b_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(s_axi_bvalid_i[s]), .s_ready_o(s_axi_bready_o[s]), .s_data_i(s_b_in),
      .m_valid_o(s_b_valid[s]),      .m_ready_i(s_b_ready[s]),      .m_data_o(s_b_pay[s])
    );

    axi4_reg_slice #(.DATA_W($bits(s_ax_t)), .MODE(S_AR_SLICE)) u_s_ar_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(s_ar_valid[s]),      .s_ready_o(s_ar_ready[s]),      .s_data_i(s_ar_pay[s]),
      .m_valid_o(s_axi_arvalid_o[s]), .m_ready_i(s_axi_arready_i[s]), .m_data_o(s_ar_out)
    );

    axi4_reg_slice #(.DATA_W($bits(s_r_t)), .MODE(S_R_SLICE)) u_s_r_slice (
      .clk_i(clk_i), .rst_ni(rst_ni),
      .s_valid_i(s_axi_rvalid_i[s]), .s_ready_o(s_axi_rready_o[s]), .s_data_i(s_r_in),
      .m_valid_o(s_r_valid[s]),      .m_ready_i(s_r_ready[s]),      .m_data_o(s_r_pay[s])
    );
  end

  // Virtual S3 DECERR slave at index NO_SLAVES
  logic _unused_s3_aw, _unused_s3_w, _unused_s3_ar;
  assign _unused_s3_aw = &{1'b0, s_aw_pay[NO_SLAVES].addr, s_aw_pay[NO_SLAVES].len,
                           s_aw_pay[NO_SLAVES].size, s_aw_pay[NO_SLAVES].burst};
  assign _unused_s3_w  = &{1'b0, s_w_pay[NO_SLAVES].data, s_w_pay[NO_SLAVES].strb};
  assign _unused_s3_ar = &{1'b0, s_ar_pay[NO_SLAVES].addr, s_ar_pay[NO_SLAVES].size,
                           s_ar_pay[NO_SLAVES].burst};

  axi4_decerr_slv #(
    .ID_W      (MST_ID_W),
    .DATA_W    (DATA_W),
    .MAX_TRANS (MAX_TOTAL_TRANS)
  ) u_decerr_slv (
    .clk_i     (clk_i),
    .rst_ni    (rst_ni),
    .awvalid_i (s_aw_valid[NO_SLAVES]),
    .awready_o (s_aw_ready[NO_SLAVES]),
    .awid_i    (s_aw_pay[NO_SLAVES].id),
    .wvalid_i  (s_w_valid[NO_SLAVES]),
    .wready_o  (s_w_ready[NO_SLAVES]),
    .wlast_i   (s_w_pay[NO_SLAVES].last),
    .bvalid_o  (s_b_valid[NO_SLAVES]),
    .bready_i  (s_b_ready[NO_SLAVES]),
    .bid_o     (s_b_pay[NO_SLAVES].id),
    .bresp_o   (s_b_pay[NO_SLAVES].resp),
    .arvalid_i (s_ar_valid[NO_SLAVES]),
    .arready_o (s_ar_ready[NO_SLAVES]),
    .arid_i    (s_ar_pay[NO_SLAVES].id),
    .arlen_i   (s_ar_pay[NO_SLAVES].len),
    .rvalid_o  (s_r_valid[NO_SLAVES]),
    .rready_i  (s_r_ready[NO_SLAVES]),
    .rid_o     (s_r_pay[NO_SLAVES].id),
    .rdata_o   (s_r_pay[NO_SLAVES].data),
    .rresp_o   (s_r_pay[NO_SLAVES].resp),
    .rlast_o   (s_r_pay[NO_SLAVES].last)
  );

  // ---------------------------------------------------------------------------
  // 3. Per-Master Address Decoders, Direct-Indexed ID Tables & W-Target FIFOs
  // ---------------------------------------------------------------------------
  logic [NO_MASTERS-1:0][S_IDX_W-1:0] m_aw_dec_slv, m_ar_dec_slv;
  logic [NO_MASTERS-1:0]              m_aw_id_ok,   m_ar_id_ok;
  logic [NO_MASTERS-1:0]              m_aw_fire,    m_ar_fire;
  logic [NO_MASTERS-1:0]              m_b_fire,     m_r_last_fire;

  logic [NO_MASTERS-1:0]              m_w_tgt_full, m_w_tgt_valid;
  logic [NO_MASTERS-1:0][S_IDX_W-1:0] m_w_tgt_slv;
  logic [NO_MASTERS-1:0]              m_w_last_fire;

  for (genvar m = 0; m < NO_MASTERS; m++) begin : gen_m_ctrl
    logic _unused_aw_dec_v, _unused_ar_dec_v;

    assign m_aw_fire[m]     = m_aw_valid[m] && m_aw_ready[m];
    assign m_ar_fire[m]     = m_ar_valid[m] && m_ar_ready[m];
    assign m_b_fire[m]      = m_b_valid[m]  && m_b_ready[m];
    assign m_r_last_fire[m] = m_r_valid[m]  && m_r_ready[m] && m_r_pay[m].last;
    assign m_w_last_fire[m] = m_w_valid[m]  && m_w_ready[m] && m_w_pay[m].last;

    axi4_addr_dec #(
      .ADDR_W    (ADDR_W),
      .NO_SLAVES (NO_SLAVES),
      .NO_RULES  (NO_RULES)
    ) u_aw_dec (
      .addr_i      (m_aw_pay[m].addr),
      .addr_map_i  (addr_map_i),
      .slv_idx_o   (m_aw_dec_slv[m]),
      .dec_valid_o (_unused_aw_dec_v)
    );

    axi4_addr_dec #(
      .ADDR_W    (ADDR_W),
      .NO_SLAVES (NO_SLAVES),
      .NO_RULES  (NO_RULES)
    ) u_ar_dec (
      .addr_i      (m_ar_pay[m].addr),
      .addr_map_i  (addr_map_i),
      .slv_idx_o   (m_ar_dec_slv[m]),
      .dec_valid_o (_unused_ar_dec_v)
    );

    axi4_id_table #(
      .ID_W             (SLV_ID_W),
      .SLV_IDX_W        (S_IDX_W),
      .MAX_TRANS_PER_ID (MAX_TRANS_PER_ID),
      .MAX_TOTAL_TRANS  (MAX_TOTAL_TRANS)
    ) u_aw_id_tbl (
      .clk_i        (clk_i),
      .rst_ni       (rst_ni),
      .lookup_id_i  (m_aw_pay[m].id),
      .lookup_slv_i (m_aw_dec_slv[m]),
      .can_issue_o  (m_aw_id_ok[m]),
      .alloc_i      (m_aw_fire[m]),
      .alloc_id_i   (m_aw_pay[m].id),
      .alloc_slv_i  (m_aw_dec_slv[m]),
      .free_i       (m_b_fire[m]),
      .free_id_i    (m_b_pay[m].id)
    );

    axi4_id_table #(
      .ID_W             (SLV_ID_W),
      .SLV_IDX_W        (S_IDX_W),
      .MAX_TRANS_PER_ID (MAX_TRANS_PER_ID),
      .MAX_TOTAL_TRANS  (MAX_TOTAL_TRANS)
    ) u_ar_id_tbl (
      .clk_i        (clk_i),
      .rst_ni       (rst_ni),
      .lookup_id_i  (m_ar_pay[m].id),
      .lookup_slv_i (m_ar_dec_slv[m]),
      .can_issue_o  (m_ar_id_ok[m]),
      .alloc_i      (m_ar_fire[m]),
      .alloc_id_i   (m_ar_pay[m].id),
      .alloc_slv_i  (m_ar_dec_slv[m]),
      .free_i       (m_r_last_fire[m]),
      .free_id_i    (m_r_pay[m].id)
    );

    // Records target slave index for Master m's in-flight W bursts
    axi4_w_order_fifo #(
      .IDX_W (S_IDX_W),
      .DEPTH (W_FIFO_DEPTH)
    ) u_m_w_tgt_fifo (
      .clk_i      (clk_i),
      .rst_ni     (rst_ni),
      .push_i     (m_aw_fire[m]),
      .idx_i      (m_aw_dec_slv[m]),
      .full_o     (m_w_tgt_full[m]),
      .pop_i      (m_w_last_fire[m]),
      .head_idx_o (m_w_tgt_slv[m]),
      .valid_o    (m_w_tgt_valid[m])
    );
  end

  // ---------------------------------------------------------------------------
  // 4. AW & AR Crossbar Routing + Per-Slave Round-Robin Arbiters
  // ---------------------------------------------------------------------------
  logic [TOT_SLAVES-1:0][NO_MASTERS-1:0] slv_aw_req, slv_aw_gnt_oh;
  logic [TOT_SLAVES-1:0][M_IDX_W-1:0]    slv_aw_gnt_idx;
  logic [TOT_SLAVES-1:0]                 slv_aw_arb_valid, slv_aw_arb_ready;
  logic [TOT_SLAVES-1:0]                 s_aw_fire;

  logic [TOT_SLAVES-1:0][NO_MASTERS-1:0] slv_ar_req, slv_ar_gnt_oh;
  logic [TOT_SLAVES-1:0][M_IDX_W-1:0]    slv_ar_gnt_idx;
  logic [TOT_SLAVES-1:0]                 slv_ar_arb_valid, slv_ar_arb_ready;

  logic [TOT_SLAVES-1:0]                 s_w_src_full, s_w_src_valid;
  logic [TOT_SLAVES-1:0][M_IDX_W-1:0]    s_w_src_mst;
  logic [TOT_SLAVES-1:0]                 s_w_last_fire;

  for (genvar s = 0; s < TOT_SLAVES; s++) begin : gen_s_aw_ar_arb
    for (genvar m = 0; m < NO_MASTERS; m++) begin : gen_req_vec
      assign slv_aw_req[s][m] = m_aw_valid[m] &&
                                (m_aw_dec_slv[m] == S_IDX_W'(s)) &&
                                m_aw_id_ok[m] &&
                                !m_w_tgt_full[m];

      assign slv_ar_req[s][m] = m_ar_valid[m] &&
                                (m_ar_dec_slv[m] == S_IDX_W'(s)) &&
                                m_ar_id_ok[m];
    end

    axi4_rr_arbiter #(
      .NUM_REQ    (NO_MASTERS),
      .LOCK_BURST (1'b0)
    ) u_aw_arb (
      .clk_i       (clk_i),
      .rst_ni      (rst_ni),
      .req_i       (slv_aw_req[s]),
      .last_i      (1'b1),
      .ready_i     (slv_aw_arb_ready[s]),
      .gnt_valid_o (slv_aw_arb_valid[s]),
      .grant_idx_o (slv_aw_gnt_idx[s]),
      .gnt_oh_o    (slv_aw_gnt_oh[s])
    );

    // Gate AW valid on !s_w_src_full[s] (registered FIFO flag) so AW handshake
    // atomically pushes both master W-target and slave W-source FIFOs.
    assign s_aw_valid[s]       = slv_aw_arb_valid[s] && !s_w_src_full[s];
    assign slv_aw_arb_ready[s] = s_aw_ready[s]       && !s_w_src_full[s];
    assign s_aw_fire[s]        = s_aw_valid[s]       && s_aw_ready[s];

    always_comb begin
      s_aw_pay[s] = '0;
      for (int unsigned m = 0; m < NO_MASTERS; m++) begin
        if (slv_aw_gnt_idx[s] == M_IDX_W'(m)) begin
          s_aw_pay[s].id    = {M_IDX_W'(m), m_aw_pay[m].id};
          s_aw_pay[s].addr  = m_aw_pay[m].addr;
          s_aw_pay[s].len   = m_aw_pay[m].len;
          s_aw_pay[s].size  = m_aw_pay[m].size;
          s_aw_pay[s].burst = m_aw_pay[m].burst;
        end
      end
    end

    // Records winning master index for Slave s's incoming W bursts
    assign s_w_last_fire[s] = s_w_valid[s] && s_w_ready[s] && s_w_pay[s].last;

    axi4_w_order_fifo #(
      .IDX_W (M_IDX_W),
      .DEPTH (W_FIFO_DEPTH)
    ) u_s_w_src_fifo (
      .clk_i      (clk_i),
      .rst_ni     (rst_ni),
      .push_i     (s_aw_fire[s]),
      .idx_i      (slv_aw_gnt_idx[s]),
      .full_o     (s_w_src_full[s]),
      .pop_i      (s_w_last_fire[s]),
      .head_idx_o (s_w_src_mst[s]),
      .valid_o    (s_w_src_valid[s])
    );

    axi4_rr_arbiter #(
      .NUM_REQ    (NO_MASTERS),
      .LOCK_BURST (1'b0)
    ) u_ar_arb (
      .clk_i       (clk_i),
      .rst_ni      (rst_ni),
      .req_i       (slv_ar_req[s]),
      .last_i      (1'b1),
      .ready_i     (slv_ar_arb_ready[s]),
      .gnt_valid_o (slv_ar_arb_valid[s]),
      .grant_idx_o (slv_ar_gnt_idx[s]),
      .gnt_oh_o    (slv_ar_gnt_oh[s])
    );

    assign s_ar_valid[s]       = slv_ar_arb_valid[s];
    assign slv_ar_arb_ready[s] = s_ar_ready[s];

    always_comb begin
      s_ar_pay[s] = '0;
      for (int unsigned m = 0; m < NO_MASTERS; m++) begin
        if (slv_ar_gnt_idx[s] == M_IDX_W'(m)) begin
          s_ar_pay[s].id    = {M_IDX_W'(m), m_ar_pay[m].id};
          s_ar_pay[s].addr  = m_ar_pay[m].addr;
          s_ar_pay[s].len   = m_ar_pay[m].len;
          s_ar_pay[s].size  = m_ar_pay[m].size;
          s_ar_pay[s].burst = m_ar_pay[m].burst;
        end
      end
    end
  end

  // Combine slave AWREADY / ARREADY grants back to each Master m
  always_comb begin
    for (int unsigned m = 0; m < NO_MASTERS; m++) begin
      m_aw_ready[m] = 1'b0;
      m_ar_ready[m] = 1'b0;
      for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
        if (slv_aw_gnt_oh[s][m] && slv_aw_arb_ready[s]) begin
          m_aw_ready[m] = 1'b1;
        end
        if (slv_ar_gnt_oh[s][m] && slv_ar_arb_ready[s]) begin
          m_ar_ready[m] = 1'b1;
        end
      end
    end
  end

  // ---------------------------------------------------------------------------
  // 5. W Channel Dual-FIFO Crossbar Routing
  // ---------------------------------------------------------------------------
  always_comb begin
    for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
      s_w_valid[s] = 1'b0;
      s_w_pay[s]   = '0;
      if (s_w_src_valid[s]) begin
        for (int unsigned m = 0; m < NO_MASTERS; m++) begin
          if ((s_w_src_mst[s] == M_IDX_W'(m)) &&
              m_w_tgt_valid[m] && (m_w_tgt_slv[m] == S_IDX_W'(s))) begin
            s_w_valid[s] = m_w_valid[m];
            s_w_pay[s]   = m_w_pay[m];
          end
        end
      end
    end

    for (int unsigned m = 0; m < NO_MASTERS; m++) begin
      m_w_ready[m] = 1'b0;
      if (m_w_tgt_valid[m]) begin
        for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
          if ((m_w_tgt_slv[m] == S_IDX_W'(s)) &&
              s_w_src_valid[s] && (s_w_src_mst[s] == M_IDX_W'(m))) begin
            m_w_ready[m] = s_w_ready[s];
          end
        end
      end
    end
  end

  // ---------------------------------------------------------------------------
  // 6. B & R Response Routing (ID-Prefix Decode + Per-Master RR Arbiters)
  // ---------------------------------------------------------------------------
  logic [NO_MASTERS-1:0][TOT_SLAVES-1:0] mst_b_req, mst_b_gnt_oh;
  logic [NO_MASTERS-1:0][S_IDX_W-1:0]    mst_b_gnt_idx;

  logic [NO_MASTERS-1:0][TOT_SLAVES-1:0] mst_r_req, mst_r_gnt_oh;
  logic [NO_MASTERS-1:0][S_IDX_W-1:0]    mst_r_gnt_idx;

  for (genvar m = 0; m < NO_MASTERS; m++) begin : gen_m_b_r_arb
    for (genvar s = 0; s < TOT_SLAVES; s++) begin : gen_resp_req
      logic [M_IDX_W-1:0] b_dst_mst, r_dst_mst;
      assign b_dst_mst       = s_b_pay[s].id[MST_ID_W-1 -: M_IDX_W];
      assign r_dst_mst       = s_r_pay[s].id[MST_ID_W-1 -: M_IDX_W];
      assign mst_b_req[m][s] = s_b_valid[s] && (b_dst_mst == M_IDX_W'(m));
      assign mst_r_req[m][s] = s_r_valid[s] && (r_dst_mst == M_IDX_W'(m));
    end

    axi4_rr_arbiter #(
      .NUM_REQ    (TOT_SLAVES),
      .LOCK_BURST (1'b0)
    ) u_b_arb (
      .clk_i       (clk_i),
      .rst_ni      (rst_ni),
      .req_i       (mst_b_req[m]),
      .last_i      (1'b1),
      .ready_i     (m_b_ready[m]),
      .gnt_valid_o (m_b_valid[m]),
      .grant_idx_o (mst_b_gnt_idx[m]),
      .gnt_oh_o    (mst_b_gnt_oh[m])
    );

    always_comb begin
      m_b_pay[m] = '0;
      for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
        if (mst_b_gnt_idx[m] == S_IDX_W'(s)) begin
          m_b_pay[m].id   = s_b_pay[s].id[SLV_ID_W-1:0];
          m_b_pay[m].resp = s_b_pay[s].resp;
        end
      end
    end

    // Burst-locked RR arbiter keeps multi-beat read bursts contiguous per master
    axi4_rr_arbiter #(
      .NUM_REQ    (TOT_SLAVES),
      .LOCK_BURST (1'b1)
    ) u_r_arb (
      .clk_i       (clk_i),
      .rst_ni      (rst_ni),
      .req_i       (mst_r_req[m]),
      .last_i      (m_r_pay[m].last),
      .ready_i     (m_r_ready[m]),
      .gnt_valid_o (m_r_valid[m]),
      .grant_idx_o (mst_r_gnt_idx[m]),
      .gnt_oh_o    (mst_r_gnt_oh[m])
    );

    always_comb begin
      m_r_pay[m] = '0;
      for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
        if (mst_r_gnt_idx[m] == S_IDX_W'(s)) begin
          m_r_pay[m].id   = s_r_pay[s].id[SLV_ID_W-1:0];
          m_r_pay[m].data = s_r_pay[s].data;
          m_r_pay[m].resp = s_r_pay[s].resp;
          m_r_pay[m].last = s_r_pay[s].last;
        end
      end
    end
  end

  always_comb begin
    for (int unsigned s = 0; s < TOT_SLAVES; s++) begin
      s_b_ready[s] = 1'b0;
      s_r_ready[s] = 1'b0;
      for (int unsigned m = 0; m < NO_MASTERS; m++) begin
        if (mst_b_gnt_oh[m][s] && m_b_ready[m]) begin
          s_b_ready[s] = 1'b1;
        end
        if (mst_r_gnt_oh[m][s] && m_r_ready[m]) begin
          s_r_ready[s] = 1'b1;
        end
      end
    end
  end

endmodule
