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
        .io_addr_0(io_addr[0]),
        .io_addr_1(io_addr[1]),
        .io_addr_2(io_addr[2]),
        .io_addr_3(io_addr[3]),
        .io_addr_4(io_addr[4]),
        .io_addr_5(io_addr[5]),
        .io_wmask_0(io_wmask[0]),
        .io_wmask_1(io_wmask[1]),
        .io_wmask_2(io_wmask[2]),
        .io_wmask_3(io_wmask[3]),
        .io_wmask_4(io_wmask[4]),
        .io_wmask_5(io_wmask[5]),
        .io_wmask_6(io_wmask[6]),
        .io_wmask_7(io_wmask[7]),
        .io_wdata_0(io_wdata[0]),
        .io_wdata_1(io_wdata[1]),
        .io_wdata_2(io_wdata[2]),
        .io_wdata_3(io_wdata[3]),
        .io_wdata_4(io_wdata[4]),
        .io_wdata_5(io_wdata[5]),
        .io_wdata_6(io_wdata[6]),
        .io_wdata_7(io_wdata[7]),
        .irq_ack_1(irq_ack[1]),
        .irq_ack_2(irq_ack[2]),
        .irq_ack_3(irq_ack[3]),
        .irq_ack_4(irq_ack[4]),
        .irq_ack_5(irq_ack[5]),
        .irq_ack_6(irq_ack[6]),
        .irq_ack_7(irq_ack[7]),
        .irq_ack_8(irq_ack[8]),
        .irq_ack_9(irq_ack[9]),
        .irq_ack_10(irq_ack[10]),
        .trace_pc_0(trace_pc[0]),
        .trace_pc_1(trace_pc[1]),
        .trace_pc_2(trace_pc[2]),
        .trace_pc_3(trace_pc[3]),
        .trace_pc_4(trace_pc[4]),
        .trace_pc_5(trace_pc[5]),
        .trace_pc_6(trace_pc[6]),
        .trace_pc_7(trace_pc[7]),
        .trace_pc_8(trace_pc[8])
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
