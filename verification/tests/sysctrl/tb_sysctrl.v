// sysctrl alone: clock control, reset, sleep, the watchdog and the supply monitor, on the
// clocks and the inputs a chip top gives them. The bus, the requests and the pins are
// cocotb's: there is no core, so sleep_instr and wdr are driven as the core would.
`default_nettype none

module tb_sysctrl #(
    parameter TIMEOUT_WDT = 8192,
    parameter WAKE_CLOCKS = 21
) (
    input  wire        clk_osc,
    input  wire        clk_wdt,
    input  wire        clki,
    input  wire        por_n,
    input  wire        reset_pin_n,
    input  wire        rst_disbl,
    input  wire        wdton,
    input  wire [2:0]  vlm_trip,
    input  wire        sleep_instr,
    input  wire        wdr,
    input  wire [10:1] irq_in,
    input  wire [10:1] irq_ack,
    input  wire [5:0]  io_addr,
    input  wire [7:0]  io_wmask,
    input  wire [7:0]  io_wdata,
    output wire [7:0]  io_rdata,
    output wire [10:1] irq,
    output wire        stall,
    output wire        rst_n,
    output wire        osc_enable,
    output wire        io_stopped,
    output wire        clk_sys,
    output wire        clk_cpu,
    output wire        clk_flash,
    output wire        clk_io,
    output wire        clk_adc,
    output wire        clk_timer,
    output wire        clk_conv
);
    sysctrl #(.TIMEOUT_WDT(TIMEOUT_WDT), .WAKE_CLOCKS(WAKE_CLOCKS)) u_sysctrl (
        .clk_osc(clk_osc), .clk_wdt(clk_wdt), .clki(clki),
        .por_n(por_n), .reset_pin_n(reset_pin_n), .rst_disbl(rst_disbl), .wdton(wdton),
        .vlm_trip(vlm_trip),
        .sleep_instr(sleep_instr), .wdr(wdr),
        .irq_in(irq_in), .irq(irq), .irq_ack(irq_ack),
        .stall(stall),
        .io_addr(io_addr), .io_rdata(io_rdata), .io_wmask(io_wmask), .io_wdata(io_wdata),
        .rst_n(rst_n), .osc_enable(osc_enable), .io_stopped(io_stopped),
        .clk_sys(clk_sys), .clk_cpu(clk_cpu), .clk_flash(clk_flash), .clk_io(clk_io),
        .clk_adc(clk_adc), .clk_timer(clk_timer), .clk_conv(clk_conv)
    );
endmodule

`default_nettype wire
