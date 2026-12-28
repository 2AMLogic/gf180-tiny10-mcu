// The port logic alone, on a bus that cocotb drives, with the pins modelled.
`default_nettype none

module tb_ports (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [5:0] io_addr,
    input  wire [7:0] io_wmask,
    input  wire [7:0] io_wdata,
    output wire [7:0] io_rdata,
    output wire [2:1] irq,
    input  wire [2:1] irq_ack,
    input  wire       sleep,        // the I/O clock is stopped: find pin changes without it
    input  wire [3:0] ext,         // what the outside drives onto the pins
    input  wire [3:0] ext_oe,
    input  wire [3:0] din_dis,      // DIDR0 of the ADC: these digital input buffers are off
    input  wire [3:0] pvoe,        // an alternate function that overrides PORTB on a pin
    input  wire [3:0] pvov,        // and the value it puts there
    input  wire       tpi_session, // the programming port has PB0, and PB1 and PB3 are inputs
    input  wire       tpi_tx_oe,
    input  wire       tpi_tx_data,
    output wire [3:0] pin,         // the levels on the pins
    output wire [1:0] events,      // INTF0 and PCIF0 rose in this clock
    output wire [3:0] pb_out,
    output wire [3:0] pb_oe,
    output wire [3:0] pb_pue
);
    port_b u_port_b (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_wmask(io_wmask), .io_wdata(io_wdata), .io_rdata(io_rdata),
        .irq(irq), .irq_ack(irq_ack), .sleep(sleep),
        .din_dis(din_dis), .events(events),
        .pvoe(pvoe), .pvov(pvov),
        .tpi_session(tpi_session), .tpi_tx_oe(tpi_tx_oe), .tpi_tx_data(tpi_tx_data),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue), .pb_in(pin)
    );

    pin_model u_pins (
        .out(pb_out), .oe(pb_oe), .pue(pb_pue),
        .ext(ext), .ext_oe(ext_oe), .pin(pin)
    );
endmodule

`default_nettype wire
