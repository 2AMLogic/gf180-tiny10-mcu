// The CPU core. So far it fetches in sequence and executes NOP and the
// register, ALU and status-bit instructions of alu.v, one per clock.
`default_nettype none

module core (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Program memory: 256 x 32, one synchronous port, read only
    output wire        prog_cen,     // active low
    output wire [7:0]  prog_addr,
    input  wire [31:0] prog_q,

    // For testbenches: the instruction at trace_pc completes in this clock
    output wire        trace_valid,
    output wire [8:0]  trace_pc
);
    localparam [15:0] NOP = 16'h0000;

    wire        instr_valid;
    wire [15:0] instr;

    // No instruction reads program bytes yet, so that port is idle.
    core_fetch u_fetch (
        .clk(clk), .rst_n(rst_n),
        .mem_cen(prog_cen), .mem_addr(prog_addr), .mem_q(prog_q),
        .instr_valid(instr_valid), .instr_pc(trace_pc), .instr(instr),
        .byte_req(1'b0), .byte_addr(10'd0), .byte_valid(), .byte_data()
    );

    reg  [7:0] sreg;                 // I T H S V N Z C (DS40002060A p. 22)
    wire [7:0] sreg_next;
    wire [7:0] rd, rr, result;
    wire       alu_known, alu_write;

    // Any other encoding is fetched and passed over without being reported.
    assign trace_valid = instr_valid && (alu_known || instr == NOP);

    // The top bit of a register number, instr[8] or instr[9], is ignored:
    // see "Readings of the data sheet" in README.md.
    regfile u_regs (
        .clk(clk),
        .rd_num(instr[7:4]), .rd(rd),
        .rr_num(instr[3:0]), .rr(rr),
        .write(instr_valid && alu_write), .result(result)
    );

    alu u_alu (
        .instr(instr), .rd(rd), .rr(rr), .sreg(sreg),
        .known(alu_known), .write(alu_write), .result(result), .sreg_next(sreg_next)
    );

    always @(posedge clk)
        if (!rst_n)                        sreg <= 8'd0;
        else if (instr_valid && alu_known) sreg <= sreg_next;
endmodule

`default_nettype wire
