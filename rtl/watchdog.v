// The watchdog timer: WDTCSR, the counter on the 128 kHz clock, its interrupt and reset
// modes, and the change sequence of WDE and WDP.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: the watchdog is on pp. 40-43.
`default_nettype none

module watchdog (
    input  wire        clk,          // the system clock: the register
    input  wire        clk_wdt,      // the 128 kHz clock, from outside this logic (O2): the counter
    input  wire        por_n,        // power-on reset, asynchronous
    input  wire        rst_n,        // active low, changes only after a clk edge. It clears the counter.

    input  wire        wdr,          // the core executes WDR in this clock: the counter starts again
    input  wire        wdton,        // the configuration bit: the reset mode, whatever WDE says (#32)
    input  wire        wdrf,         // RSTFLR bit 3: it forces the reset mode too (DS p. 40)
    input  wire        ccp_ok,       // a write to WDTCSR is taken only in a clock with this (DS p. 21)

    input  wire        irq_ack,      // the watchdog's vector is served in this clock
    output wire        irq,          // 8: WDIF and WDIE are both set

    output wire        wdt_reset,    // a time-out with the reset enabled, until the reset has taken it

    // Peripheral bus, described in README.md. Only WDTCSR answers.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata
);
    localparam [5:0] WDTCSR = 6'h31;                     // DS p. 157
    localparam [3:0] CHANGE_CLOCKS = 4'd4;               // WDCE stays open for four clocks (DS p. 41)

    // ---- the register (DS pp. 42-43) ----
    // 7 WDCE, 6 WDE, 5 WDP3, 4 WDIE, 3 WDIF, 2:0 WDP2:0
    reg        wde, wdie, wdif, wdce;
    reg [3:0]  wdp;
    reg [2:0]  change_left;
    reg        wdt_reset_r;
    reg        wdr_t;               // changes at every WDR

    wire wde_eff = wde | wdrf | wdton;

    wire write = |io_wmask && io_addr == WDTCSR;
    // A write is taken inside the CCP window, or inside the four clocks that WDCE is open.
    wire taken = write && (ccp_ok || wdce);

    // ---- between the two clocks ----
    // WDR, the period, and the reset go to the watchdog clock; each time-out comes back.
    // The period and WDR change seldom, so each crosses through two flip-flops alone.
    reg  [19:0] cnt;
    reg         to_toggle;          // changes at every time-out
    reg  [1:0]  wdr_s, clear_s, to_s;
    reg  [7:0]  wdp_s;

    wire [3:0] wdp_w     = wdp_s[7:4];
    wire       wdr_seen  = wdr_s[1] ^ wdr_s[2];
    wire       expiry    = to_s[1] ^ to_s[2];
    // 2K to 1024K clocks: 2 ** (11 + WDP) (DS p. 40)
    wire [20:0] period_last = (21'd1 << (5'd11 + {1'b0, wdp_w})) - 21'd1;

    always @(posedge clk_wdt or negedge por_n)
        if (!por_n) begin
            wdr_s   <= 3'd0;
            clear_s <= 2'd0;
            wdp_s   <= 8'd0;
            cnt     <= 20'd0;
            to_toggle <= 1'b0;
        end else begin
            wdr_s   <= {wdr_s[1:0], wdr_t};
            clear_s <= {clear_s[0], ~rst_n};
            wdp_s   <= {wdp_s[3:0], wdp};
            if (clear_s[1] || wdr_seen)
                cnt <= 20'd0;
            else if ({1'b0, cnt} == period_last) begin
                cnt       <= 20'd0;
                to_toggle <= ~to_toggle;
            end else
                cnt <= cnt + 20'd1;
        end

    always @(posedge clk or negedge por_n)
        if (!por_n) to_s <= 3'd0;
        else        to_s <= {to_s[1:0], to_toggle};

    // ---- a time-out (DS p. 41) ----
    // With WDIE set and WDIF clear it is an interrupt: WDIF is set. Otherwise, with the
    // reset enabled, it is a reset. So in interrupt-and-reset mode the second time-out
    // resets unless the first was served.
    always @(posedge clk or negedge por_n)
        if (!por_n) begin
            wde         <= 1'b0;
            wdie        <= 1'b0;
            wdif        <= 1'b0;
            wdce        <= 1'b0;
            wdp         <= 4'd0;
            change_left <= 3'd0;
            wdt_reset_r <= 1'b0;
            wdr_t       <= 1'b0;
        end else if (!rst_n) begin
            wde         <= wdton;
            wdie        <= 1'b0;
            wdif        <= 1'b0;
            wdce        <= 1'b0;
            wdp         <= 4'd0;
            change_left <= 3'd0;
            wdt_reset_r <= 1'b0;
            wdr_t       <= 1'b0;
        end else begin
            if (wdr) wdr_t <= ~wdr_t;

            if (expiry) begin
                if (wdie && !wdif)  wdif       <= 1'b1;
                else if (wde_eff)   wdt_reset_r <= 1'b1;
            end

            // WDIF is cleared by writing 1 to it and by serving the vector. Serving the
            // vector in interrupt-and-reset mode clears WDIE too: the next time-out resets.
            if (taken && io_wmask[3] && io_wdata[3]) wdif <= 1'b0;
            if (irq_ack) begin
                wdif <= 1'b0;
                if (wde_eff) wdie <= 1'b0;
            end

            if (wdce) begin
                if (change_left == 3'd1) wdce <= 1'b0;
                else                     change_left <= change_left - 3'd1;
            end

            // WDIE is written by any write that is taken. WDE and WDP only by the change
            // sequence: a write with WDCE and WDE both 1, then within four clocks one with
            // the new WDE and WDP (DS p. 41).
            if (taken) begin
                wdie <= io_wdata[4];
                if (wdce) begin
                    wde  <= io_wdata[6];
                    wdp  <= {io_wdata[5], io_wdata[2:0]};
                    wdce <= 1'b0;
                end else if (io_wdata[7] && io_wdata[6]) begin
                    wde         <= 1'b1;
                    wdp         <= {io_wdata[5], io_wdata[2:0]};
                    wdce        <= 1'b1;
                    change_left <= CHANGE_CLOCKS;
                end
            end
        end

    assign irq       = wdie & wdif;
    assign wdt_reset = wdt_reset_r;
    assign io_rdata  = {wdce, wde_eff, wdp[3], wdie, wdif, 1'b0, wdp[2:0]};
endmodule

`default_nettype wire
