// Stand-in for the core in verification/tests/core, so that the cocotb and
// Icarus path of verification/Makefile runs before rtl/ has a core. It has
// the ports the core bench will drive and does nothing with them.
module core_stub (
    input  wire clk_i,
    input  wire rst_ni
);
endmodule
