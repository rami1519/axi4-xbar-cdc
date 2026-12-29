module async_gray_fifo_formal (
  input logic       wclk_i,
  input logic       wrst_ni,
  input logic       winc_i,
  input logic [7:0] wdata_i,
  input logic       rclk_i,
  input logic       rrst_ni,
  input logic       rinc_i
);

  localparam int unsigned DATA_W = 8;
  localparam int unsigned DEPTH  = 4;

  (* gclk *) logic gclk;

  logic              wfull_o;
  logic [DATA_W-1:0] rdata_o;
  logic              rempty_o;

  async_gray_fifo #(
    .DATA_W (DATA_W),
    .DEPTH  (DEPTH)
  ) dut (
    .wclk_i   (wclk_i),
    .wrst_ni  (wrst_ni),
    .winc_i   (winc_i),
    .wdata_i  (wdata_i),
    .wfull_o  (wfull_o),
    .rclk_i   (rclk_i),
    .rrst_ni  (rrst_ni),
    .rinc_i   (rinc_i),
    .rdata_o  (rdata_o),
    .rempty_o (rempty_o)
  );

  logic       f_past_valid = 1'b0;
  logic [1:0] rst_cnt      = 2'd0;

  always_ff @(posedge gclk) begin
    f_past_valid <= 1'b1;
    if (rst_cnt != 2'd3) begin
      rst_cnt <= rst_cnt + 2'd1;
    end
  end

  always_comb begin
    if (!f_past_valid) begin
      assume (!wclk_i && !rclk_i);
      assume (!wrst_ni && !rrst_ni);
    end else if (rst_cnt < 2'd2) begin
      assume (!wrst_ni && !rrst_ni);
    end else begin
      assume (wrst_ni && rrst_ni);
    end
  end

  always_ff @(posedge gclk) begin
    if (f_past_valid && wrst_ni && !$rose(wclk_i)) begin
      assume ($stable(winc_i));
      assume ($stable(wdata_i));
    end
    if (f_past_valid && rrst_ni && !$rose(rclk_i)) begin
      assume ($stable(rinc_i));
    end
  end

  // Black-box shadow scoreboard
  logic [DATA_W-1:0] shadow_mem [16];
  logic [4:0]        shadow_wr_cnt = 5'd0;
  logic [4:0]        shadow_rd_cnt = 5'd0;

  always_ff @(posedge wclk_i or negedge wrst_ni) begin
    if (!wrst_ni) begin
      shadow_wr_cnt <= 5'd0;
    end else if (winc_i && !wfull_o) begin
      shadow_mem[shadow_wr_cnt[3:0]] <= wdata_i;
      shadow_wr_cnt <= shadow_wr_cnt + 5'd1;
    end
  end

  always_ff @(posedge rclk_i or negedge rrst_ni) begin
    if (!rrst_ni) begin
      shadow_rd_cnt <= 5'd0;
    end else if (rinc_i && !rempty_o) begin
      shadow_rd_cnt <= shadow_rd_cnt + 5'd1;
    end
  end

  // Overflow, underflow & reachability checks
  always_ff @(posedge gclk) begin
    if (f_past_valid && wrst_ni && rrst_ni) begin
      assert (shadow_wr_cnt >= shadow_rd_cnt);
      assert ((shadow_wr_cnt - shadow_rd_cnt) <= 5'(DEPTH));

      cover (wfull_o);
      cover (shadow_rd_cnt == 5'd6 && rempty_o);
    end
  end

  // Exact FIFO ordering & data integrity whenever read data is valid
  always_ff @(posedge rclk_i) begin
    if (rrst_ni && !rempty_o) begin
      assert (shadow_wr_cnt > shadow_rd_cnt);
      assert (rdata_o == shadow_mem[shadow_rd_cnt[3:0]]);
    end
  end

endmodule
