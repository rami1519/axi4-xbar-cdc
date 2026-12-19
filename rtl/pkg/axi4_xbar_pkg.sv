package axi4_xbar_pkg;

  typedef enum logic [1:0] {
    SLICE_NONE = 2'd0,
    SLICE_FWD  = 2'd1,
    SLICE_FULL = 2'd2
  } slice_mode_e;

  typedef enum logic [1:0] {
    BURST_FIXED = 2'b00,
    BURST_INCR  = 2'b01,
    BURST_WRAP  = 2'b10
  } burst_type_e;

  typedef enum logic [1:0] {
    RESP_OKAY   = 2'b00,
    RESP_EXOKAY = 2'b01,
    RESP_SLVERR = 2'b10,
    RESP_DECERR = 2'b11
  } resp_type_e;

  // Address Decode Rule (half-open interval: start_addr <= addr < end_addr)
  typedef struct packed {
    int unsigned idx;
    logic [63:0] start_addr;
    logic [63:0] end_addr;
  } addr_rule_t;

endpackage
