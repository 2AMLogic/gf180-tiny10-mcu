// The 16 working registers, R16 to R31 (DS40002060A p. 18).
//
// Reads are combinational and a write lands at the end of the clock, so the
// next instruction sees it. There is no reset, because the data sheet gives
// these registers no reset value.
//
// The last six registers are also the 16-bit pointers X, Y and Z, low byte
// first. A pointer has its own ports, so that a store with post-increment can
// read a pointer and another register and move the pointer in one clock.
`default_nettype none

module regfile (
    input  wire        clk,
    input  wire [3:0]  rd_num,       // 0 is R16
    output wire [7:0]  rd,
    input  wire [3:0]  rr_num,
    output wire [7:0]  rr,
    input  wire        write,        // to rd_num
    input  wire [7:0]  result,

    input  wire [1:0]  pointer_code, // bits 3:2 of a load or store: 3 is X, 2 is Y, 0 is Z
    output wire [15:0] pointer,
    output wire [8:0]  z,            // the low bits of Z, for IJMP and ICALL
    input  wire        pointer_write,
    input  wire [15:0] pointer_next
);
    reg [7:0] regs [0:15];

    assign rd = regs[rd_num];
    assign rr = regs[rr_num];

    // R26 and R27, R28 and R29, or R30 and R31
    wire [2:0] pair = pointer_code == 2'd3 ? 3'd5 : pointer_code == 2'd2 ? 3'd6 : 3'd7;
    assign pointer = {regs[{pair, 1'b1}], regs[{pair, 1'b0}]};
    assign z       = {regs[15][0], regs[14]};

    // If both write one register, `result` stays: see "Readings" in README.md.
    always @(posedge clk) begin
        if (pointer_write) begin
            regs[{pair, 1'b0}] <= pointer_next[7:0];
            regs[{pair, 1'b1}] <= pointer_next[15:8];
        end
        if (write) regs[rd_num] <= result;
    end
endmodule

`default_nettype wire
