// The one port of the program memory, shared by the core and by the loader, and
// the hold that keeps the core off the memory while a loader has it. The loader
// is the programming port (tpi.v) on the clock the programmer drives. Later it
// can also be the copy of the OTP at start-up (#23).
//
// The handover is DR-0006. In one line: the session cuts the core off at once,
// without a clock; the memory clock changes only at a rising edge of the clock
// it changes to, or when the session ends; and the chip enable is high at every
// change of the clock. README.md has the timing.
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
    // System clocks from the end of a session to the core. The memory then has
    // seen its enable high for as many edges before the first fetch.
    localparam [2:0] RELEASE_CLOCKS = 3'd4;

    // The loader has the memory from the first edge of its clock in the session
    // until the session ends. With that clock stopped, the core's clock stays on
    // the memory, and nothing happens until one of them runs.
    reg turn;
    always @(posedge ld_clk or negedge session)
        if (!session) turn <= 1'b0;
        else          turn <= 1'b1;

    wire loader = session & turn;

    assign sram_clk  = loader ? ld_clk : clk;
    // The core's enable is cut by the session itself, so it never matters whether
    // the core's clock is running. The loader's is cut when the session ends.
    assign sram_cen  = loader ? ld_cen     : (core_cen | session);
    assign sram_gwen = loader ? ld_gwen    : 1'b1;
    assign sram_wen  = loader ? ld_wen     : 32'hFFFF_FFFF;
    assign sram_addr = loader ? ld_addr    : core_addr;
    assign sram_data = loader ? ld_data    : 32'd0;
    assign core_q    = sram_q;
    assign ld_q      = sram_q;

    reg [2:0] quiet;                    // system clocks since the session ended
    always @(posedge clk or posedge session)
        if (session) quiet <= 3'd0;
        else if (!quiet[2]) quiet <= quiet + 3'd1;

    assign run_n = por_n & ld_loaded & ~session & quiet[2];
endmodule

`default_nettype wire
