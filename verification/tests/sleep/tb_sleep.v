// The core with clock control, the port logic and the timer, on the behavioral program
// store, wired as a chip top wires them. sysctrl makes the clocks: the core runs on
// clk_cpu, the store on clk_flash, the port on clk_io and the timer on clk_timer. Each
// answers its own I/O addresses (DS40002060A p. 157), and a test register sits at every
// other one; test_port is in tests/core/tb_core.v. RESET is PB3, CLKI is PB1 (DS p. 8).
`default_nettype none

module tb_sleep #(
    parameter TIMEOUT_WDT = 8192,
    parameter WAKE_CLOCKS = 21
) (
    input  wire         clk_osc,
    input  wire         clk_wdt,
    input  wire         clki,
    input  wire         por_n,
    input  wire         wdton,
    input  wire [2:0]   vlm_trip,
    input  wire [10:7]  irq,          // the vectors that have no logic of their own here: 7 and 10
    input  wire [3:0]   ext,          // what the outside drives onto the pins
    input  wire [3:0]   ext_oe,
    output wire         pin3_n,       // PB3 as the pad gives it: the RESET pin
    output wire [3:0]   pin,          // the levels on the pins
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    output wire [7:0]   io_wdata,
    output wire [10:1]  irq_ack,
    output wire [10:1]  requests,     // every request, as the core sees it
    output wire         rst_n,
    output wire         stall,
    output wire         osc_enable,
    output wire         clk_sys,
    output wire         clk_cpu,
    output wire         clk_flash,
    output wire         clk_io,
    output wire         clk_adc,
    output wire [255:0] ram,          // data RAM, 0x0040 in bits 7:0
    output wire [487:0] io            // the test registers, I/O address 0 in bits 7:0
);
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;
    wire [7:0]  io_rdata, port_rdata, timer_rdata, ctrl_rdata, test_rdata;
    wire [2:1]  port_irq;
    wire [6:3]  timer_irq;
    wire [3:0]  pb_out, pb_oe, pb_pue;
    wire        oc0a, oc0b, oc0a_over, oc0b_over;
    wire        clk_timer, sleep_instr, wdr;

    assign pin3_n = pin[3];

    // 0x00 to 0x03, 0x0C and 0x10 to 0x15: the port. 0x22 to 0x2F: the timer. 0x31, 0x34 to
    // 0x37 and 0x3A to 0x3C: sysctrl.
    wire to_port  = io_addr <= 6'h03 || io_addr == 6'h0C
                 || (io_addr >= 6'h10 && io_addr <= 6'h15);
    wire to_timer = io_addr >= 6'h22 && io_addr <= 6'h2F;
    wire to_ctrl  = io_addr == 6'h31 || (io_addr >= 6'h34 && io_addr <= 6'h37)
                 || (io_addr >= 6'h3A && io_addr <= 6'h3C);

    assign io_rdata = to_port ? port_rdata : to_timer ? timer_rdata :
                      to_ctrl ? ctrl_rdata : test_rdata;

    sysctrl #(.TIMEOUT_WDT(TIMEOUT_WDT), .WAKE_CLOCKS(WAKE_CLOCKS)) u_sysctrl (
        .clk_osc(clk_osc), .clk_wdt(clk_wdt), .clki(clki),
        .por_n(por_n), .reset_pin_n(pin[3]), .rst_disbl(1'b0), .wdton(wdton),
        .vlm_trip(vlm_trip),
        .sleep_instr(sleep_instr), .wdr(wdr),
        .irq_in({irq[10:7], timer_irq, port_irq}), .irq(requests), .irq_ack(irq_ack),
        .stall(stall),
        .io_addr(io_addr), .io_rdata(ctrl_rdata), .io_wmask(to_ctrl ? io_wmask : 8'h00),
        .io_wdata(io_wdata),
        .rst_n(rst_n), .osc_enable(osc_enable), .io_stopped(),
        .clk_sys(clk_sys), .clk_cpu(clk_cpu), .clk_flash(clk_flash), .clk_io(clk_io),
        .clk_adc(clk_adc), .clk_timer(clk_timer), .clk_conv()
    );

    core u_core (
        .clk(clk_cpu), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .nvm_addr(), .nvm_rdata(8'h00),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(requests), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(stall), .sleep(sleep_instr), .wdr(wdr)
    );

    prog_sram u_prog (
        .CLK(clk_flash), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );

    timer u_timer (
        .clk(clk_timer), .rst_n(rst_n),
        .io_addr(io_addr), .io_read(io_read && to_timer),
        .io_wmask(to_timer ? io_wmask : 8'h00), .io_wdata(io_wdata), .io_rdata(timer_rdata),
        .irq(timer_irq), .irq_ack(irq_ack[6:3]),
        .t0(pin[2]), .icp0(pin[1]),
        .acic(1'b0), .aco(1'b0),
        .oc0a(oc0a), .oc0a_over(oc0a_over), .oc0b(oc0b), .oc0b_over(oc0b_over),
        .events()
    );

    port_b u_port_b (
        .clk(clk_io), .rst_n(rst_n),
        .io_addr(io_addr), .io_wmask(to_port ? io_wmask : 8'h00), .io_wdata(io_wdata),
        .io_rdata(port_rdata),
        .irq(port_irq), .irq_ack(irq_ack[2:1]),
        .pvoe({2'b00, oc0b_over, oc0a_over}), .pvov({2'b00, oc0b, oc0a}),
        .sleep(u_sysctrl.io_stopped),
        .din_dis(4'd0), .events(),
        .tpi_session(1'b0), .tpi_tx_oe(1'b0), .tpi_tx_data(1'b0),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue), .pb_in(pin)
    );

    pin_model u_pins (
        // PB3 is the RESET pin here: the pad pulls it up, whatever PUEB says.
        .out(pb_out), .oe(pb_oe), .pue(pb_pue | 4'b1000),
        .ext(ext), .ext_oe(ext_oe), .pin(pin)
    );

    test_port u_port (
        .clk(clk_cpu), .addr(io_addr), .read(io_read && !to_port && !to_timer && !to_ctrl),
        .rdata(test_rdata),
        .wmask(to_port || to_timer || to_ctrl ? 8'h00 : io_wmask), .wdata(io_wdata)
    );

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : g_ram
            assign ram[8*i +: 8] = u_core.u_data.u_ram.mem[i];
        end
        for (i = 0; i < 61; i = i + 1) begin : g_io
            assign io[8*i +: 8] = u_port.mem[i];
        end
    endgenerate
endmodule

`default_nettype wire
