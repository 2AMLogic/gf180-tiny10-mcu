// Sleep: the SMCR register, the sleep the SLEEP instruction asks for, the clocks each mode
// stops, and the wake.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: sleep is on pp. 33-35, with Tables 8-1 and 8-2.
`default_nettype none

module sleep_ctrl (
    input  wire        clk,          // the system clock: it runs in every sleep mode
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only SMCR answers.
    input  wire [5:0]  io_addr,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    input  wire        sleep_instr,  // the core executes SLEEP in this clock
    input  wire [10:1] irq,          // every request, as the peripherals make them. Bit n is
                                     // the vector at word address n (DS p. 45).

    output wire        sleeping,     // the clocks of the mode are stopped
    output wire [1:0]  mode,         // the mode while sleeping
    output wire        io_stopped,   // clkI/O is stopped: port_b.v finds pin changes without it
    output reg         stall         // the core is held for four clocks after a wake
);
    localparam [5:0] SMCR = 6'h3A;                       // DS p. 157
    localparam [1:0] IDLE = 2'd0, ADC_NR = 2'd1, STANDBY = 2'd2, POWER_DOWN = 2'd3;

    // What wakes each mode (Table 8-2, DS p. 34). In idle and ADC noise reduction every
    // clock runs that an interrupt needs. In standby and power-down only the watchdog,
    // the level of INT0 and a pin change are left.
    localparam [10:1] DEEP_SOURCES = 10'b01_0000_0110;   // bits 8, 2 and 1
    localparam [2:0]  RESPONSE_CLOCKS = 3'd4;            // DS p. 21

    reg        se;                   // SMCR bit 0
    reg [1:0]  sm;                   // SMCR bits 2:1
    reg        sleeping_r;
    reg [1:0]  mode_r;
    reg [2:0]  held;

    wire [10:1] allowed = mode_r == IDLE || mode_r == ADC_NR ? {10{1'b1}} : DEEP_SOURCES;
    wire        any_up  = |irq;

    // A request that comes up while the core sleeps is caught without a clock, so that
    // it is not missed between two clocks of a stopped domain.
    wire        wake_set = sleeping_r && |(irq & allowed);
    reg         wake;
    always @(posedge clk or posedge wake_set)
        if (wake_set) wake <= 1'b1;
        else          wake <= 1'b0;

    always @(posedge clk)
        if (!rst_n) begin
            se         <= 1'b0;
            sm         <= 2'd0;
            sleeping_r <= 1'b0;
            mode_r     <= 2'd0;
            held       <= 3'd0;
            stall      <= 1'b0;
        end else begin
            if (|io_wmask && io_addr == SMCR) begin
                se <= io_wdata[0];
                sm <= io_wdata[2:1];
            end

            if (sleeping_r) begin
                // The wake is taken at this edge. The gates open after it, and the core
                // is held for RESPONSE_CLOCKS of its clocks from the next one: held counts
                // them down to zero before the hold drops.
                if (wake) begin
                    sleeping_r <= 1'b0;
                    stall      <= 1'b1;
                    held       <= RESPONSE_CLOCKS;
                end
            end else begin
                if (stall) begin
                    if (held == 3'd0) stall <= 1'b0;
                    else               held  <= held - 3'd1;
                end
                // SLEEP with SE set. A request that is up already wakes the core at
                // once: the clock is not stopped, and the four clocks are added all the same.
                if (sleep_instr && se && !stall) begin
                    if (any_up) begin
                        stall <= 1'b1;
                        held  <= RESPONSE_CLOCKS;
                    end else begin
                        sleeping_r <= 1'b1;
                        mode_r     <= sm;
                    end
                end
            end
        end

    assign sleeping   = sleeping_r;
    assign mode       = mode_r;
    assign io_stopped = sleeping_r && mode_r != IDLE;
    assign io_rdata   = {5'd0, sm, se};
endmodule

`default_nettype wire
