// Four pins of the behavioural kind, between the port logic and a testbench.
//
// A pin carries the value the port drives while its output enable is high. Otherwise
// it carries what the outside drives, and, when nothing does, the pull-up, or 0. An
// outside driver wins over the pull-up, as it would over a resistor: DS40002060A
// p. 52 calls that "sources current if pulled low externally".
`default_nettype none

module pin_model (
    input  wire [3:0] out,         // from the port logic: what to drive
    input  wire [3:0] oe,          // and whether to drive it
    input  wire [3:0] pue,         // the pull-up enable
    input  wire [3:0] ext,         // from the outside: what it drives
    input  wire [3:0] ext_oe,      // and on which pins
    output wire [3:0] pin          // what the port logic reads
);
    genvar n;
    generate
        for (n = 0; n < 4; n = n + 1) begin : g_pin
            assign pin[n] = oe[n] ? out[n] : ext_oe[n] ? ext[n] : pue[n];
        end
    endgenerate
endmodule

`default_nettype wire
