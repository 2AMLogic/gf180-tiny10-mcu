// The stand-in for rtl/gate_latch.v at synthesis: the same module name and ports,
// one latch of the library. E is high while the latch is open and RN is low to
// clear it, so both controls are inverted.
`default_nettype none

module gate_latch (
    input  wire clk,
    input  wire shut,
    input  wire d,
    output wire q
);
    gf180mcu_fd_sc_mcu9t5v0__latrnq_1 u_latch (.E(~clk), .RN(~shut), .D(d), .Q(q));
endmodule

`default_nettype wire
