// The core of rtl/ beside the program SRAM, for run-core.sh. Not a chip top:
// there is no programming port, so the SRAM is only ever read.
`default_nettype none

module core_sram (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  io_rdata,
    input  wire [10:1] irq,
    input  wire        stall,
    output wire [5:0]  io_addr,
    output wire        io_read,
    output wire [7:0]  io_wmask,
    output wire [7:0]  io_wdata,
    output wire [10:1] irq_ack,
    output wire        trace_valid,
    output wire [8:0]  trace_pc,
    output wire        sleep,
    output wire        wdr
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
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(irq), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(stall), .sleep(sleep), .wdr(wdr)
    );
endmodule

`default_nettype wire
