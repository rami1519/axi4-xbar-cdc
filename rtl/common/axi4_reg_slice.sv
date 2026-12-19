module axi4_reg_slice #(
  parameter int unsigned                  DATA_W = 32,
  parameter axi4_xbar_pkg::slice_mode_e   MODE   = axi4_xbar_pkg::SLICE_FULL
) (
  input  logic              clk_i,
  input  logic              rst_ni,
  input  logic              s_valid_i,
  output logic              s_ready_o,
  input  logic [DATA_W-1:0] s_data_i,
  output logic              m_valid_o,
  input  logic              m_ready_i,
  output logic [DATA_W-1:0] m_data_o
);

  if (MODE == axi4_xbar_pkg::SLICE_NONE) begin : gen_none
    logic _unused;
    assign _unused   = &{1'b0, clk_i, rst_ni};
    assign m_valid_o = s_valid_i;
    assign m_data_o  = s_data_i;
    assign s_ready_o = m_ready_i;

  end else if (MODE == axi4_xbar_pkg::SLICE_FWD) begin : gen_fwd
    logic              valid_q;
    logic [DATA_W-1:0] data_q;

    assign s_ready_o = !valid_q || m_ready_i;
    assign m_valid_o = valid_q;
    assign m_data_o  = data_q;

    always_ff @(posedge clk_i or negedge rst_ni) begin
      if (!rst_ni) begin
        valid_q <= 1'b0;
        data_q  <= '0;
      end else if (s_ready_o) begin
        valid_q <= s_valid_i;
        if (s_valid_i) begin
          data_q <= s_data_i;
        end
      end
    end

  end else begin : gen_full
    // 2-slot skid buffer: registers both forward (valid/data) and backward (ready) paths
    logic              main_valid_q, skid_valid_q;
    logic [DATA_W-1:0] main_data_q,  skid_data_q;

    assign m_valid_o = main_valid_q;
    assign m_data_o  = main_data_q;
    assign s_ready_o = !skid_valid_q;

    always_ff @(posedge clk_i or negedge rst_ni) begin
      if (!rst_ni) begin
        main_valid_q <= 1'b0;
        skid_valid_q <= 1'b0;
        main_data_q  <= '0;
        skid_data_q  <= '0;
      end else begin
        if (s_valid_i && s_ready_o) begin
          if (!main_valid_q || m_ready_i) begin
            main_valid_q <= 1'b1;
            main_data_q  <= s_data_i;
          end else begin
            skid_valid_q <= 1'b1;
            skid_data_q  <= s_data_i;
          end
        end else if (m_ready_i) begin
          if (skid_valid_q) begin
            main_valid_q <= 1'b1;
            main_data_q  <= skid_data_q;
            skid_valid_q <= 1'b0;
          end else begin
            main_valid_q <= 1'b0;
          end
        end
      end
    end
  end

endmodule
