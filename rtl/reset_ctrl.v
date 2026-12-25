// Reset: the sources combined, the start-up time before the reset is released, and the
// flags that say which source it was.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: reset is on pp. 30 and 37-39, RSTFLR on p. 44.
`default_nettype none

module reset_ctrl #(
    parameter TIMEOUT_WDT = 8192,    // watchdog clocks before the release (T6, DS p. 30)
    parameter WAKE_CLOCKS = 21       // system clocks after that (DS p. 30, Table 7-1)
) (
    input  wire        clk,          // the system clock
    input  wire        clk_wdt,      // the 128 kHz clock, from outside this logic (O2)
    input  wire        por_n,        // power-on reset, from the analog block: asynchronous

    // The other sources. Each is active high and may arrive with the clock stopped.
    input  wire        pin_n,        // the RESET pin, PB3, as the pad gives it
    input  wire        wdt_reset,    // the watchdog timed out with its reset enabled
    input  wire        vlm_reset,    // the supply monitor at level 1 sees the supply low

    // Peripheral bus, described in README.md. Only RSTFLR answers.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    output reg         rst_n,        // active low. It changes only after a rising edge of clk,
                                     // save at power-on, when there is no program to protect.
    output wire        wdrf          // RSTFLR bit 3, to the watchdog: it forces the reset mode
);
    localparam [5:0] RSTFLR = 6'h3B;                      // DS p. 157
    localparam PORF = 0, EXTRF = 1, WDRF = 3;             // bits of RSTFLR (DS p. 44)

    localparam [1:0] ASSERTED = 2'd0, TIMING = 2'd1, WARMING = 2'd2, RELEASED = 2'd3;

    reg  [1:0]  state;
    reg  [4:0]  warm;                // the system clocks still to wait
    reg         porf, extrf, wdrf_r;
    reg         hold_r;              // the time-out is to start again

    wire source = ~por_n | ~pin_n | wdt_reset | vlm_reset;

    assign wdrf = wdrf_r;

    // ---- the time-out, on the watchdog clock ----
    // It counts from the moment the last source lets go. The watchdog clock keeps
    // running in power-down (T5), so the time-out also runs when the system clock is
    // stopped.
    //
    // hold_r clears the count and both crossings without a clock. So a source seen for
    // one system clock starts a whole time-out, even when that pulse falls between two
    // edges of the watchdog clock, and no flag of an earlier time-out is left to release
    // the reset. hold_r is a register, so it does not glitch. Its release reaches the
    // count through two flip-flops of the watchdog clock.
    reg  [1:0]                  hold_s, done_s;
    reg  [$clog2(TIMEOUT_WDT):0] tcnt;
    reg                         tdone;

    always @(posedge clk_wdt or posedge hold_r)
        if (hold_r) hold_s <= 2'b11;
        else        hold_s <= {hold_s[0], 1'b0};
    always @(posedge clk_wdt or posedge hold_r)
        if (hold_r) begin
            tcnt  <= {$clog2(TIMEOUT_WDT) + 1{1'b0}};
            tdone <= 1'b0;
        end else if (!hold_s[1] && !tdone) begin
            tcnt <= tcnt + 1'b1;
            if (tcnt == TIMEOUT_WDT - 1) tdone <= 1'b1;
        end
    always @(posedge clk or posedge hold_r)
        if (hold_r) done_s <= 2'b00;
        else        done_s <= {done_s[0], tdone};

    // ---- the flags (DS p. 44) ----
    // A source sets its flag; power-on clears the other two. A flag is cleared by
    // writing 0 to it, and a source that is active wins over the write.
    wire        write = |io_wmask && io_addr == RSTFLR;
    wire [7:0]  zeros = io_wmask & ~io_wdata;   // the bits written 0

    always @(posedge clk or negedge por_n)
        if (!por_n) begin
            porf   <= 1'b1;
            extrf  <= 1'b0;
            wdrf_r <= 1'b0;
        end else if (vlm_reset) begin
            // The monitor's reset is a power-on reset (Table 9-4, DS p. 44).
            porf   <= 1'b1;
            extrf  <= ~pin_n;
            wdrf_r <= 1'b0;
        end else begin
            if (~pin_n)                     extrf  <= 1'b1;
            else if (write && zeros[EXTRF]) extrf  <= 1'b0;
            if (wdt_reset)                  wdrf_r <= 1'b1;
            else if (write && zeros[WDRF])  wdrf_r <= 1'b0;
            if (write && zeros[PORF])       porf   <= 1'b0;
        end

    assign io_rdata = {4'd0, wdrf_r, 1'b0, extrf, porf};

    // ---- release ----
    // The reset is released TIMEOUT_WDT watchdog clocks after the last source lets go,
    // then WAKE_CLOCKS system clocks later, and only if no source came back meanwhile.
    // rst_n is a register on clk, so it changes just after a rising edge. The six
    // oscillator cycles of Table 7-1 are inside the system clocks: each of them holds
    // at least one oscillator cycle.
    always @(posedge clk or negedge por_n)
        if (!por_n) begin
            state <= ASSERTED;
            rst_n <= 1'b0;
            warm  <= 5'd0;
        end else case (state)
            ASSERTED: begin
                rst_n <= 1'b0;
                if (!source) state <= TIMING;
            end
            TIMING:
                if (source)       state <= ASSERTED;
                else if (done_s[1]) begin
                    warm  <= WAKE_CLOCKS;
                    state <= WARMING;
                end
            WARMING:
                if (source) begin
                    state <= ASSERTED;
                end else if (warm == 5'd1) begin
                    rst_n  <= 1'b1;
                    state  <= RELEASED;
                end else
                    warm <= warm - 5'd1;
            RELEASED:
                if (source) begin
                    rst_n  <= 1'b0;
                    state  <= ASSERTED;
                end
            default: state <= ASSERTED;
        endcase

    always @(posedge clk or negedge por_n)
        if (!por_n) hold_r <= 1'b1;
        else        hold_r <= state == ASSERTED;
endmodule

`default_nettype wire
