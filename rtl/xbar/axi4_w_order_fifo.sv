module axi4_w_order_fifo #(
  parameter int unsigned IDX_W = 2,
  parameter int unsigned DEPTH = 8
) (
  input  logic             clk_i,
  input  logic             rst_ni,
  input  logic             push_i,
  input  logic [IDX_W-1:0] idx_i,
  output logic             full_o,
  input  logic             pop_i,
  output logic [IDX_W-1:0] head_idx_o,
  output logic             valid_o
);

  logic empty;

  assign valid_o = !empty;

  sync_fifo #(
    .DATA_W      (IDX_W),
    .DEPTH       (DEPTH),
    .FALLTHROUGH (1'b1)
  ) u_fifo (
    .clk_i   (clk_i),
    .rst_ni  (rst_ni),
    .flush_i (1'b0),
    .push_i  (push_i),
    .data_i  (idx_i),
    .full_o  (full_o),
    .pop_i   (pop_i),
    .data_o  (head_idx_o),
    .empty_o (empty)
  );

endmodule
