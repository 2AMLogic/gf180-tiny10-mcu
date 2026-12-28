// Port B and the pin interrupts. The four pins PB0 to PB3 with the registers that
// set their direction, their output value and their pull-up, and the logic of INT0
// and the pin change interrupt, which both watch the pins.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data
// sheet DS40002060A: the ports are on pp. 51-61 and the interrupts on pp. 45-49.
`default_nettype none

module port_b (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only the addresses below answer.
    input  wire [5:0]  io_addr,
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock

    // Interrupts, as in core: bit n has its vector at word address n (DS p. 45).
    output wire [2:1]  irq,          // 1 is INT0 and 2 is the pin change interrupt
    input  wire [2:1]  irq_ack,      // for one clock: this one is served

    // From clock control (#33): the I/O clock is stopped in every sleep mode but idle.
    // A change on a pin of PCMSK is then found without a clock, so that it can wake the
    // core (DS pp. 46, 54).
    input  wire        sleep,

    // An alternate function that overrides PORTB on a pin: pvoe says it does, and pvov
    // is the value (DS p. 56). DDRB keeps the direction (DS p. 70).
    input  wire [3:0]  pvoe,
    input  wire [3:0]  pvov,
    // The programming port (#32): while tpi_session is high, PB0 is its data pin,
    // driven only while tpi_tx_oe is high and pulled up otherwise, and PB1 and
    // PB3 are inputs whatever DDRB says (DS pp. 104-105).
    input  wire        tpi_session,
    input  wire        tpi_tx_oe,
    input  wire        tpi_tx_data,

    // DIDR0 of the ADC (#34): a 1 switches off the digital input buffer of that pin. The
    // port then sees the pin as 0, in PINB and in both interrupts.
    input  wire [3:0]  din_dis,

    // The pads. No pad cell is chosen yet; these are what one needs.
    output wire [3:0]  pb_out,       // the value to drive
    output wire [3:0]  pb_oe,        // drive it; low is tri-state
    output wire [3:0]  pb_pue,       // enable the pull-up
    input  wire [3:0]  pb_in,        // the level on the pin

    // For the ADC's auto trigger (#34): a 1 for one clock in which a flag rises: bit 0
    // INTF0, bit 1 PCIF0
    output wire [1:0]  events
);
    localparam [5:0] PINB = 6'h00, DDRB = 6'h01, PORTB = 6'h02, PUEB = 6'h03,
                      PORTCR = 6'h0C, PCMSK = 6'h10, PCIFR = 6'h11, PCICR = 6'h12,
                      EIMSK = 6'h13, EIFR = 6'h14, EICRA = 6'h15;  // DS p. 157

    reg  [3:0] ddr, port, pue;       // DDRB, PORTB, PUEB: each bit is a pin
    reg  [3:0] ddr_then;             // DDRB one clock earlier
    reg        bbmb;                 // PORTCR
    reg  [3:0] pcmsk;
    reg        pcie, pcif;           // PCICR, PCIFR
    reg        int0, intf;           // EIMSK, EIFR
    reg  [1:0] isc;                  // EICRA

    wire [7:0] ones = io_wmask & io_wdata;  // the ones that are written
    wire [3:0] low  = ones[3:0];
    wire        clear_int0 = io_addr == EIFR  && ones[0];
    wire        clear_pcif = io_addr == PCIFR && ones[0];

    // ---- the port registers ----
    // They reach the pads, so they reset without a clock (DS pp. 52, 54).
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ddr <= 4'd0;  port <= 4'd0;  pue <= 4'd0;
        end else begin
            case (io_addr)
                DDRB:  ddr  <= (ddr  & ~io_wmask[3:0]) | low;
                PORTB: port <= (port & ~io_wmask[3:0]) | low;
                PUEB:  pue  <= (pue  & ~io_wmask[3:0]) | low;
                PINB:  port <= port ^ low;            // a 1 written toggles (DS p. 52)
                default: ;
            endcase
        end

    // Break before make: with BBMB set, a pin that has just become an output is
    // tri-stated for one clock (DS p. 52). The other pins follow their own DDRB bit.
    always @(posedge clk or negedge rst_n)
        if (!rst_n) ddr_then <= 4'd0;
        else        ddr_then <= ddr;

    wire [3:0] level = (pvoe & pvov) | (~pvoe & port);  // pin by pin
    wire [3:0] drive = ddr & ~({4{bbmb}} & ~ddr_then);

    // During a programming session the port lets the programming port have PB0,
    // and PB1, its clock, and PB3, the enable, are inputs.
    assign pb_out = tpi_session ? {level[3:2], 1'b0, tpi_tx_data} : level;
    assign pb_oe  = tpi_session ? {1'b0, drive[2], 1'b0, tpi_tx_oe} : drive;
    assign pb_pue = tpi_session ? {pue[3:2], 2'b01} : pue;

    always @(posedge clk)
        if (!rst_n) begin
            bbmb  <= 1'b0;
            pcmsk <= 4'd0;
            pcie  <= 1'b0;
            int0  <= 1'b0;
            isc   <= 2'b00;
        end else begin
            case (io_addr)
                PORTCR: bbmb  <= (bbmb  & ~io_wmask[1]) | ones[1];
                PCMSK:  pcmsk <= (pcmsk & ~io_wmask[3:0]) | low;
                PCICR:  pcie  <= (pcie  & ~io_wmask[0]) | ones[0];
                EIMSK:  int0  <= (int0  & ~io_wmask[0]) | ones[0];
                EICRA:  isc   <= (isc   & ~io_wmask[1:0]) | low[1:0];
                default: ;
            endcase
        end

    // ---- the synchroniser (DS pp. 51, 53) ----
    // The pins go through a latch that is open while the clock is high, and into the
    // PINB flip-flop at the next rising edge. A register clocked on the falling edge
    // stands in for the latch: both hold the level the pin had when the clock fell.
    reg [3:0] pin_latched, pin;      // PINB follows the pins and has no reset value
    wire [3:0] pin_in = pb_in & ~din_dis;   // what is left of the pins after DIDR0
    always @(negedge clk) pin_latched <= pin_in;
    always @(posedge clk) pin       <= pin_latched;

    // ---- INT0 (DS pp. 46-48) ----
    // The pin is sampled before edges are found: INTF0 is set one clock after PINB
    // has changed. A 1 in ISC01:ISC00 selects an edge mode, which sets the flag; the
    // low level does not, and its request follows the pin itself.
    reg        int0_then;            // the INT0 pin one clock earlier
    wire       int0_change = pin[2] ^ int0_then;
    wire       edge_mode   = |isc;
    wire       int0_set    = edge_mode && int0_change && (isc == 2'b01 || pin[2] == isc[0]);

    // ---- the pin change interrupt (DS pp. 46, 47, 49) ----
    // The change is found first, as in Figure 10-1: a pin that differs from what PINB
    // held one clock earlier has changed. PCMSK then lets that change through, so a
    // write to PCMSK sets no flag while the pins are steady (README.md, Readings).
    reg  [3:0] watched;              // PINB one clock earlier
    wire [3:0] changed  = pin ^ watched;
    wire       pcint_set = |(changed & pcmsk);

    always @(posedge clk) begin
        int0_then <= pin[2];
        watched   <= pin;
    end

    // INTF0 is constantly zero in the level mode (DS p. 48). An edge that comes in the
    // clock of a clear is a new request, so it wins over both clears.
    always @(posedge clk)
        if (!rst_n)                                     intf <= 1'b0;
        else if (!edge_mode)                            intf <= 1'b0;
        else if (int0_set)                              intf <= 1'b1;
        else if (irq_ack[1] || clear_int0)              intf <= 1'b0;

    // While the I/O clock is stopped, pin is the last level the clock saw. A masked pin
    // that differs from it now sets PCIF0 at once: the clocked detector above is stopped,
    // and the flag wakes the core. The set wins over every clear, as a new request does.
    wire pin_wake = sleep & |((pin_in ^ pin) & pcmsk);

    always @(posedge clk or posedge pin_wake)
        if (pin_wake)                                   pcif <= 1'b1;
        else if (!rst_n)                                pcif <= 1'b0;
        else if (pcint_set)                             pcif <= 1'b1;
        else if (irq_ack[2] || clear_pcif)              pcif <= 1'b0;

    // The level is detected without a clock (DS p. 46); the enables let a request
    // through and do not gate the flags.
    assign irq[1] = int0 && (edge_mode ? intf : ~pin_in[2]);
    assign irq[2] = pcie && pcif;

    // An event whose flag is set already gives nothing: the ADC triggers on the rising
    // edge of a flag, and that flag has not risen (DS p. 93).
    reg [1:0] event_r;
    always @(posedge clk)
        if (!rst_n) event_r <= 2'd0;
        else        event_r <= {pcint_set && !pcif, int0_set && !intf};
    assign events = event_r;

    // EIFR reads 0 in the level mode from the clock that selects it, which is one
    // clock before the register itself is cleared.
    assign io_rdata =
        io_addr == PINB   ? {4'd0, pin}             :
        io_addr == DDRB   ? {4'd0, ddr}             :
        io_addr == PORTB  ? {4'd0, port}            :
        io_addr == PUEB   ? {4'd0, pue}             :
        io_addr == PORTCR ? {6'd0, bbmb, 1'b0}      :
        io_addr == PCMSK  ? {4'd0, pcmsk}           :
        io_addr == PCIFR  ? {7'd0, pcif}            :
        io_addr == PCICR  ? {7'd0, pcie}            :
        io_addr == EIMSK  ? {7'd0, int0}            :
        io_addr == EIFR   ? {7'd0, edge_mode & intf} :
        io_addr == EICRA  ? {6'd0, isc}             : 8'd0;
endmodule

`default_nettype wire
