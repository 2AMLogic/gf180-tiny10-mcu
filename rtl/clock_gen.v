// The clocks of the part: the divide by 6 from the 48 MHz oscillator, the clock select of
// CLKMSR, the prescaler of CLKPSR, and the gates that the sleep modes and PRR close.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: the clocks are on pp. 28-32 and the registers on pp. 29, 31 and 36.
`default_nettype none

module clock_gen (
    input  wire        clk_osc,      // the main oscillator: 48 MHz (DR-0001, decision 1)
    input  wire        clk_wdt,      // the 128 kHz clock, from outside this logic (O2)
    input  wire        clki,         // the clock on the CLKI pin, PB1
    input  wire        por_n,        // power-on reset, asynchronous
    input  wire        rst_n,        // active low, changes only after a clk_sys edge

    // The sleep controller
    input  wire        sleeping,     // the core is asleep
    input  wire [1:0]  sleep_mode,   // 0 idle, 1 ADC noise reduction, 2 standby, 3 power-down

    // A write to CLKMSR or CLKPSR is taken only in a clock with ccp_ok (DS p. 21)
    input  wire        ccp_ok,

    // Peripheral bus, described in README.md. Only PRR, CLKPSR and CLKMSR answer.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    output wire        clk_sys,      // the system clock: the selected source, divided. It always runs.
    output wire        clk_cpu,      // clkCPU: stopped in every sleep mode
    output wire        clk_flash,    // clkFLASH: stopped in every sleep mode
    output wire        clk_io,       // clkI/O: stopped outside idle
    output wire        clk_adc,      // clkADC: stopped in standby and power-down
    output wire        clk_timer,    // clkI/O, stopped too by PRTIM0
    output wire        clk_conv      // the ADC's clock: clkADC, stopped too by PRADC
);
    localparam [5:0] PRR = 6'h35, CLKPSR = 6'h36, CLKMSR = 6'h37;  // DS p. 157
    localparam [1:0] IDLE = 2'd0, ADC_NR = 2'd1;

    reg [1:0] clkms;                 // CLKMS: 0 the oscillator, 1 the 128 kHz clock, 2 CLKI (DS p. 31)
    reg [3:0] clkps;                 // CLKPS: the system clock is divided by 2 ** CLKPS
    reg [1:0] prr;                   // bit 1 PRADC, bit 0 PRTIM0 (DS p. 36)

    wire write = |io_wmask;

    // ---- divide by 6: 48 MHz to 8 MHz ----
    // Three, then two, so that the result has equal halves.
    reg [1:0] div3;
    reg       div2;
    always @(posedge clk_osc or negedge por_n)
        if (!por_n) begin
            div3 <= 2'd0;
            div2 <= 1'b0;
        end else begin
            div3 <= div3 == 2'd2 ? 2'd0 : div3 + 2'd1;
            div2 <= div2 ^ (div3 == 2'd2);
        end
    wire clk_8m = div2;

    // ---- the select (DS p. 28) ----
    // Each source is let through by its own enable, which is taken at a falling edge of
    // that source. A source is let through only when no other is: so one clock is stopped
    // at a falling edge, and the next starts at its own rising edge. No pulse is shorter
    // than half a period of the fastest source.
    wire sel_osc = clkms == 2'd0, sel_clki = clkms == 2'd2, sel_wdt = clkms == 2'd1;
    reg  en_osc, en_clki, en_wdt;

    always @(negedge clk_8m or negedge por_n)
        if (!por_n) en_osc <= 1'b1;
        else        en_osc <= sel_osc & ~(en_clki | en_wdt);
    always @(negedge clki or negedge por_n)
        if (!por_n) en_clki <= 1'b0;
        else        en_clki <= sel_clki & ~(en_osc | en_wdt);
    always @(negedge clk_wdt or negedge por_n)
        if (!por_n) en_wdt <= 1'b0;
        else        en_wdt <= sel_wdt & ~(en_osc | en_clki);

    wire clk_main = clk_8m & en_osc | clki & en_clki | clk_wdt & en_wdt;

    // ---- the prescaler (DS p. 29) ----
    // Divide by one is clk_main itself; divide by 2 ** n, n above 0, is bit n - 1 of a
    // counter that never stops. The tap in use changes at a falling edge of clk_main, when
    // clk_main is low, and only when the old tap and the new one are low too, so the
    // switch makes no edge. Values above 8 divide by 256.
    reg [8:0] psc;
    always @(posedge clk_main or negedge por_n)
        if (!por_n) psc <= 9'd0;
        else        psc <= psc + 9'd1;

    wire [3:0] divide = clkps > 4'd8 ? 4'd8 : clkps;
    reg  [3:0] tap;
    wire       old_low = tap    == 4'd0 || !psc[tap    - 4'd1];
    wire       new_low = divide == 4'd0 || !psc[divide - 4'd1];

    always @(negedge clk_main or negedge por_n)
        if (!por_n)                    tap <= 4'd3;
        else if (old_low && new_low)   tap <= divide;

    assign clk_sys = tap == 4'd0 ? clk_main : psc[tap - 4'd1];

    // ---- the registers ----
    // CLKMSR and CLKPSR are protected: a write is taken only inside the four clocks
    // after the signature (ccp.v). After a reset the clock is the oscillator divided
    // by 8 (DS p. 29).
    always @(posedge clk_sys)
        if (!rst_n) begin
            clkms <= 2'd0;
            clkps <= 4'd3;
            prr   <= 2'd0;
        end else begin
            if (write && io_addr == PRR)                       prr   <= io_wdata[1:0];
            if (write && io_addr == CLKPSR && ccp_ok)         clkps <= io_wdata[3:0];
            if (write && io_addr == CLKMSR && ccp_ok && io_wdata[1:0] != 2'd3) clkms <= io_wdata[1:0];
        end

    assign io_rdata =
        io_addr == PRR    ? {6'd0, prr}   :
        io_addr == CLKPSR ? {4'd0, clkps} :
        io_addr == CLKMSR ? {6'd0, clkms} : 8'd0;

    // ---- the gates (DS pp. 33-34, Table 8-1) ----
    // Each is u_<name>_gate. The enables come from registers on clk_sys, or from PRR.
    wire en_cpu  = ~sleeping;
    wire en_flash = ~sleeping;
    wire en_io   = ~sleeping || sleep_mode == IDLE;
    wire en_adc  = ~sleeping || sleep_mode == IDLE || sleep_mode == ADC_NR;

    clk_gate u_cpu_gate    (.clk(clk_sys), .en(en_cpu),            .gated(clk_cpu),   .strobe());
    clk_gate u_flash_gate  (.clk(clk_sys), .en(en_flash),          .gated(clk_flash), .strobe());
    clk_gate u_io_gate     (.clk(clk_sys), .en(en_io),             .gated(clk_io),    .strobe());
    clk_gate u_adc_gate    (.clk(clk_sys), .en(en_adc),            .gated(clk_adc),   .strobe());
    clk_gate u_timer_gate  (.clk(clk_sys), .en(en_io & ~prr[0]),   .gated(clk_timer), .strobe());
    clk_gate u_conv_gate   (.clk(clk_sys), .en(en_adc & ~prr[1]),  .gated(clk_conv),  .strobe());
endmodule

`default_nettype wire
