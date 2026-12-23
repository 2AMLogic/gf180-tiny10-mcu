// The 16 working registers, R16 to R31 (DS40002060A p. 18).
//
// Reads are combinational and a write lands at the end of the clock, so the
// next instruction sees it. There is no reset, because the data sheet gives
// these registers no reset value.
`default_nettype none

module regfile (
    input  wire       clk,
    input  wire [3:0] rd_num,        // 0 is R16
    output wire [7:0] rd,
    input  wire [3:0] rr_num,
    output wire [7:0] rr,
    input  wire       write,         // to rd_num
    input  wire [7:0] result
);
    reg [7:0] regs [0:15];

    assign rd = regs[rd_num];
    assign rr = regs[rr_num];

    always @(posedge clk)
        if (write) regs[rd_num] <= result;
endmodule

`default_nettype wire
