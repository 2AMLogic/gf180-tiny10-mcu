// As tests/ports/tb_mcu.v, with a gate netlist of core_sram in place of the core of rtl/
// and its program store. The port logic and the timer stay rtl/: they are not in the
// netlist. tb_gates.v has the store, and tests/core/tb_core.v the test register.
`default_nettype none

module tb_gates_mcu (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:7]  irq,          // the vectors that have no logic of their own here
    output wire [10:1]  irq_ack,
    input  wire [3:0]   ext,          // what the outside drives onto the pins
    input  wire [3:0]   ext_oe,
    output wire [3:0]   pin           // the levels on the pins
);
    wire [7:0]  io_rdata, io_wdata, port_rdata, timer_rdata, test_rdata;
    wire [2:1]  port_irq;
    wire [6:3]  timer_irq;
    wire [3:0]  pb_out, pb_oe, pb_pue;
    wire        oc0a, oc0b, oc0a_over, oc0b_over;
    wire [10:1] request = {irq[10:7], timer_irq[6:3], port_irq[2:1]};

    // 0x00 to 0x03, 0x0C and 0x10 to 0x15
    wire to_port = io_addr <= 6'h03 || io_addr == 6'h0C
                || (io_addr >= 6'h10 && io_addr <= 6'h15);
    wire to_timer = io_addr >= 6'h22 && io_addr <= 6'h2F;

    assign io_rdata = to_port ? port_rdata : to_timer ? timer_rdata : test_rdata;

    core_sram u_gates (
        .clk(clk), .rst_n(rst_n), .io_rdata(io_rdata), .irq(request), .io_read(io_read),
        .trace_valid(trace_valid),
        .io_addr_0(io_addr[0]),
        .io_addr_1(io_addr[1]),
        .io_addr_2(io_addr[2]),
        .io_addr_3(io_addr[3]),
        .io_addr_4(io_addr[4]),
        .io_addr_5(io_addr[5]),
        .io_wmask_0(io_wmask[0]),
        .io_wmask_1(io_wmask[1]),
        .io_wmask_2(io_wmask[2]),
        .io_wmask_3(io_wmask[3]),
        .io_wmask_4(io_wmask[4]),
        .io_wmask_5(io_wmask[5]),
        .io_wmask_6(io_wmask[6]),
        .io_wmask_7(io_wmask[7]),
        .io_wdata_0(io_wdata[0]),
        .io_wdata_1(io_wdata[1]),
        .io_wdata_2(io_wdata[2]),
        .io_wdata_3(io_wdata[3]),
        .io_wdata_4(io_wdata[4]),
        .io_wdata_5(io_wdata[5]),
        .io_wdata_6(io_wdata[6]),
        .io_wdata_7(io_wdata[7]),
        .irq_ack_1(irq_ack[1]),
        .irq_ack_2(irq_ack[2]),
        .irq_ack_3(irq_ack[3]),
        .irq_ack_4(irq_ack[4]),
        .irq_ack_5(irq_ack[5]),
        .irq_ack_6(irq_ack[6]),
        .irq_ack_7(irq_ack[7]),
        .irq_ack_8(irq_ack[8]),
        .irq_ack_9(irq_ack[9]),
        .irq_ack_10(irq_ack[10]),
        .trace_pc_0(trace_pc[0]),
        .trace_pc_1(trace_pc[1]),
        .trace_pc_2(trace_pc[2]),
        .trace_pc_3(trace_pc[3]),
        .trace_pc_4(trace_pc[4]),
        .trace_pc_5(trace_pc[5]),
        .trace_pc_6(trace_pc[6]),
        .trace_pc_7(trace_pc[7]),
        .trace_pc_8(trace_pc[8])
    );

    timer u_timer (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_read(io_read && to_timer),
        .io_wmask(to_timer ? io_wmask : 8'h00), .io_wdata(io_wdata), .io_rdata(timer_rdata),
        .irq(timer_irq), .irq_ack(irq_ack[6:3]),
        .t0(pin[2]), .icp0(pin[1]),       // T0 is PB2 and ICP0 is PB1 (DS p. 8)
        .oc0a(oc0a), .oc0a_over(oc0a_over), .oc0b(oc0b), .oc0b_over(oc0b_over),
        .events()
    );

    port_b u_port_b (
        .clk(clk), .rst_n(rst_n),
        .io_addr(io_addr), .io_wmask(to_port ? io_wmask : 8'h00), .io_wdata(io_wdata),
        .io_rdata(port_rdata),
        .irq(port_irq), .irq_ack(irq_ack[2:1]), .sleep(1'b0),
        // OC0A is on PB0 and OC0B on PB1 (DS p. 8)
        .pvoe({2'b00, oc0b_over, oc0a_over}), .pvov({2'b00, oc0b, oc0a}),
        .tpi_session(1'b0), .tpi_tx_oe(1'b0), .tpi_tx_data(1'b0),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue), .pb_in(pin)
    );

    pin_model u_pins (
        .out(pb_out), .oe(pb_oe), .pue(pb_pue),
        .ext(ext), .ext_oe(ext_oe), .pin(pin)
    );

    test_port u_port (
        .clk(clk), .addr(io_addr), .read(io_read && !to_port && !to_timer), .rdata(test_rdata),
        .wmask(to_port || to_timer ? 8'h00 : io_wmask), .wdata(io_wdata)
    );
endmodule

`default_nettype wire
