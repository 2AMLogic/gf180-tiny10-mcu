// adc_ctrl.v and the sequencer sar_ctrl_a wired as tests/adc/tb_adc.v wires them, without
// the analog block: the top that flow/sta_adc.py synthesizes and times (DR-0008).
`default_nettype none

module adc_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [5:0]  io_addr,
    input  wire        io_read,
    output wire [7:0]  io_rdata,
    input  wire [7:0]  io_wmask,
    input  wire [7:0]  io_wdata,
    output wire        irq,
    input  wire        irq_ack,
    input  wire [3:0]  timer_events,
    input  wire [1:0]  port_events,
    input  wire        acomp_event,
    output wire [3:0]  didr,
    output wire [1:0]  channel,
    output wire        adc_en,
    output wire        sar_clk,
    output wire        cmpclk,         // to the analog block
    input  wire        dout,           // the comparator's decision
    output wire        sel_in,
    output wire        tp_gn,
    output wire        rel_256_p,
    output wire        hi_256_p,
    output wire        lo_256_p,
    output wire        rel_128_p,
    output wire        hi_128_p,
    output wire        lo_128_p,
    output wire        rel_64_p,
    output wire        hi_64_p,
    output wire        lo_64_p,
    output wire        rel_32_p,
    output wire        hi_32_p,
    output wire        lo_32_p,
    output wire        rel_16_p,
    output wire        hi_16_p,
    output wire        lo_16_p,
    output wire        rel_8_p,
    output wire        hi_8_p,
    output wire        lo_8_p,
    output wire        rel_4_p,
    output wire        hi_4_p,
    output wire        lo_4_p,
    output wire        rel_2_p,
    output wire        hi_2_p,
    output wire        lo_2_p,
    output wire        rel_1_p,
    output wire        hi_1_p,
    output wire        lo_1_p,
    output wire        rel_256_n,
    output wire        hi_256_n,
    output wire        lo_256_n,
    output wire        rel_128_n,
    output wire        hi_128_n,
    output wire        lo_128_n,
    output wire        rel_64_n,
    output wire        hi_64_n,
    output wire        lo_64_n,
    output wire        rel_32_n,
    output wire        hi_32_n,
    output wire        lo_32_n,
    output wire        rel_16_n,
    output wire        hi_16_n,
    output wire        lo_16_n,
    output wire        rel_8_n,
    output wire        hi_8_n,
    output wire        lo_8_n,
    output wire        rel_4_n,
    output wire        hi_4_n,
    output wire        lo_4_n,
    output wire        rel_2_n,
    output wire        hi_2_n,
    output wire        lo_2_n,
    output wire        rel_1_n,
    output wire        hi_1_n,
    output wire        lo_1_n
);
    wire        start;
    wire [9:1]  c;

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
endmodule

`default_nettype wire
