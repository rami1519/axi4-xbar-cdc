module axi4_id_table #(
  parameter int unsigned ID_W             = 4,
  parameter int unsigned SLV_IDX_W        = 2,
  parameter int unsigned MAX_TRANS_PER_ID = 4,
  parameter int unsigned MAX_TOTAL_TRANS  = 8
) (
  input  logic                 clk_i,
  input  logic                 rst_ni,

  // Combinational lookup for incoming AW/AR transaction
  input  logic [ID_W-1:0]      lookup_id_i,
  input  logic [SLV_IDX_W-1:0] lookup_slv_i,
  output logic                 can_issue_o,

  // Allocate on AW/AR handshake
  input  logic                 alloc_i,
  input  logic [ID_W-1:0]      alloc_id_i,
  input  logic [SLV_IDX_W-1:0] alloc_slv_i,

  // Deallocate on B / RLAST handshake
  input  logic                 free_i,
  input  logic [ID_W-1:0]      free_id_i
);

  localparam int unsigned NUM_IDS   = 1 << ID_W;
  localparam int unsigned CNT_W     = $clog2(MAX_TRANS_PER_ID + 1);
  localparam int unsigned TOT_CNT_W = $clog2(MAX_TOTAL_TRANS + 1);

  logic [CNT_W-1:0]     cnt_q [NUM_IDS];
  logic [SLV_IDX_W-1:0] slv_q [NUM_IDS];
  logic [TOT_CNT_W-1:0] tot_cnt_q;

  logic id_unused;
  logic id_same_slv;
  logic id_has_room;
  logic tot_has_room;

  assign id_unused    = (cnt_q[lookup_id_i] == '0);
  assign id_same_slv  = (slv_q[lookup_id_i] == lookup_slv_i);
  assign id_has_room  = (cnt_q[lookup_id_i] < CNT_W'(MAX_TRANS_PER_ID));
  assign tot_has_room = (tot_cnt_q < TOT_CNT_W'(MAX_TOTAL_TRANS));

  assign can_issue_o  = tot_has_room && id_has_room && (id_unused || id_same_slv);

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      tot_cnt_q <= '0;
      for (int unsigned i = 0; i < NUM_IDS; i++) begin
        cnt_q[i] <= '0;
        slv_q[i] <= '0;
      end
    end else begin
      case ({alloc_i, free_i})
        2'b10:   tot_cnt_q <= tot_cnt_q + TOT_CNT_W'(1);
        2'b01:   tot_cnt_q <= tot_cnt_q - TOT_CNT_W'(1);
        default: tot_cnt_q <= tot_cnt_q;
      endcase

      if (alloc_i && free_i && (alloc_id_i == free_id_i)) begin
        slv_q[alloc_id_i] <= alloc_slv_i;
      end else begin
        if (alloc_i) begin
          cnt_q[alloc_id_i] <= cnt_q[alloc_id_i] + CNT_W'(1);
          slv_q[alloc_id_i] <= alloc_slv_i;
        end
        if (free_i) begin
          cnt_q[free_id_i] <= cnt_q[free_id_i] - CNT_W'(1);
        end
      end
    end
  end

endmodule
