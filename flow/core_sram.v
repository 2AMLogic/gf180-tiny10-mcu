// The top of the first layout (issue #29): the core of rtl/ beside the program
// SRAM, wired as spec/timing-estimate/core_sram.v wires it for the timing
// estimate. Not a chip top: there is no programming port yet, so the SRAM is
// only ever read and its write inputs are tied off. The core's trace_valid and
// trace_pc stay ports of this top, so the layout holds all of the core.
//
// The outputs are single wires, not buses. When OpenROAD's resizer buffers an
// output net it renames the net that keeps the port, and klt place-and-route
// then checks the as-built Verilog against the DEF for that port. For one bit
// of a bus it cannot follow the assign that OpenROAD writes, and the route ends
// with `verilog_port_bindings` and no GDS (klayout-tools#10885). The inputs
// keep their buses: a buffer behind an input port leaves the port on the net
// it was given, so its name does not change.
//
// Every input of the core is connected (#94). An input left out of the instance
// is a wire that nothing drives: synthesis and place and route take it without a
// word, LVS matches, and the netlist reads it as unknown, so the programs fail
// on gates. This block has no sysctrl.v and no NVM bytes: nothing holds the
// core after a wake, and the lock, configuration, calibration and signature
// bytes are unprogrammed, which reads 0xFF (nvm_regs.v).
`default_nettype none

module core_sram (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  io_rdata,
    input  wire [10:1] irq,
    output wire        io_addr_0,
    output wire        io_addr_1,
    output wire        io_addr_2,
    output wire        io_addr_3,
    output wire        io_addr_4,
    output wire        io_addr_5,
    output wire        io_read,
    output wire        io_wmask_0,
    output wire        io_wmask_1,
    output wire        io_wmask_2,
    output wire        io_wmask_3,
    output wire        io_wmask_4,
    output wire        io_wmask_5,
    output wire        io_wmask_6,
    output wire        io_wmask_7,
    output wire        io_wdata_0,
    output wire        io_wdata_1,
    output wire        io_wdata_2,
    output wire        io_wdata_3,
    output wire        io_wdata_4,
    output wire        io_wdata_5,
    output wire        io_wdata_6,
    output wire        io_wdata_7,
    output wire        irq_ack_1,
    output wire        irq_ack_2,
    output wire        irq_ack_3,
    output wire        irq_ack_4,
    output wire        irq_ack_5,
    output wire        irq_ack_6,
    output wire        irq_ack_7,
    output wire        irq_ack_8,
    output wire        irq_ack_9,
    output wire        irq_ack_10,
    output wire        trace_valid,
    output wire        trace_pc_0,
    output wire        trace_pc_1,
    output wire        trace_pc_2,
    output wire        trace_pc_3,
    output wire        trace_pc_4,
    output wire        trace_pc_5,
    output wire        trace_pc_6,
    output wire        trace_pc_7,
    output wire        trace_pc_8
);
    wire        cen;
    wire [7:0]  addr;
    wire [31:0] q;

    sram_256x32 program_memory (
        .CLK(clk), .CEN(cen), .GWEN(1'b1), .A(addr),
        .WEN(32'hffffffff), .D(32'd0), .Q(q)
    );

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(cen), .prog_addr(addr), .prog_q(q),
        .nvm_addr(), .nvm_rdata(8'hFF),
        .io_addr({io_addr_5, io_addr_4, io_addr_3, io_addr_2, io_addr_1, io_addr_0}),
        .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask({io_wmask_7, io_wmask_6, io_wmask_5, io_wmask_4, io_wmask_3, io_wmask_2, io_wmask_1, io_wmask_0}),
        .io_wdata({io_wdata_7, io_wdata_6, io_wdata_5, io_wdata_4, io_wdata_3, io_wdata_2, io_wdata_1, io_wdata_0}),
        .irq(irq),
        .irq_ack({irq_ack_10, irq_ack_9, irq_ack_8, irq_ack_7, irq_ack_6, irq_ack_5, irq_ack_4, irq_ack_3, irq_ack_2, irq_ack_1}),
        .trace_valid(trace_valid),
        .trace_pc({trace_pc_8, trace_pc_7, trace_pc_6, trace_pc_5, trace_pc_4, trace_pc_3, trace_pc_2, trace_pc_1, trace_pc_0}),
        .stall(1'b0),
        .sleep(), .wdr()
    );
endmodule

`default_nettype wire
