// The core on the behavioral program store, with a test register at every
// address of the peripheral bus.
`default_nettype none

module tb_core (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:1]  irq,
    output wire [10:1]  irq_ack,
    output wire [255:0] ram,         // data RAM, 0x0040 in bits 7:0
    output wire [487:0] io           // the test registers, I/O address 0 in bits 7:0
);
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;
    wire [7:0]  io_rdata, io_wdata;

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(irq), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc)
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );

    test_port u_port (
        .clk(clk), .addr(io_addr), .read(io_read), .rdata(io_rdata),
        .wmask(io_wmask), .wdata(io_wdata)
    );

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : g_ram
            assign ram[8*i +: 8] = u_core.u_data.u_ram.mem[i];
        end
        for (i = 0; i < 61; i = i + 1) begin : g_io
            assign io[8*i +: 8] = u_port.mem[i];
        end
    endgenerate
endmodule

// A byte at each I/O address from 0x00 to 0x3C. The one at FLAGS holds flags that
// are cleared by writing 1, like the interrupt flags (DS40002060A p. 26).
module test_port (
    input  wire       clk,
    input  wire [5:0] addr,
    input  wire       read,
    output wire [7:0] rdata,
    input  wire [7:0] wmask,
    input  wire [7:0] wdata
);
    localparam [5:0] FLAGS = 6'h14;

    reg [7:0] mem [0:60];

    // Unknown unless the core says that it reads, so a missing strobe shows.
    assign rdata = read ? mem[addr] : 8'bx;

    always @(posedge clk)
        if (|wmask)
            mem[addr] <= addr == FLAGS ? mem[addr] & ~(wmask & wdata)
                                       : (mem[addr] & ~wmask) | (wmask & wdata);
endmodule

`default_nettype wire
