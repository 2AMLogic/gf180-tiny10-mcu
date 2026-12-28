// Jumps, branches, skips, calls, returns and interrupt entry: decode, clocks,
// and the next program counter.
//
// All of them end in one way. In its jump clock an instruction gives the fetch
// unit a target, and in the next clock, its last, that target is fetched. Calls,
// returns and interrupt entry use the clocks before the jump to move the return
// address. README.md has the timing. "DS" is data sheet DS40002060A and "ISM" is
// the instruction set manual DS40002198B; verification/tests/core/isa.py has the
// page for each encoding.
`default_nettype none

module control (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // The instruction in the fetch unit
    input  wire        instr_valid,
    input  wire [15:0] instr,
    input  wire [8:0]  instr_pc,
    input  wire [8:0]  fetch_pc,     // the address after it
    input  wire [2:0]  waited,       // clocks it has been held
    output wire        execute,      // it executes: no interrupt takes its place
    output wire        hold,         // it is one of these, or an entry, and has to wait
    output wire        done,         // one of these completes in this clock
    output wire        jump,
    output reg  [8:0]  target,

    // What a branch or a skip tests
    input  wire [7:0]  rd,
    input  wire [7:0]  rr,
    input  wire [7:0]  sreg,
    input  wire [8:0]  z,            // the low bits of the pointer Z

    // The stack, in data_access.v
    output wire        push,         // store push_data at SP, then SP moves down
    output wire [7:0]  push_data,
    output wire        sp_up,        // SP moves up at the end of this clock
    output wire        pull,         // read the byte at SP
    input  wire [7:0]  data,         // that byte, or the I/O byte that SBIC and SBIS test

    // Interrupts: bit n is the one with its vector at word address n (DS p. 45)
    input  wire [10:1] irq,
    output wire [10:1] irq_ack,      // for one clock: this one is served
    output wire        i_clear,      // the I bit, at the end of this clock
    output wire        i_set,
    input  wire        i_written,    // a store writes 1 to I in this clock

    // Clock control, reset and sleep (#33), described in README.md
    input  wire        stall,        // held from outside: nothing executes and no request is served
    output wire        sleep,        // SLEEP executes in this clock
    output wire        wdr           // WDR executes in this clock
);
    // Clock counts. DS and ISM disagree on RET and RETI: it is set here and
    // nowhere else. README.md gives both values and says why we build this one.
    // They are parameters so that a test can build the other counts.
    parameter  [2:0] CALL_CLOCKS  = 3'd3,
                     RET_CLOCKS   = 3'd4,  // 4 or more: two bytes, and SP moves first
                     ENTRY_CLOCKS = 3'd4;  // DS p. 21

    localparam [15:0] SEI = 16'h9478, SLEEP = 16'h9588, WDR = 16'h95A8;

    // SLEEP and WDR say so here: clock control does the rest (#33). While the core is
    // held, an instruction does not execute and a request is not served. The requests
    // are still seen, so one that is up is served in the first clock after the hold.
    assign sleep = execute && instr == SLEEP;
    assign wdr   = execute && instr == WDR;

    // Set by the decoder below
    reg        known;                // instr is one of the instructions here
    reg        taken;                // and it jumps
    reg        call, ret;
    reg [8:0]  offset;               // from the next instruction

    // ---- interrupts (DS pp. 20, 21) ----
    // A request is served at an instruction boundary if it was up in the clock
    // before and still is. So one that comes with a CLI is too late, and one that
    // the last instruction took away is not served.
    reg  [10:1] irq_before;
    reg         one_more;            // I was just written: an instruction runs first
    reg         entering;            // the clocks of an entry after the first
    reg  [3:0]  vector;

    // Whether an instruction can be replaced is known from registers and stall
    wire        can_serve = instr_valid && !stall && waited == 3'd0 && sreg[7] && !one_more;
    wire [10:1] ready     = irq & irq_before;

    // The lowest request that is set (DS p. 20). up9[n] is set when any request
    // from 1 to n is up: found by a tree in four steps, so that no request
    // waits on a chain across all ten. A request comes from a peripheral late
    // in the clock, and irq_ack clears its flag at the end of this one.
    wire [10:1] up1 = ready | {ready[9:1], 1'b0},
                 up3 = up1   | {up1[8:1], 2'b00},
                 up7 = up3   | {up3[6:1], 4'b0000},
                 up9 = up7   | {up7[2:1], 8'b0};
    wire [10:1] lowest = ready & ~{up9[9:1], 1'b0};
    reg  [3:0]  number;              // the vector address of that request
    integer     n;

    always @* begin
        number = 4'd0;
        for (n = 1; n <= 10; n = n + 1)
            if (lowest[n]) number = number | n[3:0];
    end

    wire        serve = can_serve && |ready;
    wire        entry = serve || entering;

    assign execute = instr_valid && !entry && !stall;
    assign irq_ack = {10{can_serve}} & lowest;
    assign i_clear = serve;

    // ---- clocks ----
    // An entry or a taken instruction jumps in the clock in which waited equals
    // its count, and holds in the clocks before it. waited is a register, so
    // each kind compares it with its own count and nothing is subtracted.
    wire       taken_exec = execute && known && taken;
    wire [2:0] exec_waits = ret ? RET_CLOCKS - 3'd2 : call ? CALL_CLOCKS - 3'd2 : 3'd0;
    reg        jumped;                   // the last clock: the target is fetched

    assign jump = (entry      && waited == ENTRY_CLOCKS - 3'd2) ||
                  (taken_exec && waited == exec_waits);
    assign hold = (entry || taken_exec) && !jump;
    assign done = (execute && known && !taken) || jumped;

    // ---- the return address ----
    // Low byte first, so that it is at the higher address. An interrupt returns
    // to the instruction whose place it takes. The bytes go in the last two
    // clocks before the jump, so the high one is in the clock next to it. RET and
    // RETI move SP one clock before they read. Each of these clocks is counted
    // back from the jump, so a longer count only adds clocks in front of them.
    wire [8:0] back      = entry ? instr_pc : fetch_pc;
    wire       call_exec = execute && call;
    wire       ret_exec  = execute && ret;
    reg        pc8;                  // the top bit of a return address

    assign push      = (entry && (waited == ENTRY_CLOCKS - 3'd3 || waited == ENTRY_CLOCKS - 3'd2)) ||
                       (call_exec && (waited == CALL_CLOCKS - 3'd3 || waited == CALL_CLOCKS - 3'd2));
    assign push_data = waited == (entry ? ENTRY_CLOCKS : CALL_CLOCKS) - 3'd2 ?
                       {7'd0, back[8]} : back[7:0];
    assign pull      = ret_exec && (waited == RET_CLOCKS - 3'd3 || waited == RET_CLOCKS - 3'd2);
    assign sp_up     = ret_exec && (waited == RET_CLOCKS - 3'd4 || waited == RET_CLOCKS - 3'd3);
    assign i_set     = jump && ret_exec && instr[4];  // RETI

    always @(posedge clk)
        if (!rst_n) begin
            irq_before <= 10'd0;
            entering   <= 1'b0;
            jumped     <= 1'b0;
            one_more   <= 1'b0;
        end else begin
            irq_before <= irq;
            entering   <= entry && hold;
            jumped     <= jump && !entry;
            if (i_written || i_set || (execute && instr == SEI)) one_more <= 1'b1;
            else if (execute)                                    one_more <= 1'b0;
            if (serve) vector <= number;
            if (ret_exec && waited == RET_CLOCKS - 3'd3) pc8 <= data[0];
        end

    // ---- the target ----
    // A relative target is fetch_pc + offset. offset comes from the instruction,
    // which arrives from the memory late in the clock, so the sum is made by the
    // adder with parallel carries.
    wire [8:0] relative;
    carry_add #(.WIDTH(9)) u_target (
        .a(fetch_pc), .b(offset), .cin(1'b0), .sum(relative)
    );

    always @* begin
        if (entry)    target = {5'd0, vector};
        else if (ret) target = {pc8, data};
        else if (instr[15:12] == 4'h9 && instr[10])
                      target = z;    // IJMP, ICALL; SBIC and SBIS have a 0 there
        else          target = relative;
    end

    wire bit_rd = rd[instr[2:0]];
    wire bit_io = data[instr[2:0]];

    always @* begin
        known  = 1'b1;
        taken  = 1'b1;
        call   = 1'b0;
        ret    = 1'b0;
        offset = 9'd1;               // a skip

        casez (instr)
            // RJMP, RCALL. The memory has 512 instructions, so 9 bits reach all of it.
            16'b110?_????_????_????: begin call = instr[12]; offset = instr[8:0]; end
            // IJMP, ICALL
            16'b1001_010?_0000_1001: call = instr[8];
            // RET, RETI
            16'b1001_0101_000?_1000: ret = 1;
            // BRBS, BRBC
            16'b1111_0???_????_????: begin
                taken  = sreg[instr[2:0]] ^ instr[10];
                offset = {{2{instr[9]}}, instr[9:3]};
            end
            // CPSE
            16'b0001_00??_????_????: taken = rd == rr;
            // SBRC, SBRS
            16'b1111_11??_????_0???: taken = bit_rd == instr[9];
            // SBIC, SBIS
            16'b1001_10?1_????_????: taken = bit_io == instr[9];
            // SLEEP, BREAK, WDR: what they do now is in README.md
            16'b1001_0101_1000_1000,
            16'b1001_0101_1001_1000,
            16'b1001_0101_1010_1000: taken = 0;
            default: known = 0;
        endcase
    end
endmodule

`default_nettype wire
