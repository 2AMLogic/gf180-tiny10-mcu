// The ADC: its control, the sequencer sar_ctrl_a and the model of the analog block, wired
// as the chip wires them (rtl/README.md, The ADC). The bus, the trigger sources and the
// input are cocotb's.
`default_nettype none

module tb_adc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [5:0]  io_addr,
    input  wire        io_read,
    output wire [7:0]  io_rdata,
    input  wire [7:0]  io_wmask,
    input  wire [7:0]  io_wdata,
    output wire        irq,
    input  wire        irq_ack,
    input  wire [3:0]  timer_events,   // timer.v's events
    input  wire [1:0]  port_events,    // port_b.v's events
    input  wire        acomp_event,    // acomp.v's event
    output wire [3:0]  didr,           // to the port logic
    output wire [1:0]  channel,        // to the analog multiplexer
    output wire        adc_en,         // to the analog block: ADEN
    output wire        sample,         // the top-plate switch: it samples while high
    output wire        sar_clk,        // the sequencer's clock
    input  wire [11:0] vinp_code,      // the input, in units of V_REF / 4096 (models/adc_block.v)
    input  wire [11:0] vinn_code
);
    wire        start, cmpclk;
    wire [9:1]  c;
    wire        dout, sel_in, tp_gn;
    wire rel_256_p, hi_256_p, lo_256_p, rel_128_p, hi_128_p, lo_128_p,
         rel_64_p, hi_64_p, lo_64_p, rel_32_p, hi_32_p, lo_32_p,
         rel_16_p, hi_16_p, lo_16_p, rel_8_p, hi_8_p, lo_8_p,
         rel_4_p, hi_4_p, lo_4_p, rel_2_p, hi_2_p, lo_2_p,
         rel_1_p, hi_1_p, lo_1_p, rel_256_n, hi_256_n, lo_256_n,
         rel_128_n, hi_128_n, lo_128_n, rel_64_n, hi_64_n, lo_64_n,
         rel_32_n, hi_32_n, lo_32_n, rel_16_n, hi_16_n, lo_16_n,
         rel_8_n, hi_8_n, lo_8_n, rel_4_n, hi_4_n, lo_4_n,
         rel_2_n, hi_2_n, lo_2_n, rel_1_n, hi_1_n, lo_1_n;

    adc_ctrl u_adc (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(irq), .irq_ack(irq_ack),
        .timer_events(timer_events), .port_events(port_events), .acomp_event(acomp_event),
        .didr(didr),
        .channel(channel), .adc_en(adc_en),
        .sar_start(start), .sar_clk(sar_clk), .cmp_clk(cmpclk), .sar_c(c)
    );

    // Single ended: mode is 0, the n-side switches stay released, and the result is the
    // 10 bits of c9..c0, rounded to 8 in adc_ctrl.v (DR-0008).
    sar_ctrl_a u_sar (
        .clk(sar_clk), .start(start), .mode(1'b0), .cmp(dout),
        .samp_tp_n(tp_gn), .sel_in_n(sel_in), .drdy(),
        .c9(c[9]), .c8(c[8]), .c7(c[7]), .c6(c[6]), .c5(c[5]), .c4(c[4]), .c3(c[3]), .c2(c[2]),
        .c1(c[1]), .c0(),
        .rel_n_256p(rel_256_p), .sel_hi_n_256p(hi_256_p), .sel_lo_n_256p(lo_256_p),
        .rel_n_128p(rel_128_p), .sel_hi_n_128p(hi_128_p), .sel_lo_n_128p(lo_128_p),
        .rel_n_64p(rel_64_p), .sel_hi_n_64p(hi_64_p), .sel_lo_n_64p(lo_64_p),
        .rel_n_32p(rel_32_p), .sel_hi_n_32p(hi_32_p), .sel_lo_n_32p(lo_32_p),
        .rel_n_16p(rel_16_p), .sel_hi_n_16p(hi_16_p), .sel_lo_n_16p(lo_16_p),
        .rel_n_8p(rel_8_p), .sel_hi_n_8p(hi_8_p), .sel_lo_n_8p(lo_8_p),
        .rel_n_4p(rel_4_p), .sel_hi_n_4p(hi_4_p), .sel_lo_n_4p(lo_4_p),
        .rel_n_2p(rel_2_p), .sel_hi_n_2p(hi_2_p), .sel_lo_n_2p(lo_2_p),
        .rel_n_1p(rel_1_p), .sel_hi_n_1p(hi_1_p), .sel_lo_n_1p(lo_1_p),
        .rel_n_256n(rel_256_n), .sel_hi_n_256n(hi_256_n), .sel_lo_n_256n(lo_256_n),
        .rel_n_128n(rel_128_n), .sel_hi_n_128n(hi_128_n), .sel_lo_n_128n(lo_128_n),
        .rel_n_64n(rel_64_n), .sel_hi_n_64n(hi_64_n), .sel_lo_n_64n(lo_64_n),
        .rel_n_32n(rel_32_n), .sel_hi_n_32n(hi_32_n), .sel_lo_n_32n(lo_32_n),
        .rel_n_16n(rel_16_n), .sel_hi_n_16n(hi_16_n), .sel_lo_n_16n(lo_16_n),
        .rel_n_8n(rel_8_n), .sel_hi_n_8n(hi_8_n), .sel_lo_n_8n(lo_8_n),
        .rel_n_4n(rel_4_n), .sel_hi_n_4n(hi_4_n), .sel_lo_n_4n(lo_4_n),
        .rel_n_2n(rel_2_n), .sel_hi_n_2n(hi_2_n), .sel_lo_n_2n(lo_2_n),
        .rel_n_1n(rel_1_n), .sel_hi_n_1n(hi_1_n), .sel_lo_n_1n(lo_1_n)
    );

    adc_block u_block (
        .cmpclk(cmpclk), .dout(dout), .doutb(),
        .sel_in(sel_in), .tp_gn(tp_gn),
        .rel_256_p(rel_256_p), .hi_256_p(hi_256_p), .lo_256_p(lo_256_p), .rel_128_p(rel_128_p),
        .hi_128_p(hi_128_p), .lo_128_p(lo_128_p), .rel_64_p(rel_64_p), .hi_64_p(hi_64_p),
        .lo_64_p(lo_64_p), .rel_32_p(rel_32_p), .hi_32_p(hi_32_p), .lo_32_p(lo_32_p),
        .rel_16_p(rel_16_p), .hi_16_p(hi_16_p), .lo_16_p(lo_16_p), .rel_8_p(rel_8_p),
        .hi_8_p(hi_8_p), .lo_8_p(lo_8_p), .rel_4_p(rel_4_p), .hi_4_p(hi_4_p),
        .lo_4_p(lo_4_p), .rel_2_p(rel_2_p), .hi_2_p(hi_2_p), .lo_2_p(lo_2_p),
        .rel_1_p(rel_1_p), .hi_1_p(hi_1_p), .lo_1_p(lo_1_p), .rel_256_n(rel_256_n),
        .hi_256_n(hi_256_n), .lo_256_n(lo_256_n), .rel_128_n(rel_128_n), .hi_128_n(hi_128_n),
        .lo_128_n(lo_128_n), .rel_64_n(rel_64_n), .hi_64_n(hi_64_n), .lo_64_n(lo_64_n),
        .rel_32_n(rel_32_n), .hi_32_n(hi_32_n), .lo_32_n(lo_32_n), .rel_16_n(rel_16_n),
        .hi_16_n(hi_16_n), .lo_16_n(lo_16_n), .rel_8_n(rel_8_n), .hi_8_n(hi_8_n),
        .lo_8_n(lo_8_n), .rel_4_n(rel_4_n), .hi_4_n(hi_4_n), .lo_4_n(lo_4_n),
        .rel_2_n(rel_2_n), .hi_2_n(hi_2_n), .lo_2_n(lo_2_n), .rel_1_n(rel_1_n),
        .hi_1_n(hi_1_n), .lo_1_n(lo_1_n),
        .pinp(1'b0), .pinn(1'b0), .vref(1'b0), .vcm(1'b0), .vdd(1'b0), .vss(1'b0),
        .ibias(adc_en),
        .vinp_code(vinp_code), .vinn_code(vinn_code)
    );

    assign sample = tp_gn;
endmodule

`default_nettype wire
