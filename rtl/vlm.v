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

    // 7 VLM, 6:5 VLM, 3 VLMIE, 2 VLMF
    reg       vlm_en, vlmie, vlmf;
    reg [1:0] level;

    wire below = vlm_trip[level];

    // VLMF follows the monitor one clock behind while the monitor is on. A 0 written to
    // it clears it (p. 38): with the supply low it is set again in the next clock.
    always @(posedge clk)
        if (!rst_n) begin
            vlm_en <= 1'b0;
            vlmie  <= 1'b0;
            vlmf   <= 1'b0;
            level  <= 2'd0;
        end else begin
            if (|io_wmask && io_addr == VLMCSR) begin
                vlm_en <= io_wdata[7];
                vlmie  <= io_wdata[3];
                level  <= io_wdata[6:5];
                if (io_wmask[2] && !io_wdata[2]) vlmf <= 1'b0;
            end else if (!vlm_en || !below) vlmf <= 1'b0;
            else                             vlmf <= 1'b1;
        end

    assign irq       = vlmie & vlmf;
    assign vlm_reset = vlm_en && level == 2'd0 && vlm_trip[0];
    assign io_rdata  = {vlm_en, level, 1'b0, vlmie, vlmf, 2'b00};
endmodule

`default_nettype wire
