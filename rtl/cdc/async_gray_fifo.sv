module async_gray_fifo #(
  parameter int unsigned DATA_W = 32,
  parameter int unsigned DEPTH  = 4
) (
  // Write clock domain
  input  logic              wclk_i,
  input  logic              wrst_ni,
  input  logic              winc_i,
  input  logic [DATA_W-1:0] wdata_i,
  output logic              wfull_o,

  // Read clock domain
  input  logic              rclk_i,
  input  logic              rrst_ni,
  input  logic              rinc_i,
  output logic [DATA_W-1:0] rdata_o,
  output logic              rempty_o
);

`ifndef SYNTHESIS
`ifndef FORMAL
  initial begin
    if (DEPTH < 2 || (DEPTH & (DEPTH - 1)) != 0) begin
      $fatal(1, "async_gray_fifo DEPTH (%0d) must be a power of 2 >= 2", DEPTH);
    end
  end
`endif
`endif

  localparam int unsigned ADDR_W = $clog2(DEPTH);
  localparam int unsigned PTR_W  = ADDR_W + 1;

  // Dual-port storage array
  logic [DATA_W-1:0] mem_q [DEPTH];

  // Write domain registers
  logic [PTR_W-1:0] wptr_bin_q,  wptr_bin_next;
  logic [PTR_W-1:0] wptr_gray_q, wptr_gray_next;
  logic             wfull_q,     wfull_next;
  logic             wpush;

  (* ASYNC_REG = "TRUE" *) logic [PTR_W-1:0] rptr_gray_sync1_q;
  (* ASYNC_REG = "TRUE" *) logic [PTR_W-1:0] rptr_gray_sync2_q;

  // Read domain registers
  logic [PTR_W-1:0] rptr_bin_q,  rptr_bin_next;
  logic [PTR_W-1:0] rptr_gray_q, rptr_gray_next;
  logic             rempty_q,    rempty_next;
  logic             rpop;

  (* ASYNC_REG = "TRUE" *) logic [PTR_W-1:0] wptr_gray_sync1_q;
  (* ASYNC_REG = "TRUE" *) logic [PTR_W-1:0] wptr_gray_sync2_q;

  // ---------------------------------------------------------------------------
  // Write Clock Domain
  // ---------------------------------------------------------------------------
  assign wpush          = winc_i && !wfull_q;
  assign wptr_bin_next  = wptr_bin_q + PTR_W'(wpush);
  assign wptr_gray_next = (wptr_bin_next >> 1) ^ wptr_bin_next;

  if (PTR_W == 2) begin : gen_full_d2
    assign wfull_next = (wptr_gray_next == ~rptr_gray_sync2_q);
  end else begin : gen_full_dn
    assign wfull_next = (wptr_gray_next == {~rptr_gray_sync2_q[PTR_W-1:PTR_W-2],
                                            rptr_gray_sync2_q[PTR_W-3:0]});
  end

  always_ff @(posedge wclk_i or negedge wrst_ni) begin
    if (!wrst_ni) begin
      rptr_gray_sync1_q <= '0;
      rptr_gray_sync2_q <= '0;
    end else begin
      rptr_gray_sync1_q <= rptr_gray_q;
      rptr_gray_sync2_q <= rptr_gray_sync1_q;
    end
  end

  always_ff @(posedge wclk_i or negedge wrst_ni) begin
    if (!wrst_ni) begin
      wptr_bin_q  <= '0;
      wptr_gray_q <= '0;
      wfull_q     <= 1'b0;
    end else begin
      wptr_bin_q  <= wptr_bin_next;
      wptr_gray_q <= wptr_gray_next;
      wfull_q     <= wfull_next;
    end
  end

  always_ff @(posedge wclk_i) begin
    if (wpush) begin
      mem_q[wptr_bin_q[ADDR_W-1:0]] <= wdata_i;
    end
  end

  assign wfull_o = wfull_q;

  // ---------------------------------------------------------------------------
  // Read Clock Domain
  // ---------------------------------------------------------------------------
  assign rpop           = rinc_i && !rempty_q;
  assign rptr_bin_next  = rptr_bin_q + PTR_W'(rpop);
  assign rptr_gray_next = (rptr_bin_next >> 1) ^ rptr_bin_next;
  assign rempty_next    = (rptr_gray_next == wptr_gray_sync2_q);

  always_ff @(posedge rclk_i or negedge rrst_ni) begin
    if (!rrst_ni) begin
      wptr_gray_sync1_q <= '0;
      wptr_gray_sync2_q <= '0;
    end else begin
      wptr_gray_sync1_q <= wptr_gray_q;
      wptr_gray_sync2_q <= wptr_gray_sync1_q;
    end
  end

  always_ff @(posedge rclk_i or negedge rrst_ni) begin
    if (!rrst_ni) begin
      rptr_bin_q  <= '0;
      rptr_gray_q <= '0;
      rempty_q    <= 1'b1;
    end else begin
      rptr_bin_q  <= rptr_bin_next;
      rptr_gray_q <= rptr_gray_next;
      rempty_q    <= rempty_next;
    end
  end

  assign rdata_o  = mem_q[rptr_bin_q[ADDR_W-1:0]];
  assign rempty_o = rempty_q;

`ifdef FORMAL
  // White-box Gray-code unit-distance invariants (<= 1 bit changes per active clock edge)
  logic [PTR_W-1:0] f_wptr_gray_prev_q = '0;
  logic [PTR_W-1:0] f_rptr_gray_prev_q = '0;
  logic             f_w_past_valid     = 1'b0;
  logic             f_r_past_valid     = 1'b0;

  always_ff @(posedge wclk_i or negedge wrst_ni) begin
    if (!wrst_ni) begin
      f_wptr_gray_prev_q <= '0;
      f_w_past_valid     <= 1'b0;
    end else begin
      f_w_past_valid     <= 1'b1;
      f_wptr_gray_prev_q <= wptr_gray_q;
      if (f_w_past_valid) begin
        assert ($countones(wptr_gray_q ^ f_wptr_gray_prev_q) <= 1);
      end
    end
  end

  always_ff @(posedge rclk_i or negedge rrst_ni) begin
    if (!rrst_ni) begin
      f_rptr_gray_prev_q <= '0;
      f_r_past_valid     <= 1'b0;
    end else begin
      f_r_past_valid     <= 1'b1;
      f_rptr_gray_prev_q <= rptr_gray_q;
      if (f_r_past_valid) begin
        assert ($countones(rptr_gray_q ^ f_rptr_gray_prev_q) <= 1);
      end
    end
  end
`endif

endmodule
