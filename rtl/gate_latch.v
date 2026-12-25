// The latch of one gate of the program memory clock handover (sram_port.v, DR-0007,
// proposed): open while its own clock is low, and forced shut at once by `shut`,
// also while that clock is high. A clock-gating cell (icgtp) has no such input.
//
// Synthesis does not take this description. flow/gate_latch_latrnq.v replaces it
// with one library latch, gf180mcu_fd_sc_mcu9t5v0__latrnq_1.
`default_nettype none

module gate_latch (
    input  wire clk,
    input  wire shut,   // close now
    input  wire d,      // taken while clk is low
    output reg  q
);
    always @*
        if (shut)      q = 1'b0;
        else if (!clk) q = d;
endmodule

`default_nettype wire
