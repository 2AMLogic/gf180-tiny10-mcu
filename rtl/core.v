// The CPU core. It executes NOP, the register, ALU and status-bit instructions of
// alu.v, the loads, stores, stack transfers and I/O instructions of data_access.v,
// and the jumps, skips, calls and returns of control.v, which also serves
// interrupts. It asks for sleep and restarts the watchdog, and can be held after a wake.
`default_nettype none

module core (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Program memory: 256 x 32, one synchronous port, read only
    output wire        prog_cen,     // active low
    output wire [7:0]  prog_addr,
    input  wire [31:0] prog_q,

    // The lock, configuration, calibration and signature bytes at data addresses
    // 0x3F00 to 0x3FC3 (DS pp. 25, 115-118): the byte at nvm_addr, when it is asked
    output wire [9:0]  nvm_addr,
    input  wire [7:0]  nvm_rdata,

    // Peripheral bus: I/O addresses 0x00 to 0x3C. See README.md.
    output wire [5:0]  io_addr,
    output wire        io_read,      // the core uses io_rdata in this clock
    input  wire [7:0]  io_rdata,
    output wire [7:0]  io_wmask,     // bits to write at the end of this clock
    output wire [7:0]  io_wdata,

    // Interrupts: bit n has its vector at word address n. See README.md.
    input  wire [10:1] irq,          // the flag and its enable bit are both set
    output wire [10:1] irq_ack,      // for one clock: this one is served

    // For testbenches: the instruction at trace_pc completes in this clock
    output wire        trace_valid,
    output wire [8:0]  trace_pc,

    // Clock control, reset and sleep (#33), described in README.md
    input  wire        stall,        // hold the instruction that is fetched: nothing moves
    output wire        sleep,        // SLEEP executes in this clock
    output wire        wdr           // WDR executes in this clock
);
    localparam [15:0] NOP = 16'h0000;

    wire        instr_valid;
    wire [15:0] instr;
    wire        execute;             // instr executes in this clock
    wire        data_hold, flow_hold;
    wire [2:0]  waited;
    wire        jump;
    wire [8:0]  fetch_pc, target;
    wire        byte_req, byte_nvm, byte_valid;
    wire [9:0]  byte_addr;
    wire [7:0]  byte_data;

    core_fetch u_fetch (
        .clk(clk), .rst_n(rst_n),
        .mem_cen(prog_cen), .mem_addr(prog_addr), .mem_q(prog_q),
        .instr_valid(instr_valid), .instr_pc(trace_pc), .instr(instr),
        .hold(data_hold || flow_hold), .stall(stall), .waited(waited),
        .fetch_pc(fetch_pc), .jump(jump), .target(target),
        .byte_req(byte_req), .byte_nvm(byte_nvm), .byte_addr(byte_addr),
        .nvm_rdata(nvm_rdata),
        .byte_valid(byte_valid), .byte_data(byte_data)
    );

    reg  [7:0]  sreg;                // I T H S V N Z C (DS40002060A p. 22)
    wire [7:0]  sreg_next;
    wire        sreg_write;
    wire [7:0]  rd, rr, alu_result;
    wire        alu_known, alu_write;
    wire        data_done, flow_done;
    wire [15:0] pointer, pointer_next;
    wire        pointer_write;
    wire        load;
    wire [3:0]  load_num;
    wire [7:0]  load_data;
    wire [8:0]  z;
    wire        push, sp_up, pull;
    wire [7:0]  push_data, data;
    wire        i_clear, i_set;

    assign nvm_addr = byte_addr;

    // Any other encoding is fetched and passed over without being reported.
    assign trace_valid = (execute && (alu_known || instr == NOP)) || data_done || flow_done;

    // The top bit of a register number, instr[8] or instr[9], is ignored:
    // see "Readings of the data sheet" in README.md. load_num is instr[7:4],
    // except when a program byte arrives and that instruction is gone.
    regfile u_regs (
        .clk(clk),
        .rd_num(load_num), .rd(rd),
        .rr_num(instr[3:0]), .rr(rr),
        .write((execute && alu_write) || load),
        .result(load ? load_data : alu_result),
        .pointer_code(instr[3:2]), .pointer(pointer),
        .pointer_write(pointer_write), .pointer_next(pointer_next), .z(z)
    );

    alu u_alu (
        .instr(instr), .rd(rd), .rr(rr), .sreg(sreg),
        .known(alu_known), .write(alu_write), .result(alu_result), .sreg_next(sreg_next)
    );

    // A store names its register where an ALU instruction names its destination.
    data_access u_data (
        .clk(clk), .rst_n(rst_n),
        .instr_valid(execute), .instr(instr), .waited(waited),
        .hold(data_hold), .done(data_done),
        .rr(rd), .pointer(pointer),
        .pointer_write(pointer_write), .pointer_next(pointer_next),
        .load(load), .load_num(load_num), .load_data(load_data),
        .push(push), .push_data(push_data), .sp_up(sp_up), .pull(pull), .rdata(data),
        .sreg(sreg), .sreg_write(sreg_write), .wdata(io_wdata),
        .byte_req(byte_req), .byte_nvm(byte_nvm), .byte_addr(byte_addr),
        .byte_valid(byte_valid), .byte_data(byte_data),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata), .io_wmask(io_wmask)
    );

    // A test of a register bit names its register there too.
    control u_control (
        .clk(clk), .rst_n(rst_n),
        .instr_valid(instr_valid), .instr(instr), .instr_pc(trace_pc),
        .fetch_pc(fetch_pc), .waited(waited),
        .execute(execute), .hold(flow_hold), .done(flow_done),
        .jump(jump), .target(target),
        .rd(rd), .rr(rr), .sreg(sreg), .z(z),
        .push(push), .push_data(push_data), .sp_up(sp_up), .pull(pull), .data(data),
        .irq(irq), .irq_ack(irq_ack),
        .i_clear(i_clear), .i_set(i_set), .i_written(sreg_write && io_wdata[7]),
        .stall(stall), .sleep(sleep), .wdr(wdr)
    );

    always @(posedge clk)
        if (!rst_n)                    sreg <= 8'd0;
        else if (sreg_write)           sreg <= io_wdata;
        else if (execute && alu_known) sreg <= sreg_next;
        else if (i_clear)              sreg[7] <= 1'b0;
        else if (i_set)                sreg[7] <= 1'b1;
endmodule

`default_nettype wire
