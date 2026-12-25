// The supply monitor's control and flag: VLMCSR. The thresholds are analog and come from
// outside: one input per level.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: the monitor is on pp. 38 and 43-44.
`default_nettype none

module vlm (
    input  wire        clk,          // the system clock
    input  wire        rst_n,        // active low, changes only after a clk edge

    // The analog monitor (O5): bit n is high when the supply is below level n + 1.
    // It has to run with the system clock stopped: level 1 is a reset.
    input  wire [2:0]  vlm_trip,

    output wire        irq,          // 9: VLMF and VLMIE are both set
    output wire        vlm_reset,    // level 1, with the monitor on: a reset, made without a clock

    // Peripheral bus, described in README.md. Only VLMCSR answers.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata
);
    localparam [5:0] VLMCSR = 6'h34;                     // DS p. 157

    // 7 VLMF, 6 VLMIE, 2:0 VLM (DS p. 43)
    reg       vlmie, vlmf;
    reg [2:0] level;

    // VLM (Table 9-4, DS p. 44): 0 off, 1 and 2 the two settings of level 1, which reset
    // and set no flag; 3 level 2 and 4 level 3, which set the flag. 5 to 7 are not allowed,
    // and do nothing here. One analog output serves both settings of level 1 (K13).
    wire reset_level = level == 3'd1 || level == 3'd2;
    wire below       = level == 3'd3 && vlm_trip[1] || level == 3'd4 && vlm_trip[2];

    // VLMF follows the monitor one clock behind. A 0 written to it clears it (p. 38):
    // with the supply low it is set again in the next clock.
    always @(posedge clk)
        if (!rst_n) begin
            vlmie <= 1'b0;
            vlmf  <= 1'b0;
            level <= 3'd0;
        end else begin
            if (|io_wmask && io_addr == VLMCSR) begin
                vlmie <= io_wdata[6];
                level <= io_wdata[2:0];
                if (io_wmask[7] && !io_wdata[7]) vlmf <= 1'b0;
            end else
                vlmf <= below;
        end

    assign irq       = vlmie & vlmf;
    assign vlm_reset = reset_level && vlm_trip[0];
    assign io_rdata  = {vlmf, vlmie, 3'b000, level};
endmodule

`default_nettype wire
