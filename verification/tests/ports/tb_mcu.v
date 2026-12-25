// The core with the port logic and the timer on the behavioral program store. Each answers its
// own I/O addresses (DS40002060A p. 157): the port 0x00 to 0x03, 0x0C and 0x10 to 0x15, the
// timer 0x22 to 0x2F. A test register sits at every other one. test_port is in tests/core/tb_core.v.
`default_nettype none

module tb_mcu (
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
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;
    wire [9:0]  nvm_addr;
    wire [7:0]  nvm_rdata;

    `include "mcu_wiring.vh"

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .nvm_addr(nvm_addr), .nvm_rdata(nvm_rdata),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(request), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(1'b0), .sleep(), .wdr()
    );

    // No programming port here: the lock, configuration, calibration and
    // signature bytes are the registers of nvm_regs.v, cleared by rst_n.
    nvm_regs u_nvm (
        .por_n(rst_n), .ld_clk(clk),
        .cfg_write(1'b0), .cfg_data(8'hFF), .cfg_erase(1'b0),
        .cal_write(1'b0), .cal_data(8'hFF), .cal_erase(1'b0),
        .cfg_byte(), .calibration(), .cal_valid(),
        .core_addr(nvm_addr), .core_byte(nvm_rdata),
        .ld_addr(10'd0), .ld_byte()
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );
endmodule

`default_nettype wire
