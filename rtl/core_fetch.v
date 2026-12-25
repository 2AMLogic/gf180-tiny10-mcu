// Instruction fetch, and byte reads of the program image, on one memory port.
//
// The memory samples its address on a rising clock edge and answers in the
// clock after it. Timing is in README.md; page numbers are data sheet
// DS40002060A.
`default_nettype none

module core_fetch (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Program memory: 256 x 32, one synchronous port
    output wire        mem_cen,      // active low
    output wire [7:0]  mem_addr,
    input  wire [31:0] mem_q,

    // The instruction that executes in this clock
    output reg         instr_valid,
    output reg  [8:0]  instr_pc,
    output wire [15:0] instr,        // meaningful only with instr_valid
    input  wire        hold,         // execute it in the next clock too
    input  wire        stall,        // held from outside, after a wake: nothing moves, and
                                     // the hold is not counted (#33)
    output reg  [2:0]  waited,       // clocks it has been held

    output reg  [8:0]  fetch_pc,     // the next instruction to fetch: instr_pc + 1 if
                                     // instr_valid
    input  wire        jump,         // fetch the one at target next; not with hold
    input  wire [8:0]  target,       // or byte_req

    // Program byte read: request in one clock, data in the next. A byte of the
    // lock, configuration, calibration and signature bytes (byte_nvm with
    // byte_req) is not in the memory: it is on nvm_rdata in the clock of the
    // request, and the memory is left idle.
    input  wire        byte_req,
    input  wire        byte_nvm,
    input  wire [9:0]  byte_addr,
    input  wire [7:0]  nvm_rdata,
    output reg         byte_valid,
    output wire [7:0]  byte_data     // meaningful only with byte_valid
);
    reg [1:0] byte_lane;
    reg       nvm_then;               // the byte that arrives is one of those registers
    reg [7:0] nvm_byte;

    // Chip enable must be high in reset. A held instruction needs it high too:
    // the memory keeps its output until the next read. Every other clock reads
    // the byte if one is asked for, else the next instruction (p. 115). In the
    // clock of a jump that instruction is dropped.
    assign mem_cen  = ~rst_n | hold | stall | byte_nvm;
    assign mem_addr = byte_req ? byte_addr[9:2] : fetch_pc[8:1];

    // A word holds two instructions, the even address in the low half. The
    // unused half is not kept, so a byte read always costs one clock.
    assign instr     = instr_pc[0] ? mem_q[31:16] : mem_q[15:0];
    assign byte_data = nvm_then ? nvm_byte : mem_q[{byte_lane, 3'b000} +: 8];

    always @(posedge clk)
        if (!rst_n) begin
            fetch_pc    <= 9'd0;
            instr_valid <= 1'b0;
            byte_valid  <= 1'b0;
            nvm_then    <= 1'b0;
            waited      <= 3'd0;
        end else if (stall)
            ;                             // nothing moves
        else if (hold)
            waited      <= waited + 3'd1;
        else begin
            waited      <= 3'd0;
            instr_valid <= ~byte_req & ~jump;
            byte_valid  <= byte_req;
            byte_lane   <= byte_addr[1:0];
            nvm_then    <= byte_nvm;
            if (byte_nvm) nvm_byte <= nvm_rdata;
            if (jump)
                fetch_pc <= target;
            else if (!byte_req) begin
                instr_pc <= fetch_pc;
                fetch_pc <= fetch_pc + 9'd1;  // 0x1FF wraps to 0x000
            end
        end
endmodule

`default_nettype wire
