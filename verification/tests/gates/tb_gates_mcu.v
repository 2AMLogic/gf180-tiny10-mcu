// As tests/ports/tb_mcu.v, with a gate netlist of core_sram in place of the core of rtl/
// and its program store. The port logic and the timer stay rtl/: they are not in the
// netlist. tb_gates.v has the store, and tests/core/tb_core.v the test register.
`default_nettype none

module tb_gates_mcu (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:7]  irq,          // the vectors that have no logic of their own here
    output wire [10:1]  irq_ack,
    input  wire [3:0]   ext,          // what the outside drives onto the pins
    input  wire [3:0]   ext_oe,
    output wire [3:0]   pin           // the levels on the pins
);
    `include "mcu_wiring.vh"

    core_sram u_gates (
        .clk(clk), .rst_n(rst_n), .io_rdata(io_rdata), .irq(request), .io_read(io_read),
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
endmodule

`default_nettype wire
