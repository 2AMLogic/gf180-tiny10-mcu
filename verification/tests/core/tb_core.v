// The core on the behavioral program store.
`default_nettype none

module tb_core (
    input  wire       clk,
    input  wire       rst_n,
    output wire       trace_valid,
    output wire [8:0] trace_pc
);
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .trace_valid(trace_valid), .trace_pc(trace_pc)
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );
endmodule

`default_nettype wire
