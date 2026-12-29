`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [0:0] PI_wclk_i;
  reg [0:0] PI_rrst_ni;
  reg [0:0] PI_winc_i;
  reg [0:0] PI_rclk_i;
  reg [0:0] PI_rinc_i;
  reg [0:0] PI_wrst_ni;
  reg [7:0] PI_wdata_i;
  async_gray_fifo_formal UUT (
    .wclk_i(PI_wclk_i),
    .rrst_ni(PI_rrst_ni),
    .winc_i(PI_winc_i),
    .rclk_i(PI_rclk_i),
    .rinc_i(PI_rinc_i),
    .wrst_ni(PI_wrst_ni),
    .wdata_i(PI_wdata_i)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$0/shadow_rd_cnt[4:0]#sampled$989  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$0/shadow_wr_cnt[4:0]#sampled$1007  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$550#sampled$1025  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$557#sampled$1035  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$564#sampled$1045  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$571#sampled$1055  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$578#sampled$1065  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$585#sampled$1075  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$592#sampled$1085  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$599#sampled$1095  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$606#sampled$1105  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$613#sampled$1115  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$620#sampled$1125  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$627#sampled$1135  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$634#sampled$1145  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$641#sampled$1155  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$648#sampled$1165  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$$auto$rtlil .\cc:3333:Mux$655#sampled$1175  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[0]#sampled$1023  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[10]#sampled$1123  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[11]#sampled$1133  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[12]#sampled$1143  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[13]#sampled$1153  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[14]#sampled$1163  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[15]#sampled$1173  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[1]#sampled$1033  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[2]#sampled$1043  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[3]#sampled$1053  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[4]#sampled$1063  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[5]#sampled$1073  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[6]#sampled$1083  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[7]#sampled$1093  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[8]#sampled$1103  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_mem[9]#sampled$1113  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_rd_cnt#sampled$987  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:101:sample_data$/shadow_wr_cnt#sampled$1005  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:75:sample_control$$auto$rtlil .\cc:3197:Not$1016#sampled$1017  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:75:sample_control$$auto$rtlil .\cc:3197:Not$998#sampled$999  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:87:sample_control_edge$/rclk_i#sampled$991  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:87:sample_control_edge$/wclk_i#sampled$1107  = 1'b1;
    UUT._witness_.anyinit_procdff_667 = 1'b0;
    UUT._witness_.anyinit_procdff_668 = 1'b0;
    UUT._witness_.anyinit_procdff_669 = 8'b00000000;
    UUT._witness_.anyinit_procdff_670 = 1'b0;
    UUT._witness_.anyinit_procdff_671 = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/f_r_past_valid#sampled$717  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/f_rptr_gray_prev_q#sampled$699  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/f_w_past_valid#sampled$753  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/f_wptr_gray_prev_q#sampled$735  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rempty_next#sampled$809  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rempty_q#sampled$807  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_bin_next#sampled$773  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_bin_q#sampled$771  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_next#sampled$791  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_q#sampled$701  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_q#sampled$789  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_sync1_q#sampled$915  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_sync1_q#sampled$935  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/rptr_gray_sync2_q#sampled$933  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wfull_next#sampled$899  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wfull_q#sampled$897  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_bin_next#sampled$863  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_bin_q#sampled$861  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_next#sampled$881  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_q#sampled$827  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_q#sampled$879  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_sync1_q#sampled$825  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_sync1_q#sampled$845  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$/wptr_gray_sync2_q#sampled$843  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:101:sample_data$1'1#sampled$755  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:208:execute$mem_q#0#en_q$691  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:211:execute$mem_q#0#addr_q$693  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:214:execute$mem_q#0#data_q$695  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:75:sample_control$$auto$rtlil .\cc:3197:Not$836#sampled$837  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:75:sample_control$$auto$rtlil .\cc:3197:Not$890#sampled$891  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:87:sample_control_edge$/rclk_i#sampled$847  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:87:sample_control_edge$/wclk_i#sampled$901  = 1'b1;
    UUT.f_past_valid = 1'b0;
    UUT.rst_cnt = 2'b00;
    UUT.dut.mem_q[2'b00] = 8'b00000001;
    UUT.dut.mem_q[2'b01] = 8'b11111111;
    UUT.dut.mem_q[2'b10] = 8'b11111111;
    UUT.dut.mem_q[2'b11] = 8'b11111111;

    // state 0
    PI_wclk_i = 1'b0;
    PI_rrst_ni = 1'b0;
    PI_winc_i = 1'b0;
    PI_rclk_i = 1'b0;
    PI_rinc_i = 1'b0;
    PI_wrst_ni = 1'b0;
    PI_wdata_i = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b0;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b0;
      PI_wdata_i <= 8'b11111110;
    end

    // state 2
    if (cycle == 1) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111110;
    end

    // state 3
    if (cycle == 2) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 4
    if (cycle == 3) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 5
    if (cycle == 4) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 6
    if (cycle == 5) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 7
    if (cycle == 6) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 8
    if (cycle == 7) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 9
    if (cycle == 8) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 10
    if (cycle == 9) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 11
    if (cycle == 10) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 12
    if (cycle == 11) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 13
    if (cycle == 12) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 14
    if (cycle == 13) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 15
    if (cycle == 14) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 16
    if (cycle == 15) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 17
    if (cycle == 16) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 18
    if (cycle == 17) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b1;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 19
    if (cycle == 18) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 20
    if (cycle == 19) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 21
    if (cycle == 20) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 22
    if (cycle == 21) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 23
    if (cycle == 22) begin
      PI_wclk_i <= 1'b0;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 24
    if (cycle == 23) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 25
    if (cycle == 24) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b0;
      PI_rinc_i <= 1'b1;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    // state 26
    if (cycle == 25) begin
      PI_wclk_i <= 1'b1;
      PI_rrst_ni <= 1'b1;
      PI_winc_i <= 1'b0;
      PI_rclk_i <= 1'b1;
      PI_rinc_i <= 1'b0;
      PI_wrst_ni <= 1'b1;
      PI_wdata_i <= 8'b11111111;
    end

    genclock <= cycle < 26;
    cycle <= cycle + 1;
  end
endmodule
