`include "axi/typedef.svh"

module axi_xbar_3x3_wrap #(
  parameter int unsigned AXI_ADDR_WIDTH = 32,
  parameter int unsigned AXI_DATA_WIDTH = 32,
  parameter int unsigned AXI_ID_WIDTH   = 4,
  parameter int unsigned AXI_USER_WIDTH = 1
) (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic [2:0][255:0] slv_req_flat_i,
  output logic [2:0][127:0] slv_resp_flat_o,
  output logic [2:0][255:0] mst_req_flat_o,
  input  logic [2:0][127:0] mst_resp_flat_i
);
  localparam int unsigned SLV_PORTS = 3;
  localparam int unsigned MST_PORTS = 3;
  localparam int unsigned MST_ID_WIDTH = AXI_ID_WIDTH + $clog2(SLV_PORTS);

  typedef logic [AXI_ADDR_WIDTH-1:0]   addr_t;
  typedef logic [AXI_DATA_WIDTH-1:0]   data_t;
  typedef logic [AXI_DATA_WIDTH/8-1:0] strb_t;
  typedef logic [AXI_USER_WIDTH-1:0]   user_t;
  typedef logic [AXI_ID_WIDTH-1:0]     slv_id_t;
  typedef logic [MST_ID_WIDTH-1:0]     mst_id_t;

  `AXI_TYPEDEF_ALL(slv, addr_t, slv_id_t, data_t, strb_t, user_t)
  `AXI_TYPEDEF_ALL(mst, addr_t, mst_id_t, data_t, strb_t, user_t)

  localparam axi_pkg::xbar_cfg_t XBAR_CFG = '{
    NoSlvPorts:         SLV_PORTS,
    NoMstPorts:         MST_PORTS,
    MaxMstTrans:        4,
    MaxSlvTrans:        4,
    FallThrough:        1'b0,
    LatencyMode:        axi_pkg::NO_LATENCY,
    PipelineStages:     0,
    AxiIdWidthSlvPorts: AXI_ID_WIDTH,
    AxiIdUsedSlvPorts:  AXI_ID_WIDTH,
    UniqueIds:          1'b0,
    AxiAddrWidth:       AXI_ADDR_WIDTH,
    AxiDataWidth:       AXI_DATA_WIDTH,
    NoAddrRules:        3
  };

  slv_req_t  [SLV_PORTS-1:0] slv_reqs;
  slv_resp_t [SLV_PORTS-1:0] slv_resps;
  mst_req_t  [MST_PORTS-1:0] mst_reqs;
  mst_resp_t [MST_PORTS-1:0] mst_resps;

  for (genvar i = 0; i < SLV_PORTS; i++) begin : gen_slv_pack
    assign slv_reqs[i]        = slv_req_t'(slv_req_flat_i[i][$bits(slv_req_t)-1:0]);
    assign slv_resp_flat_o[i] = {{(128-$bits(slv_resp_t)){1'b0}}, slv_resps[i]};
  end

  for (genvar j = 0; j < MST_PORTS; j++) begin : gen_mst_pack
    assign mst_req_flat_o[j]  = {{(256-$bits(mst_req_t)){1'b0}}, mst_reqs[j]};
    assign mst_resps[j]       = mst_resp_t'(mst_resp_flat_i[j][$bits(mst_resp_t)-1:0]);
  end

  axi_pkg::xbar_rule_32_t [2:0] addr_map;
  assign addr_map[0] = '{idx: 32'd0, start_addr: 32'h0000_0000, end_addr: 32'h0001_0000};
  assign addr_map[1] = '{idx: 32'd1, start_addr: 32'h0001_0000, end_addr: 32'h0002_0000};
  assign addr_map[2] = '{idx: 32'd2, start_addr: 32'h0002_0000, end_addr: 32'h0003_0000};

  axi_xbar #(
    .Cfg           (XBAR_CFG),
    .ATOPs         (1'b0),
    .Connectivity  ('1),
    .slv_aw_chan_t (slv_aw_chan_t),
    .mst_aw_chan_t (mst_aw_chan_t),
    .w_chan_t      (slv_w_chan_t),
    .slv_b_chan_t  (slv_b_chan_t),
    .mst_b_chan_t  (mst_b_chan_t),
    .slv_ar_chan_t (slv_ar_chan_t),
    .mst_ar_chan_t (mst_ar_chan_t),
    .slv_r_chan_t  (slv_r_chan_t),
    .mst_r_chan_t  (mst_r_chan_t),
    .slv_req_t     (slv_req_t),
    .slv_resp_t    (slv_resp_t),
    .mst_req_t     (mst_req_t),
    .mst_resp_t    (mst_resp_t),
    .rule_t        (axi_pkg::xbar_rule_32_t)
  ) i_xbar (
    .clk_i                 (clk_i),
    .rst_ni                (rst_ni),
    .slv_ports_req_i       (slv_reqs),
    .slv_ports_resp_o      (slv_resps),
    .mst_ports_req_o       (mst_reqs),
    .mst_ports_resp_i      (mst_resps),
    .addr_map_i            (addr_map),
    .en_default_mst_port_i ('0),
    .default_mst_port_i    ('0)
  );
endmodule
