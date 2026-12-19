module axi4_rr_arbiter #(
  parameter int unsigned NUM_REQ    = 3,
  parameter bit          LOCK_BURST = 1'b0,
  localparam int unsigned IDX_W     = (NUM_REQ > 1) ? $clog2(NUM_REQ) : 1
) (
  input  logic               clk_i,
  input  logic               rst_ni,
  input  logic [NUM_REQ-1:0] req_i,
  input  logic               last_i,
  input  logic               ready_i,
  output logic               gnt_valid_o,
  output logic [IDX_W-1:0]   grant_idx_o,
  output logic [NUM_REQ-1:0] gnt_oh_o
);

  logic [IDX_W-1:0] rr_ptr_q;
  logic             locked_q;
  logic [IDX_W-1:0] lock_idx_q;

  logic             rr_found;
  logic [IDX_W-1:0] rr_idx;

  // Circular priority scan starting at rr_ptr_q
  always_comb begin
    rr_found = 1'b0;
    rr_idx   = rr_ptr_q;
    for (int unsigned k = 0; k < NUM_REQ; k++) begin
      int unsigned cand;
      cand = int'(rr_ptr_q) + k;
      if (cand >= NUM_REQ) begin
        cand = cand - NUM_REQ;
      end
      if (!rr_found && req_i[cand[IDX_W-1:0]]) begin
        rr_found = 1'b1;
        rr_idx   = cand[IDX_W-1:0];
      end
    end
  end

  // Hold locked index across backpressure stalls and multi-beat bursts
  always_comb begin
    if (locked_q) begin
      grant_idx_o = lock_idx_q;
      gnt_valid_o = req_i[lock_idx_q];
    end else begin
      grant_idx_o = rr_idx;
      gnt_valid_o = rr_found;
    end

    gnt_oh_o = '0;
    if (gnt_valid_o) begin
      gnt_oh_o[grant_idx_o] = 1'b1;
    end
  end

  logic fire;
  logic burst_done;

  assign fire       = gnt_valid_o && ready_i;
  assign burst_done = fire && (!LOCK_BURST || last_i);

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      rr_ptr_q   <= '0;
      locked_q   <= 1'b0;
      lock_idx_q <= '0;
    end else begin
      if (burst_done) begin
        locked_q <= 1'b0;
        if (grant_idx_o == IDX_W'(NUM_REQ - 1)) begin
          rr_ptr_q <= '0;
        end else begin
          rr_ptr_q <= grant_idx_o + IDX_W'(1);
        end
      end else if (gnt_valid_o && !locked_q) begin
        locked_q   <= 1'b1;
        lock_idx_q <= grant_idx_o;
      end
    end
  end

endmodule
