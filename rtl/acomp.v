// The control of the analog comparator: its register, the sampling of the comparator's
// output on the I/O clock, the interrupt flag with its three modes, and the level the timer
// captures on. The comparator itself is gf180-comparator, outside this module, strobed by
// clkI/O.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: the comparator is on pp. 89-90, its register on p. 157.
`default_nettype none

module acomp (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only the address below answers.
    input  wire [5:0]  io_addr,
    input  wire        io_read,      // not used: a read of ACSR has no side effect
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    // Interrupts, as in core: bit n has its vector at word address n (DS p. 45).
    output wire        irq,          // 7: an event of the kind ACIS1:0 selects
    input  wire        irq_ack,      // for one clock: it is served

    // The analog comparator: comparator_dut of gf180-comparator. Its clk pin is clkI/O.
    output wire        ac_en,        // its bias is on: ACD is clear
    input  wire        ac_out,       // dout: the decision of the last strobe; 1 when AIN0 is above AIN1

    // To the timer, whose capture logic takes the output instead of ICP0 while ACIC is set
    output wire        acic,
    output wire        aco,          // the synchronised output: what ACSR bit 5 reads

    // For the ADC: ACI rose in this clock
    output wire        events
);
    localparam [5:0] ACSR = 6'h1F;  // DS p. 157

    reg       acd, acie, acic_now, aci;
    reg [1:0] acis;
    reg       aco_r, aco_then, event_r;

    wire [7:0] ones = io_wmask & io_wdata;  // the ones that are written
    wire       write = |io_wmask;

    // ---- the control bits (DS pp. 89-90) ----
    always @(posedge clk)
        if (!rst_n) begin
            acd <= 1'b0;  acie <= 1'b0;  acic_now <= 1'b0;  acis <= 2'b00;
        end else if (write && io_addr == ACSR) begin
            if (io_wmask[7]) acd      <= io_wdata[7];
            if (io_wmask[3]) acie     <= io_wdata[3];
            if (io_wmask[2]) acic_now <= io_wdata[2];
            acis <= (acis & ~io_wmask[1:0]) | ones[1:0];
        end

    // ---- the output (DS p. 89) ----
    // The comparator decides at every rising edge of the I/O clock, and its latch is the
    // first synchroniser stage (DR-0002). ACO is the second: it takes that decision at the
    // next edge, so the input reaches it one to two clocks after it changed. While the
    // comparator is off, the output is 0.
    always @(posedge clk)
        if (!rst_n) begin
            aco_r <= 1'b0;  aco_then <= 1'b0;
        end else begin
            aco_r    <= acd ? 1'b0 : ac_out;
            aco_then <= aco_r;
        end
    wire rose = aco_r && !aco_then;
    wire fell = !aco_r && aco_then;
    wire aci_set = acis == 2'b11 ? rose
                 : acis == 2'b10 ? fell
                 : acis == 2'b00 ? rose || fell : 1'b0;

    // ---- the flag (DS pp. 89-90) ----
    // An event in the clock of a clear is a new request, as in timer.v. ACIS1:0 of 01 is
    // reserved and sets nothing (README.md, Readings).
    wire clear_aci = write && io_addr == ACSR && ones[4];
    always @(posedge clk)
        if (!rst_n) begin
            aci <= 1'b0;  event_r <= 1'b0;
        end else begin
            if (aci_set)                  aci <= 1'b1;
            else if (irq_ack || clear_aci) aci <= 1'b0;
            event_r <= aci_set && !aci;
        end

    assign irq = acie & aci;
    assign ac_en = ~acd;
    assign acic = acic_now;
    assign aco = aco_r;
    assign events = event_r;

    assign io_rdata = io_addr == ACSR ? {acd, 1'b0, aco_r, aci, acie, acic_now, acis} : 8'd0;
endmodule

`default_nettype wire
