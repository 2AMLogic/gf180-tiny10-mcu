// The core and the port logic on the behavioral program store. The port logic answers
// its eleven I/O addresses (DS40002060A p. 157); a test register sits at every other one.
// test_port is in tests/core/tb_core.v.
`default_nettype none

module tb_mcu (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:1]  irq,          // the vectors that have no logic of their own here
    output wire [10:1]  irq_ack,
    input  wire [3:0]   ext,          // what the outside drives onto the pins
    input  wire [3:0]   ext_oe,
    output wire [3:0]   pin           // the levels on the pins
);
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;
    wire [7:0]  io_rdata, io_wdata, port_rdata, test_rdata;
    wire [2:1]  port_irq;
    wire [3:0]  pb_out, pb_oe, pb_pue;
    wire [10:1] request = {irq[10:3], port_irq[2:1]};

    // 0x00 to 0x03, 0x0C and 0x10 to 0x15
    wire to_port = io_addr <= 6'h03 || io_addr == 6'h0C
                || (io_addr >= 6'h10 && io_addr <= 6'h15);

    assign io_rdata = to_port ? port_rdata : test_rdata;

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(request), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc)
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );

    port_b u_port_b (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_wmask(to_port ? io_wmask : 8'h00), .io_wdata(io_wdata),
        .io_rdata(port_rdata),
        .irq(port_irq), .irq_ack(irq_ack[2:1]),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue), .pb_in(pin)
    );

    pin_model u_pins (
        .out(pb_out), .oe(pb_oe), .pue(pb_pue),
        .ext(ext), .ext_oe(ext_oe), .pin(pin)
    );

    test_port u_port (
        .clk(clk), .addr(io_addr), .read(io_read && !to_port), .rdata(test_rdata),
        .wmask(to_port ? 8'h00 : io_wmask), .wdata(io_wdata)
    );
endmodule

`default_nettype wire
