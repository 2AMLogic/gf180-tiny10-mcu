// Behavioral 1 KB program store for simulation. Never synthesized.
//
// The pins follow the gf180-sram macro, so that the macro can replace it:
// spec/macro-interface-decision.md in 2AMLogic/gf180-sram at dbb89b0.
//   - One port. CEN, GWEN and WEN are active low; WEN has one bit per data bit.
//   - A read samples A on a rising CLK edge. Q is valid after that edge and
//     holds through writes and idle clocks until the next read.
//   - Q is unknown before the first read.
//   - The port does nothing until a rising edge has seen CEN high, which the
//     record asks of the user during reset.
//
// Program byte n is byte lane n % 4 of word n / 4, lane 0 being bits 7:0.
// A bench loads the image into `mem` directly.
`default_nettype none

module prog_sram (
    input  wire        CLK,
    input  wire        CEN,
    input  wire        GWEN,
    input  wire [31:0] WEN,
    input  wire [7:0]  A,
    input  wire [31:0] D,
    output reg  [31:0] Q
);
    reg [31:0] mem [0:255];
    reg        ready = 1'b0;

    always @(posedge CLK)
        if (CEN === 1'b1)
            ready <= 1'b1;
        else if (CEN !== 1'b0)
            Q <= 32'bx;  // unknown enable, so an unknown read
        else if (ready) begin
            if (GWEN) Q <= mem[A];
            else      mem[A] <= (mem[A] & WEN) | (D & ~WEN);
        end
endmodule

`default_nettype wire
