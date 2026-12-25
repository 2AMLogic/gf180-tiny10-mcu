// The top of the pre-layout static timing of the programming logic and the handover
// (flow/sta_program.py, DR-0007). Timing only: it is not a chip top. It joins the
// programming port, the switch, port B, the core and the program SRAM as
// rtl/README.md says they are joined.
//
// rtl/ has no module that joins run_n to sysctrl.v (#33). The join here is the AND
// that DR-0007 asks of the reset block; sys_rst_n stands for that block's own reset.
// The system clock is one port, without the selects, dividers and gates of
// clock_gen.v. No pad cell is chosen, so a pin is a port.
`default_nettype none

module program_top (
    input  wire        clk,          // the system clock
    input  wire        por_n,
    input  wire        sys_rst_n,    // the reset block's own reset
    // the pins of port B
    input  wire        tpidata_in,   // PB0
    input  wire        tpiclk,       // PB1
    input  wire        pb2_in,
    input  wire        rst_pin_n,    // PB3
    output wire [3:0]  pb_out,
    output wire [3:0]  pb_oe,
    output wire [3:0]  pb_pue,
    // what comes from blocks that are not here
    input  wire        sleep,
    input  wire [3:0]  pvoe,
    input  wire [3:0]  pvov,
    input  wire        stall,
    input  wire [10:3] irq_other,
    // what goes to them
    output wire [7:0]  cfg_byte,
    output wire [7:0]  calibration,
    output wire        cal_valid,
    output wire [10:1] irq_ack,
    output wire        core_sleep,
    output wire        core_wdr,
    output wire        trace_valid,
    output wire [8:0]  trace_pc
);
    wire        session, loaded, run_n, data_oe, data_out;
    wire        ld_cen, ld_gwen, core_cen, sram_clk, sram_cen, sram_gwen, io_read;
    wire [31:0] ld_wen, ld_data, ld_q, core_q, sram_wen, sram_data, sram_q;
    wire [7:0]  ld_addr, core_addr, sram_addr, nvm_byte, io_rdata, io_wmask, io_wdata;
    wire [9:0]  nvm_addr;
    wire [5:0]  io_addr;
    wire [2:1]  pin_irq;

    wire chip_rst_n = sys_rst_n & run_n;

    tpi u_tpi (
        .clk(tpiclk), .por_n(por_n), .rst_pin_n(rst_pin_n), .data_in(tpidata_in),
        .data_oe(data_oe), .data_out(data_out), .session(session),
        .mem_cen(ld_cen), .mem_gwen(ld_gwen), .mem_wen(ld_wen), .mem_addr(ld_addr),
        .mem_data(ld_data), .mem_q(ld_q),
        .core_addr(nvm_addr), .core_byte(nvm_byte),
        .cfg_byte(cfg_byte), .calibration(calibration), .cal_valid(cal_valid), .loaded(loaded)
    );

    sram_port u_switch (
        .clk(clk), .por_n(por_n), .session(session), .ld_loaded(loaded),
        .core_cen(core_cen), .core_addr(core_addr), .core_q(core_q),
        .ld_clk(tpiclk), .ld_cen(ld_cen), .ld_gwen(ld_gwen), .ld_wen(ld_wen),
        .ld_addr(ld_addr), .ld_data(ld_data), .ld_q(ld_q),
        .sram_clk(sram_clk), .sram_cen(sram_cen), .sram_gwen(sram_gwen), .sram_wen(sram_wen),
        .sram_addr(sram_addr), .sram_data(sram_data), .sram_q(sram_q),
        .run_n(run_n)
    );

    sram_256x32 program_memory (
        .CLK(sram_clk), .CEN(sram_cen), .GWEN(sram_gwen), .A(sram_addr),
        .WEN(sram_wen), .D(sram_data), .Q(sram_q)
    );

    core u_core (
        .clk(clk), .rst_n(chip_rst_n),
        .prog_cen(core_cen), .prog_addr(core_addr), .prog_q(core_q),
        .nvm_addr(nvm_addr), .nvm_rdata(nvm_byte),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq({irq_other, pin_irq}), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(stall), .sleep(core_sleep), .wdr(core_wdr)
    );

    port_b u_port_b (
        .clk(clk), .rst_n(chip_rst_n),
        .io_addr(io_addr), .io_wmask(io_wmask), .io_wdata(io_wdata), .io_rdata(io_rdata),
        .irq(pin_irq), .irq_ack(irq_ack[2:1]),
        .sleep(sleep), .pvoe(pvoe), .pvov(pvov),
        .din_dis(4'd0), .events(),
        .tpi_session(session), .tpi_tx_oe(data_oe), .tpi_tx_data(data_out),
        .pb_out(pb_out), .pb_oe(pb_oe), .pb_pue(pb_pue),
        .pb_in({rst_pin_n, pb2_in, tpiclk, tpidata_in})
    );
endmodule

`default_nettype wire
