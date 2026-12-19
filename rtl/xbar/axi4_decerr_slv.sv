module axi4_decerr_slv
  import axi4_xbar_pkg::*;
#(
  parameter int unsigned ID_W      = 6,
  parameter int unsigned DATA_W    = 32,
  parameter int unsigned MAX_TRANS = 4
) (
  input  logic              clk_i,
  input  logic              rst_ni,

  // Write Address Channel
  input  logic              awvalid_i,
  output logic              awready_o,
  input  logic [ID_W-1:0]   awid_i,

  // Write Data Channel
  input  logic              wvalid_i,
  output logic              wready_o,
  input  logic              wlast_i,

  // Write Response Channel
  output logic              bvalid_o,
  input  logic              bready_i,
  output logic [ID_W-1:0]   bid_o,
  output logic [1:0]        bresp_o,

  // Read Address Channel
  input  logic              arvalid_i,
  output logic              arready_o,
  input  logic [ID_W-1:0]   arid_i,
  input  logic [7:0]        arlen_i,

  // Read Data Channel
  output logic              rvalid_o,
  input  logic              rready_i,
  output logic [ID_W-1:0]   rid_o,
  output logic [DATA_W-1:0] rdata_o,
  output logic [1:0]        rresp_o,
  output logic              rlast_o
);

  // ---------------------------------------------------------------------------
  // Write Path: Buffer AWID -> Drain W burst until WLAST -> Emit BRESP=DECERR
  // ---------------------------------------------------------------------------
  logic            aw_fifo_full, aw_fifo_empty;
  logic [ID_W-1:0] aw_fifo_head_id;
  logic            b_fifo_full,  b_fifo_empty;
  logic [ID_W-1:0] b_fifo_head_id;

  logic aw_push, w_beat_fire, w_burst_done, b_pop;

  assign awready_o    = !aw_fifo_full;
  assign aw_push      = awvalid_i && awready_o;

  assign wready_o     = !aw_fifo_empty && !b_fifo_full;
  assign w_beat_fire  = wvalid_i && wready_o;
  assign w_burst_done = w_beat_fire && wlast_i;

  assign bvalid_o     = !b_fifo_empty;
  assign bid_o        = b_fifo_head_id;
  assign bresp_o      = RESP_DECERR;
  assign b_pop        = bvalid_o && bready_i;

  sync_fifo #(
    .DATA_W      (ID_W),
    .DEPTH       (MAX_TRANS),
    .FALLTHROUGH (1'b1)
  ) u_aw_id_fifo (
    .clk_i   (clk_i),
    .rst_ni  (rst_ni),
    .flush_i (1'b0),
    .push_i  (aw_push),
    .data_i  (awid_i),
    .full_o  (aw_fifo_full),
    .pop_i   (w_burst_done),
    .data_o  (aw_fifo_head_id),
    .empty_o (aw_fifo_empty)
  );

  sync_fifo #(
    .DATA_W      (ID_W),
    .DEPTH       (MAX_TRANS),
    .FALLTHROUGH (1'b1)
  ) u_b_id_fifo (
    .clk_i   (clk_i),
    .rst_ni  (rst_ni),
    .flush_i (1'b0),
    .push_i  (w_burst_done),
    .data_i  (aw_fifo_head_id),
    .full_o  (b_fifo_full),
    .pop_i   (b_pop),
    .data_o  (b_fifo_head_id),
    .empty_o (b_fifo_empty)
  );

  // ---------------------------------------------------------------------------
  // Read Path: Buffer {ARID, ARLEN} -> Synthesize (ARLEN+1) R beats w/ DECERR
  // ---------------------------------------------------------------------------
  typedef struct packed {
    logic [ID_W-1:0] id;
    logic [7:0]      len;
  } ar_meta_t;

  logic       ar_fifo_full, ar_fifo_empty;
  ar_meta_t   ar_fifo_in,   ar_fifo_head;
  logic [7:0] r_beat_cnt_q;
  logic       ar_push, r_beat_fire, r_burst_done;

  assign ar_fifo_in   = '{id: arid_i, len: arlen_i};
  assign arready_o    = !ar_fifo_full;
  assign ar_push      = arvalid_i && arready_o;

  assign rvalid_o     = !ar_fifo_empty;
  assign rid_o        = ar_fifo_head.id;
  assign rdata_o      = '0;
  assign rresp_o      = RESP_DECERR;
  assign rlast_o      = (r_beat_cnt_q == ar_fifo_head.len);
  assign r_beat_fire  = rvalid_o && rready_i;
  assign r_burst_done = r_beat_fire && rlast_o;

  sync_fifo #(
    .DATA_W      ($bits(ar_meta_t)),
    .DEPTH       (MAX_TRANS),
    .FALLTHROUGH (1'b1)
  ) u_ar_meta_fifo (
    .clk_i   (clk_i),
    .rst_ni  (rst_ni),
    .flush_i (1'b0),
    .push_i  (ar_push),
    .data_i  (ar_fifo_in),
    .full_o  (ar_fifo_full),
    .pop_i   (r_burst_done),
    .data_o  (ar_fifo_head),
    .empty_o (ar_fifo_empty)
  );

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      r_beat_cnt_q <= 8'd0;
    end else if (r_burst_done) begin
      r_beat_cnt_q <= 8'd0;
    end else if (r_beat_fire) begin
      r_beat_cnt_q <= r_beat_cnt_q + 8'd1;
    end
  end

endmodule
