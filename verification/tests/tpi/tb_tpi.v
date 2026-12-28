// The programming port, the memory switch and the core, for the tests of the port.
//
// The core runs on clk, which a test may stop. The programmer drives PB0 (TPIDATA),
// PB1 (TPICLK) and PB3 (RESET) through ext, as it would the pins; pin_model.v
// stands in for the pads. The testbench keeps no state: sram_port.v holds the core,
// and tpi.v drives PB0 through the override inputs of port_b.v.
`default_nettype none

module tb_tpi (
    input  wire        clk,          // the system clock
    input  wire        por_n,        // power-on reset, asynchronous
    input  wire [3:0]  ext,          // what the outside drives onto the pins
    input  wire [3:0]  ext_oe,
    output wire [3:0]  pin,          // the levels on the pins
    output wire [3:0]  pb_out,
    output wire [3:0]  pb_oe,
    output wire [3:0]  pb_pue,
    output wire        trace_valid,
    output wire [8:0]  trace_pc,
    output wire [5:0]  io_addr,
    output wire        io_read,
    output wire [7:0]  io_wmask,
    output wire [7:0]  io_wdata,
    output wire        session,      // the port is enabled
    output wire        run_n,        // what the switch says to the core
    output wire        loader,       // the memory clock is the programmer's
    output wire        sram_clk,
    output wire        sram_cen,
    output wire        sram_gwen,
    output wire [7:0]  sram_addr,
    output wire [31:0] sram_data,
    output wire [31:0] sram_wen,
    output wire [7:0]  cfg_byte,     // the configuration byte
    output wire [7:0]  calibration,
    output wire        cal_valid
);
    wire        core_cen;
    wire [7:0]  core_addr;
    wire        mem_cen, mem_gwen;
    wire [31:0] mem_wen;
    wire [7:0]  mem_addr;
    wire [31:0] mem_data;
    wire [31:0] sram_q;
    wire [31:0] core_q, ld_q;   // the two sides of the switch: they must not drive sram_q
    wire        loaded;
    wire        data_oe, data_out;
    wire [9:0]  nvm_addr;
    wire [7:0]  nvm_rdata;
    wire [7:0]  io_rdata, port_rdata;
    wire [2:1]  port_irq;

    // The port and its registers
    tpi #(.SIGNATURE(24'hC3_A5_5A)) u_tpi (
        .clk(pin[1]), .por_n(por_n), .rst_pin_n(pin[3]),
        .data_in(pin[0]), .data_oe(data_oe), .data_out(data_out),
        .session(session),
        .mem_cen(mem_cen), .mem_gwen(mem_gwen), .mem_wen(mem_wen),
        .mem_addr(mem_addr), .mem_data(mem_data), .mem_q(ld_q),
        .core_addr(nvm_addr), .core_byte(nvm_rdata),
        .cfg_byte(cfg_byte), .calibration(calibration), .cal_valid(cal_valid),
        .loaded(loaded)
    );

    // The one memory port
    sram_port u_port (
        .clk(clk), .por_n(por_n), .session(session), .ld_loaded(loaded),
        .core_cen(core_cen), .core_addr(core_addr), .core_q(core_q),
        .ld_clk(pin[1]), .ld_cen(mem_cen), .ld_gwen(mem_gwen), .ld_wen(mem_wen),
        .ld_addr(mem_addr), .ld_data(mem_data), .ld_q(ld_q),
        .sram_clk(sram_clk), .sram_cen(sram_cen), .sram_gwen(sram_gwen),
        .sram_wen(sram_wen), .sram_addr(sram_addr), .sram_data(sram_data), .sram_q(sram_q),
        .run_n(run_n)
    );
    assign loader = u_port.ld_open;

    // The program store, with the pins of the macro
    prog_sram u_prog (
        .CLK(sram_clk), .CEN(sram_cen), .GWEN(sram_gwen), .WEN(sram_wen),
        .A(sram_addr), .D(sram_data), .Q(sram_q)
    );

    pin_model u_pins (
        .out(pb_out), .oe(pb_oe), .pue(pb_pue), .ext(ext), .ext_oe(ext_oe), .pin(pin)
    );

    // The core, held by the switch
    core u_core (
        .clk(clk), .rst_n(run_n),
        .prog_cen(core_cen), .prog_addr(core_addr), .prog_q(core_q),
        .nvm_addr(nvm_addr), .nvm_rdata(nvm_rdata),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq({10{1'b0}}), .irq_ack(),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(1'b0), .sleep(), .wdr()
    );

    // The port logic: it gives PB0 to the programming port during a session
    wire to_port = io_addr <= 6'h03 || io_addr == 6'h0C
                || (io_addr >= 6'h10 && io_addr <= 6'h15);
    port_b u_port_b (
        .clk(clk), .rst_n(run_n),
        .io_addr(io_addr), .io_wmask(to_port ? io_wmask : 8'h00), .io_wdata(io_wdata),
        .io_rdata(port_rdata),
        .irq(port_irq), .irq_ack(2'b00), .sleep(1'b0),
        .din_dis(4'd0), .events(),
        .pvoe(4'd0), .pvov(4'd0),
        .tpi_session(session), .tpi_tx_oe(data_oe), .tpi_tx_data(data_out),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue), .pb_in(pin)
    );
    assign io_rdata = to_port ? port_rdata : 8'h00;
endmodule

`default_nettype wire
