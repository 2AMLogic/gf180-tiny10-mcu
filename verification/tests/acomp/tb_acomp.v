// The control of the analog comparator with the model of the comparator, and the timer,
// whose input capture the comparator can trigger. Each answers its own I/O addresses
// (DS40002060A p. 157): ACSR is 0x1F, the timer 0x22 to 0x2F. The comparator is strobed by
// clk, the I/O clock.
`default_nettype none

module tb_acomp (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [5:0]  io_addr,
    input  wire        io_read,
    output wire [7:0]  io_rdata,
    input  wire [7:0]  io_wmask,
    input  wire [7:0]  io_wdata,
    output wire [7:1]  irq,          // 7 the comparator, 3 to 6 the timer
    input  wire [7:1]  irq_ack,
    input  wire        above,        // what the comparator decides: AIN0 is above AIN1
    output wire        ac_en,        // its bias is on
    output wire        aco,          // the synchronised output, to the timer
    output wire        acic,         // ACIC, to the timer
    output wire        events        // for the ADC: ACI rose in this clock
);
    wire       ac_out;
    wire [7:0] acomp_rdata, timer_rdata;
    wire [6:3] timer_irq;
    wire       to_timer = io_addr >= 6'h22 && io_addr <= 6'h2F;

    assign io_rdata = to_timer ? timer_rdata : acomp_rdata;

    acomp u_acomp (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_read(io_read && !to_timer), .io_rdata(acomp_rdata),
        .io_wmask(to_timer ? 8'h00 : io_wmask), .io_wdata(io_wdata),
        .irq(irq[7]), .irq_ack(irq_ack[7]),
        .ac_en(ac_en), .ac_out(ac_out),
        .acic(acic), .aco(aco), .events(events)
    );

    comparator_dut u_comparator (
        .vinp(1'b0), .vinn(1'b0), .clk(clk), .ibias(ac_en), .dout(ac_out), .doutb(),
        .vdd(1'b0), .vss(1'b0), .above(above)
    );

    timer u_timer (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_read(io_read && to_timer),
        .io_wmask(to_timer ? io_wmask : 8'h00), .io_wdata(io_wdata), .io_rdata(timer_rdata),
        .irq(timer_irq), .irq_ack(irq_ack[6:3]),
        .t0(1'b0), .icp0(1'b0), .acic(acic), .aco(aco),
        .oc0a(), .oc0a_over(), .oc0b(), .oc0b_over(), .events()
    );

    assign irq[6:3] = timer_irq;
endmodule

`default_nettype wire
