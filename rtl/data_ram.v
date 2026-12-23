// The 32 bytes of data memory, data addresses 0x0040 to 0x005F (DS40002060A p. 25).
//
// Flip-flops, because a load takes one clock (p. 160): the byte has to come back
// in the clock that gives its address. There is no reset, because the data sheet
// gives the memory no reset value.
`default_nettype none

module data_ram (
    input  wire       clk,
    input  wire [4:0] addr,
    output wire [7:0] rdata,         // the byte at addr, in the same clock
    input  wire       write,         // at the end of the clock
    input  wire [7:0] wdata
);
    reg [7:0] mem [0:31];

    assign rdata = mem[addr];

    always @(posedge clk)
        if (write) mem[addr] <= wdata;
endmodule

`default_nettype wire
