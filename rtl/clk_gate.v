// A clock gate that cannot glitch. The enable is taken while the clock is low, so the
// gated clock starts and stops away from the clock's edges: it passes the rising edges of
// clk for which the enable was high at the falling edge before, and no other. The enable
// must therefore come from flip-flops on clk, which change just after a rising edge,
// through logic that settles within half a period: a timing condition, which static
// timing has to check (verification/records/adc-gate-timing-4.md).
//
// The strobe needs more than the latched enable. en_latched changes a clock-to-output
// delay after the falling edge, where ~clk has already risen, so ~clk & en_latched would
// make a short pulse after the last cycle that the gate passes. en is taken too: it is
// stable through the low half, by the same condition, and is already low in that cycle.
//
// Every gated clock of this design is made here, and each instance is named, so that the
// timing constraints can find the clock it makes (#33). The one exception is the
// handover of the program memory clock (sram_port.v, DR-0007, proposed), whose two
// gates must also be forced shut while their clock is stopped high (gate_latch.v).
`default_nettype none

module clk_gate (
    input  wire clk,
    input  wire en,
    output wire gated,   // clk in the cycles the enable picked
    output wire strobe   // the other half of those cycles: high from the falling edge
);
    reg en_latched;
    always @(negedge clk) en_latched <= en;
    assign gated  = clk & en_latched;
    assign strobe = ~clk & en & en_latched;
endmodule

`default_nettype wire
