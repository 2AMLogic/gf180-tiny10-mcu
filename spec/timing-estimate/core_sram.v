// The core of rtl/ beside the program SRAM, for run-core.sh. Not a chip top:
// there is no programming port, so the SRAM is only ever read.
`default_nettype none

module core_sram (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  io_rdata,
    input  wire [10:1] irq,
    input  wire        stall,
    // Stands for the loader of the configuration and calibration bytes
    input  wire [3:0]  nv_strobe,    // write and erase of each
    input  wire [7:0]  nv_data,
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
    wire [9:0]  nvm_addr;
    wire [7:0]  nvm_rdata;

    sram_256x32 program_memory (
        .CLK(clk), .CEN(cen), .GWEN(1'b1), .A(addr),
        .WEN(32'hffffffff), .D(32'd0), .Q(q)
    );

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(cen), .prog_addr(addr), .prog_q(q),
        .nvm_addr(nvm_addr), .nvm_rdata(nvm_rdata),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(irq), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(stall), .sleep(sleep), .wdr(wdr)
    );

    // The registers that the core reads at 0x3F00 to 0x3FC3, so that the path
    // from nvm_addr to nvm_rdata is timed through the logic that is built. Their
    // loader is not here: it is the two ports above, on the core's clock.
    // The power-on reset is not here either: por_n is tied off, so that the report
    // has no asynchronous path group.
    nvm_regs u_nvm (
        .por_n(1'b1), .ld_clk(clk),
        .cfg_write(nv_strobe[0]), .cfg_data(nv_data), .cfg_erase(nv_strobe[1]),
        .cal_write(nv_strobe[2]), .cal_data(nv_data), .cal_erase(nv_strobe[3]),
        .cfg_byte(), .calibration(), .cal_valid(),
        .core_addr(nvm_addr), .core_byte(nvm_rdata),
        .ld_addr(10'd0), .ld_byte()
    );
endmodule

`default_nettype wire
