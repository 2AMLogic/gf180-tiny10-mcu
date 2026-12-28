// A gate netlist of core_sram (flow/core_sram.v) with its one-bit ports on the interface
// of tests/core/tb_core.v, and the behavioral program store in place of the SRAM macro.
// The netlist has no other port than these. A test register sits at every I/O address.
`default_nettype none

module tb_gates (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:1]  irq,
    output wire [10:1]  irq_ack
);
    wire [7:0] io_rdata, io_wdata;

    core_sram u_gates (
        .clk(clk), .rst_n(rst_n), .io_rdata(io_rdata), .irq(irq), .io_read(io_read),
        .trace_valid(trace_valid),
        `include "core_sram_ports.vh"
    );

    test_port u_port (
        .clk(clk), .addr(io_addr), .read(io_read), .rdata(io_rdata),
        .wmask(io_wmask), .wdata(io_wdata)
    );
endmodule

// The SRAM macro's name, which the netlist instantiates, on the behavioral store.
module sram_256x32 (
    input  wire        CLK,
    input  wire        CEN,
    input  wire        GWEN,
    input  wire [31:0] WEN,
    input  wire [7:0]  A,
    input  wire [31:0] D,
    output wire [31:0] Q
);
    prog_sram u_store (.CLK(CLK), .CEN(CEN), .GWEN(GWEN), .WEN(WEN), .A(A), .D(D), .Q(Q));
endmodule

`default_nettype wire
