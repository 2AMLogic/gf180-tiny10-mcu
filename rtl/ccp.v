// Configuration change protection: the CCP register. A write of the signature opens the
// protected registers, CLKMSR, CLKPSR and WDTCSR, for four clocks, and the core takes no
// interrupt meanwhile.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: CCP is on p. 21.
`default_nettype none

module ccp (
    input  wire        clk,          // the system clock
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only CCP answers.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // 0x01: bit 0 reads 1 and nothing else is there
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    output wire        ccp_ok,       // a write to a protected register is taken in this clock
    output wire        ccp_block     // the core is to take no interrupt in this clock
);
    localparam [5:0] CCP = 6'h3C;            // DS p. 157
    localparam [7:0] SIGNATURE = 8'hD8;      // DS p. 21
    localparam [2:0] WINDOW = 3'd4;          // clocks, DS p. 21

    // The window is the four clocks after the clock of the write. A write of the
    // signature inside it opens it again.
    reg [2:0] left;
    always @(posedge clk)
        if (!rst_n)                                              left <= 3'd0;
        else if (io_addr == CCP && io_wmask == 8'hFF && io_wdata == SIGNATURE)
                                                                 left <= WINDOW;
        else if (left != 3'd0)                                   left <= left - 3'd1;

    assign ccp_ok    = left != 3'd0;
    assign ccp_block = left != 3'd0;
    assign io_rdata  = 8'h01;
endmodule

`default_nettype wire
