// Clock control, reset, sleep, the watchdog and the supply monitor, joined, and put on
// the peripheral bus. A chip top gives it the oscillator, the watchdog clock, CLKI, the
// analog inputs and the core's bus; it gives back the clocks, the reset, the masked
// interrupt requests and the two strobes of the core.
//
// README.md has the registers and the behaviour. "DS" is data sheet DS40002060A, the
// register summary on p. 157.
`default_nettype none

module sysctrl #(
    parameter TIMEOUT_WDT = 8192,    // of reset_ctrl: the defaults are the documented ones, and a
    parameter WAKE_CLOCKS = 21       // testbench may shorten them to run faster
) (
    input  wire        clk_osc,      // the main oscillator: 48 MHz (DR-0001, decision 1)
    input  wire        clk_wdt,      // the 128 kHz clock, from outside this logic (O2)
    input  wire        clki,         // the clock on the CLKI pin, PB1
    input  wire        por_n,        // power-on reset, asynchronous
    input  wire        reset_pin_n,  // the RESET pin, PB3: low asks for a reset
    input  wire        rst_disbl,    // configuration: the pin is not a reset (#32)
    input  wire        wdton,        // configuration: the watchdog always resets (#32)
    input  wire [2:0]  vlm_trip,     // the analog monitor (O5): bit n is high when the supply is below level n + 1

    // From the core
    input  wire        sleep_instr,  // the core executes SLEEP in this clock
    input  wire        wdr,          // the core executes WDR in this clock

    // Interrupts, as in core: bit n has its vector at word address n (DS p. 45).
    // irq_in carries every request that is not made here: 1 to 7 and 10.
    input  wire [10:1] irq_in,
    output wire [10:1] irq,          // every request, with 8 and 9 from here, and none while CCP ignores them
    input  wire [10:1] irq_ack,      // for one clock: this one is served
    output wire        stall,        // the core is held: the four clocks after a wake

    // Peripheral bus, described in README.md. Only the addresses below answer.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    output wire        rst_n,        // active low, to the core and the peripherals
    output wire        osc_enable,   // to the main oscillator: low in power-down (O11: it has no enable yet)
    output wire        io_stopped,   // the I/O clock is stopped: port_b.v finds pin changes without it

    // The clocks. clk_sys runs always; the others are stopped by the sleep modes and PRR.
    output wire        clk_sys,
    output wire        clk_cpu,
    output wire        clk_flash,
    output wire        clk_io,
    output wire        clk_adc,
    output wire        clk_timer,
    output wire        clk_conv
);
    localparam [1:0] POWER_DOWN = 2'd3;

    wire        ccp_ok, ccp_block;
    wire        sleeping, io_stopped_i;
    wire [1:0]  mode;
    wire        wdt_reset, vlm_reset, wdrf, wdt_irq, vlm_irq;
    wire [7:0]  rdata_wdt, rdata_vlm, rdata_prr, rdata_smcr, rdata_rstflr, rdata_ccp;

    wire pin_n = reset_pin_n | rst_disbl;

    wire [10:1] every_irq = {irq_in[10], vlm_irq, wdt_irq, irq_in[7:1]};

    clock_gen u_clock (
        .clk_osc(clk_osc), .clk_wdt(clk_wdt), .clki(clki),
        .por_n(por_n), .rst_n(rst_n),
        .sleeping(sleeping), .sleep_mode(mode), .ccp_ok(ccp_ok),
        .io_addr(io_addr), .io_rdata(rdata_prr), .io_wmask(io_wmask), .io_wdata(io_wdata),
        .clk_sys(clk_sys), .clk_cpu(clk_cpu), .clk_flash(clk_flash), .clk_io(clk_io),
        .clk_adc(clk_adc), .clk_timer(clk_timer), .clk_conv(clk_conv)
    );

    reset_ctrl #(.TIMEOUT_WDT(TIMEOUT_WDT), .WAKE_CLOCKS(WAKE_CLOCKS)) u_reset (
        .clk(clk_sys), .clk_wdt(clk_wdt), .por_n(por_n),
        .pin_n(pin_n), .wdt_reset(wdt_reset), .vlm_reset(vlm_reset),
        .io_addr(io_addr), .io_rdata(rdata_rstflr), .io_wmask(io_wmask), .io_wdata(io_wdata),
        .rst_n(rst_n), .wdrf(wdrf)
    );

    ccp u_ccp (
        .clk(clk_sys), .rst_n(rst_n),
        .io_addr(io_addr), .io_rdata(rdata_ccp), .io_wmask(io_wmask), .io_wdata(io_wdata),
        .ccp_ok(ccp_ok), .ccp_block(ccp_block)
    );

    sleep_ctrl u_sleep (
        .clk(clk_sys), .rst_n(rst_n),
        .io_addr(io_addr), .io_rdata(rdata_smcr), .io_wmask(io_wmask), .io_wdata(io_wdata),
        .sleep_instr(sleep_instr), .irq(every_irq),
        .sleeping(sleeping), .mode(mode), .io_stopped(io_stopped_i), .stall(stall)
    );

    watchdog u_watchdog (
        .clk(clk_sys), .clk_wdt(clk_wdt), .por_n(por_n), .rst_n(rst_n),
        .wdr(wdr), .wdton(wdton), .wdrf(wdrf), .ccp_ok(ccp_ok),
        .irq_ack(irq_ack[8]), .irq(wdt_irq), .wdt_reset(wdt_reset),
        .io_addr(io_addr), .io_rdata(rdata_wdt), .io_wmask(io_wmask), .io_wdata(io_wdata)
    );

    vlm u_vlm (
        .clk(clk_sys), .rst_n(rst_n), .vlm_trip(vlm_trip),
        .irq(vlm_irq), .vlm_reset(vlm_reset),
        .io_addr(io_addr), .io_rdata(rdata_vlm), .io_wmask(io_wmask), .io_wdata(io_wdata)
    );

    // The requests the core sees: none in the four clocks after the signature (DS p. 21).
    // A request that is up then is seen in the clock after, and served at the first
    // instruction boundary the core's own rule allows.
    assign irq = every_irq & {10{~ccp_block}};

    assign io_rdata =
        io_addr == 6'h31 ? rdata_wdt   :
        io_addr == 6'h34 ? rdata_vlm   :
        (io_addr == 6'h35 || io_addr == 6'h36 || io_addr == 6'h37) ? rdata_prr :
        io_addr == 6'h3A ? rdata_smcr  :
        io_addr == 6'h3B ? rdata_rstflr :
        io_addr == 6'h3C ? rdata_ccp   : 8'd0;

    // The oscillator is asked to stop only in power-down. A reset starts it again: the
    // pin has to work with the clock stopped (DS p. 37).
    assign osc_enable = ~(sleeping && mode == POWER_DOWN) | ~por_n | ~pin_n | wdt_reset | vlm_reset;

    assign io_stopped = io_stopped_i;
endmodule

`default_nettype wire
