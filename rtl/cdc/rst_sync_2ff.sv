`timescale 1ns/1ps

module rst_sync_2ff (
  input  logic clk,
  input  logic async_rst_n, // active-low async assert
  output logic sync_rst_n
);
  logic q1;

  always_ff @(posedge clk or negedge async_rst_n) begin
    if (!async_rst_n) begin
      q1         <= 1'b0;
      sync_rst_n <= 1'b0;
    end else begin
      q1         <= 1'b1;
      sync_rst_n <= q1;
    end
  end
endmodule
