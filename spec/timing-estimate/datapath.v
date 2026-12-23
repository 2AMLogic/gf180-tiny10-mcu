// A stand-in for the longest one-clock paths of the CPU core, for a timing
// estimate only. It is not the core and does not run programs. The core is in
// rtl/. Program SRAM -> decode -> register read -> ALU or data memory ->
// register write, flags and the next SRAM address.
module datapath (
    input         clk, rst_n,
    input  [7:0]  pin_in,
    output [7:0]  pin_out
);
  reg [8:0] pc;
  reg       half, run;
  reg [7:0] r [0:15];   // R16 to R31
  reg [7:0] m [0:31];   // data memory
  reg [7:0] io [0:31];  // I/O registers
  reg [7:0] sreg;
  wire [31:0] q;
  wire [8:0]  next_pc;
  wire [15:0] i = half ? q[31:16] : q[15:0];

  wire        imm = i[14] | (i[15:12] == 4'h3);
  wire [7:0]  a   = r[i[7:4]];
  wire [7:0]  b   = imm ? {i[11:8], i[3:0]} : r[i[3:0]];
  wire        sub = i[11] ^ i[13];
  wire        cin = i[12] & sreg[0];
  wire [8:0]  s   = {1'b0, a} + {1'b0, b ^ {8{sub}}} + (cin ^ sub);

  wire        load   = i[15:12] == 4'h9;
  wire        direct = i[15:11] == 5'b10100;
  wire [15:0] ptr = i[3] ? {r[13], r[12]} : i[2] ? {r[15], r[14]} : {r[11], r[10]};
  wire [15:0] ea  = (direct ? {9'h0, i[10:8], i[3:0]} : ptr) - (load & i[1]);
  wire [7:0]  mem = ea[6] ? m[ea[4:0]] : (ea[5:0] == 0) ? pin_in : io[ea[4:0]];
  wire        prog = load & ea[14];

  reg  [7:0] y;
  always @* case (1'b1)
    load | direct:     y = mem;
    i[15:14] == 2'b00: y = s[7:0];
    i[13:12] == 2'b00: y = a & b;
    i[13:12] == 2'b01: y = a | b;
    i[13:12] == 2'b10: y = a ^ b;
    default:           y = {cin, a[7:1]};
  endcase

  wire branch = i[15:12] == 4'hf & (sreg[i[2:0]] ^ i[10]);
  wire jump   = i[15:12] == 4'hc;
  assign next_pc = pc + 9'd1 + (jump ? i[8:0] : branch ? {{2{i[9]}}, i[9:3]} : 9'd0);
  assign pin_out = io[31];

  sram_256x32 program_memory (
      .CLK(clk), .CEN(~run), .GWEN(1'b1), .WEN(32'hffffffff), .D(32'h0),
      .A(prog ? ea[9:2] : next_pc[8:1]), .Q(q));

  integer k;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      pc <= 0; half <= 0; run <= 0; sreg <= 0;
      for (k = 0; k < 16; k = k + 1) r[k] <= 0;
      for (k = 0; k < 32; k = k + 1) io[k] <= 0;
    end else begin
      run <= 1; pc <= next_pc; half <= prog ? ea[1] : next_pc[0];
      r[i[7:4]] <= y;
      sreg <= {sreg[7:4], s[7] ^ s[8], y[7], y == 0, s[8]};
      if (i[15:11] == 5'b10111) io[i[4:0]] <= a;
    end
  always @(posedge clk) if (i[9] & run) m[ea[4:0]] <= a;
endmodule
