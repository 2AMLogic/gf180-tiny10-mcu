// The one port of the program memory, shared by the core and by the loader, and
// the hold that keeps the core off the memory while a loader has it. The loader
// is the programming port (tpi.v) on the clock the programmer drives. Later it
// can also be the copy of the OTP at start-up (#23).
//
// The handover is DR-0007. Each clock reaches the memory through its own gate.
// A gate closes only while its clock is low and opens only after two falling
// edges of it have found the other closed (one flop to resolve, one to arm), so
// no pulse is started part way, and between running clocks none is meant to be
// cut. A clock that is stopped high is cut off by the other domain after it has
// been high for a whole cycle of that domain. The chip enable is high at every
// change. The closing side has no synchroniser: a close that arrives at the edge
// of its own clock can leave the latch undecided, and the memory can then see a
// short pulse (DR-0007 constraint 4). DR-0007 lists what timing has to show.
`default_nettype none

module sram_port (
    input  wire        clk,          // the system clock
    input  wire        por_n,        // power-on reset, asynchronous
    input  wire        session,      // the loader has asked for the memory: an asynchronous level
    input  wire        ld_loaded,    // the loader has written or erased the program memory since power-on
    // The core, on clk. The signals are those of core.v.
    input  wire        core_cen,     // active low
    input  wire [7:0]  core_addr,
    output wire [31:0] core_q,
    // The loader, on ld_clk
    input  wire        ld_clk,
    input  wire        ld_cen,       // active low
    input  wire        ld_gwen,      // 0: a write
    input  wire [31:0] ld_wen,       // active low, one bit per data bit
    input  wire [7:0]  ld_addr,
    input  wire [31:0] ld_data,
    output wire [31:0] ld_q,
    // The memory, as in the interface record of gf180-sram
    output wire        sram_clk,
    output wire        sram_cen,     // active low
    output wire        sram_gwen,    // 0: a write
    output wire [31:0] sram_wen,
    output wire [7:0]  sram_addr,
    output wire [31:0] sram_data,
    input  wire [31:0] sram_q,
    // To the reset block: low holds the core in reset. It goes low at once and
    // high only just after a rising edge of clk.
    output wire        run_n
);
    // turn: the loader has clocked once in this session. late: twice.
    reg turn, late;
    always @(posedge ld_clk or negedge session or negedge por_n)
        if (!por_n)        {late, turn} <= 2'b00;
        else if (!session) {late, turn} <= 2'b00;
        else               {late, turn} <= {turn, 1'b1};

    reg [2:0] quiet;                    // system clocks since the session ended
    always @(posedge clk or posedge session or negedge por_n)
        if (session)        quiet <= 3'd0;
        else if (!por_n)    quiet <= 3'd0;
        else if (!quiet[2]) quiet <= quiet + 3'd1;

    // The two gates are latches, open to change only while their own clock is
    // low. A gate still open when the other domain forces it has had its clock
    // high all that time, so the pulse it cuts is a long one.
    wire sys_force = late & session;                        // two TPICLK edges
    wire ld_force  = (quiet[1] | quiet[2]) & ~session;      // two system edges
    // A gate opens only after two falling edges of its own clock have found the
    // other gate closed, so the memory sees a whole low time before the first
    // pulse. The first flop samples a level of the other domain and may go
    // metastable; it has a whole cycle to resolve before the second, which alone
    // drives the gate, takes it. A power-on reset closes both gates, whatever the
    // registers woke up with and whether or not either clock is running.
    reg  sys_open, ld_open, sys_meta, sys_arm, ld_meta, ld_arm;
    always @(negedge clk or posedge turn or negedge por_n)
        if (!por_n)     {sys_arm, sys_meta} <= 2'b00;
        else if (turn)  {sys_arm, sys_meta} <= 2'b00;
        else            {sys_arm, sys_meta} <= {sys_meta, ~ld_open};
    always @(negedge ld_clk or negedge turn or negedge por_n)
        if (!por_n)     {ld_arm, ld_meta} <= 2'b00;
        else if (!turn) {ld_arm, ld_meta} <= 2'b00;
        else            {ld_arm, ld_meta} <= {ld_meta, ~sys_open};
    always @*
        if (sys_force | ~por_n) sys_open = 1'b0;
        else if (!clk) sys_open = sys_arm & ~turn;
    always @*
        if (ld_force | ~por_n) ld_open = 1'b0;
        else if (!ld_clk)      ld_open = ld_arm & turn;

    assign sram_clk  = (clk & sys_open) | (ld_clk & ld_open);
    // The session itself cuts both enables, so it never matters whether a clock
    // is running: the core's when it starts, the loader's when it ends.
    assign sram_cen  = ld_open ? (ld_cen | ~session)  : (core_cen | session);
    assign sram_gwen = ld_open ? (ld_gwen | ~session) : 1'b1;
    assign sram_wen  = ld_open ? ld_wen     : 32'hFFFF_FFFF;
    assign sram_addr = ld_open ? ld_addr    : core_addr;
    assign sram_data = ld_open ? ld_data    : 32'd0;
    assign core_q    = sram_q;
    assign ld_q      = sram_q;

    assign run_n = por_n & ld_loaded & ~session & quiet[2];
endmodule

`default_nettype wire
