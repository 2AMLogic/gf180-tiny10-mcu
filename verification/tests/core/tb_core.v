// The core on the behavioral program store, with a test register at every
// address of the peripheral bus.
`default_nettype none

module tb_core (
    input  wire         clk,
    input  wire         rst_n,
    output wire         trace_valid,
    output wire [8:0]   trace_pc,
    output wire [5:0]   io_addr,
    output wire         io_read,
    output wire [7:0]   io_wmask,
    input  wire [10:1]  irq,
    output wire [10:1]  irq_ack,
    output wire [255:0] ram,         // data RAM, 0x0040 in bits 7:0
    output wire [487:0] io           // the test registers, I/O address 0 in bits 7:0
);
    // This bench has no programming port and no separate power-on reset: the
    // lock, configuration, calibration and signature bytes are the registers of
    // nvm_regs.v, and rst_n clears them. A test sets them through u_nvm.
    wire        prog_cen;
    wire [7:0]  prog_addr;
    wire [31:0] prog_q;
    wire [7:0]  io_rdata, io_wdata;
    wire [9:0]  nvm_addr;
    wire [7:0]  nvm_rdata;

    core u_core (
        .clk(clk), .rst_n(rst_n),
        .prog_cen(prog_cen), .prog_addr(prog_addr), .prog_q(prog_q),
        .nvm_addr(nvm_addr), .nvm_rdata(nvm_rdata),
        .io_addr(io_addr), .io_read(io_read), .io_rdata(io_rdata),
        .io_wmask(io_wmask), .io_wdata(io_wdata),
        .irq(irq), .irq_ack(irq_ack),
        .trace_valid(trace_valid), .trace_pc(trace_pc),
        .stall(1'b0), .sleep(), .wdr()
    );

    nvm_regs u_nvm (
        .por_n(rst_n), .ld_clk(clk),
        .cfg_write(1'b0), .cfg_data(8'hFF), .cfg_erase(1'b0),
        .cal_write(1'b0), .cal_data(8'hFF), .cal_erase(1'b0),
        .cfg_byte(), .calibration(), .cal_valid(),
        .core_addr(nvm_addr), .core_byte(nvm_rdata),
        .ld_addr(10'd0), .ld_byte()
    );

    prog_sram u_prog (
        .CLK(clk), .CEN(prog_cen), .GWEN(1'b1), .WEN(32'hFFFF_FFFF),
        .A(prog_addr), .D(32'h0), .Q(prog_q)
    );

    test_port u_port (
        .clk(clk), .addr(io_addr), .read(io_read), .rdata(io_rdata),
        .wmask(io_wmask), .wdata(io_wdata)
    );

    // The ret_clocks tests build the core with the other counts of RET (control.v).
`ifdef TB_RET_CLOCKS
    defparam u_core.u_control.RET_CLOCKS = `TB_RET_CLOCKS;
`endif

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : g_ram
            assign ram[8*i +: 8] = u_core.u_data.u_ram.mem[i];
        end
        for (i = 0; i < 61; i = i + 1) begin : g_io
            assign io[8*i +: 8] = u_port.mem[i];
        end
    endgenerate

    // Calls, returns and interrupt entry move a return address one byte in each
    // clock, by comparing `waited` with their own clock count (control.v). That
    // is right only while nothing but the instruction itself holds it: a stall in
    // the jump clock takes `waited` past its count, and a return address is then
    // stored, read or left on the stack wrongly. No other source of `hold` is
    // active during them, so `waited` reaches 1 in a call of 3 clocks and 2 in a
    // return or an entry of 4. `call` and `ret` are decoder outputs, so they
    // count only while the instruction executes. An entry drops at its jump clock
    // whatever holds it, so a stall in that clock shows in the clock after, with
    // only entry_before high.
    reg  entry_before;   // an entry was in progress in the clock before

    wire       call_exec = u_core.u_control.execute && u_core.u_control.call;
    wire       ret_exec  = u_core.u_control.execute && u_core.u_control.ret;
    wire       in_entry  = u_core.u_control.entry || entry_before;
    wire [2:0] waited    = u_core.u_control.waited;

    always @(posedge clk)
        if (!rst_n) entry_before <= 1'b0;
        else        entry_before <= u_core.u_control.entry;

    always @(posedge clk)
        if (rst_n) begin
            if (call_exec && waited > u_core.u_control.CALL_CLOCKS - 3'd2)
                $fatal(1, "a call is held beyond its own clocks: waited = %0d", waited);
            if ((ret_exec && waited > u_core.u_control.RET_CLOCKS - 3'd2) ||
                (in_entry && waited > u_core.u_control.ENTRY_CLOCKS - 3'd2))
                $fatal(1, "a return or an entry is held beyond its own clocks: waited = %0d",
                       waited);
        end
endmodule

// A byte at each I/O address from 0x00 to 0x3C. The one at FLAGS holds flags that
// are cleared by writing 1, like the interrupt flags (DS40002060A p. 26).
module test_port (
    input  wire       clk,
    input  wire [5:0] addr,
    input  wire       read,
    output wire [7:0] rdata,
    input  wire [7:0] wmask,
    input  wire [7:0] wdata
);
    localparam [5:0] FLAGS = 6'h14;

    reg [7:0] mem [0:60];

    // Unknown unless the core says that it reads, so a missing strobe shows.
    assign rdata = read ? mem[addr] : 8'bx;

    always @(posedge clk)
        if (|wmask)
            mem[addr] <= addr == FLAGS ? mem[addr] & ~(wmask & wdata)
                                       : (mem[addr] & ~wmask) | (wmask & wdata);
endmodule

`default_nettype wire
