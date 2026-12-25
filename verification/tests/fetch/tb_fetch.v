// core_fetch on the behavioral program store.
`default_nettype none

module tb_fetch (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        hold,
    input  wire        jump,
    input  wire [8:0]  target,
    input  wire        byte_req,
    input  wire [9:0]  byte_addr,
    input  wire        byte_nvm,     // the byte is in the lock, configuration, calibration or signature registers
    input  wire [7:0]  nvm_rdata,
    output wire        byte_valid,
    output wire [7:0]  byte_data,
    output wire        instr_valid,
    output wire [8:0]  instr_pc,
    output wire [15:0] instr,
    output wire [2:0]  waited,
    output wire [8:0]  fetch_pc,
    output wire        mem_cen
);
    wire [7:0]  mem_addr;
    wire [31:0] mem_q;

    core_fetch u_fetch (
        .clk(clk), .rst_n(rst_n),
        .mem_cen(mem_cen), .mem_addr(mem_addr), .mem_q(mem_q),
        .instr_valid(instr_valid), .instr_pc(instr_pc), .instr(instr),
        .hold(hold), .stall(1'b0), .waited(waited),
        .fetch_pc(fetch_pc), .jump(jump), .target(target),
        .byte_req(byte_req), .byte_nvm(byte_nvm), .byte_addr(byte_addr),
        .nvm_rdata(nvm_rdata),
        .byte_valid(byte_valid), .byte_data(byte_data)
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(mem_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(mem_addr), .D(32'h0), .Q(mem_q)
    );
endmodule

`default_nettype wire
