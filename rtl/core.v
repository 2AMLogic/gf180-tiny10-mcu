// The CPU core. So far it fetches in sequence and executes NOP, the register,
// ALU and status-bit instructions of alu.v, and the loads, stores, stack
// transfers and I/O instructions of data_access.v.
`default_nettype none

module core (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Program memory: 256 x 32, one synchronous port, read only
    output wire        prog_cen,     // active low
    output wire [7:0]  prog_addr,
    input  wire [31:0] prog_q,

    // Peripheral bus: I/O addresses 0x00 to 0x3C. See README.md.
    output wire [5:0]  io_addr,
    output wire        io_read,      // the core uses io_rdata in this clock
    input  wire [7:0]  io_rdata,
    output wire [7:0]  io_wmask,     // bits to write at the end of this clock
    output wire [7:0]  io_wdata,

    // For testbenches: the instruction at trace_pc completes in this clock
    output wire        trace_valid,
    output wire [8:0]  trace_pc
);
    localparam [15:0] NOP = 16'h0000;

    wire        instr_valid;
    wire [15:0] instr;
    wire        hold;
    wire        byte_req, byte_valid;
    wire [9:0]  byte_addr;
    wire [7:0]  byte_data;

    core_fetch u_fetch (
        .clk(clk), .rst_n(rst_n),
        .mem_cen(prog_cen), .mem_addr(prog_addr), .mem_q(prog_q),
        .instr_valid(instr_valid), .instr_pc(trace_pc), .instr(instr), .hold(hold),
        .byte_req(byte_req), .byte_addr(byte_addr),
        .byte_valid(byte_valid), .byte_data(byte_data)
    );

    reg  [7:0]  sreg;                // I T H S V N Z C (DS40002060A p. 22)
    wire [7:0]  sreg_next;
    wire        sreg_write;
    wire [7:0]  rd, rr, alu_result;
    wire        alu_known, alu_write;
    wire        data_done;
    wire [15:0] pointer, pointer_next;
    wire        pointer_write;
    wire        load;
    wire [3:0]  load_num;
    wire [7:0]  load_data;

    // Any other encoding is fetched and passed over without being reported.
    assign trace_valid = (instr_valid && (alu_known || instr == NOP)) || data_done;

    // The top bit of a register number, instr[8] or instr[9], is ignored:
    // see "Readings of the data sheet" in README.md. load_num is instr[7:4],
    // except when a program byte arrives and that instruction is gone.
    regfile u_regs (
        .clk(clk),
        .rd_num(load_num), .rd(rd),
        .rr_num(instr[3:0]), .rr(rr),
        .write((instr_valid && alu_write) || load),
        .result(load ? load_data : alu_result),
        .pointer_code(instr[3:2]), .pointer(pointer),
        .pointer_write(pointer_write), .pointer_next(pointer_next)
    );

    alu u_alu (
        .instr(instr), .rd(rd), .rr(rr), .sreg(sreg),
        .known(alu_known), .write(alu_write), .result(alu_result), .sreg_next(sreg_next)
    );

    // A store names its register where an ALU instruction names its destination.
    data_access u_data (
        .clk(clk), .rst_n(rst_n),
        .instr_valid(instr_valid), .instr(instr),
        .hold(hold), .done(data_done),
        .rr(rd), .pointer(pointer),
        .pointer_write(pointer_write), .pointer_next(pointer_next),
        .load(load), .load_num(load_num), .load_data(load_data),
        .sreg(sreg), .sreg_write(sreg_write), .wdata(io_wdata),
        .byte_req(byte_req), .byte_addr(byte_addr),
        .byte_valid(byte_valid), .byte_data(byte_data),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata), .io_wmask(io_wmask)
    );

    always @(posedge clk)
        if (!rst_n)                        sreg <= 8'd0;
        else if (sreg_write)               sreg <= io_wdata;
        else if (instr_valid && alu_known) sreg <= sreg_next;
endmodule

`default_nettype wire
