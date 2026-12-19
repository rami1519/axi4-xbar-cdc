module axi4_addr_dec #(
  parameter int unsigned ADDR_W    = 64,
  parameter int unsigned NO_SLAVES = 3,
  parameter int unsigned NO_RULES  = 3
) (
  input  logic [ADDR_W-1:0]                        addr_i,
  input  axi4_xbar_pkg::addr_rule_t [NO_RULES-1:0] addr_map_i,
  output logic [$clog2(NO_SLAVES+1)-1:0]           slv_idx_o,
  output logic                                     dec_valid_o
);
  localparam int unsigned IDX_W = $clog2(NO_SLAVES + 1);

  function automatic logic is_pow2_span(input logic [ADDR_W-1:0] span);
    return (span != '0) && ((span & (span - {{(ADDR_W-1){1'b0}}, 1'b1})) == '0);
  endfunction

  always_comb begin
    slv_idx_o   = NO_SLAVES[IDX_W-1:0];
    dec_valid_o = 1'b0;

    for (int unsigned r = 0; r < NO_RULES; r++) begin
      logic [ADDR_W-1:0] base_a;
      logic [ADDR_W-1:0] end_a;
      logic [ADDR_W-1:0] span;
      logic [ADDR_W-1:0] mask;
      logic              hit;

      base_a = ADDR_W'(addr_map_i[r].start_addr);
      end_a  = ADDR_W'(addr_map_i[r].end_addr);
      span   = (end_a >= base_a) ? (end_a - base_a) : '0;
      mask   = ~(span - {{(ADDR_W-1){1'b0}}, 1'b1});

      if (is_pow2_span(span) && ((base_a & ~mask) == '0)) begin
        hit = (((addr_i ^ base_a) & mask) == '0);
      end else begin
        hit = (addr_i >= base_a) && (addr_i < end_a);
      end

      if (hit && !dec_valid_o) begin
        slv_idx_o   = addr_map_i[r].idx[IDX_W-1:0];
        dec_valid_o = 1'b1;
      end
    end
  end
endmodule
