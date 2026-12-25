// The control of the ADC: its registers, the prescaler that makes the ADC clock, the
// timing of a conversion, the auto trigger and the interrupt. The conversion is made by
// the sequencer sar_ctrl_a of gf180-sar-adc, which this module starts and clocks, and by
// the analog block behind the sequencer. Both are outside it (README.md).
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data sheet
// DS40002060A: the ADC is on pp. 91-97, its registers on p. 157.
`default_nettype none

module adc_ctrl (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only the addresses below answer.
    input  wire [5:0]  io_addr,
    input  wire        io_read,      // not used: a read of the ADC has no side effect
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    // Interrupts, as in core: bit n has its vector at word address n (DS p. 45).
    output wire        irq,          // 10: a conversion is complete
    input  wire        irq_ack,      // for one clock: it is served

    // The auto trigger sources: one clock for each rising edge of a flag, as timer.v,
    // port_b.v and acomp.v give them. timer_events: 3 a match on OCR0B, 2 a match on
    // OCR0A, 1 an overflow, 0 a capture. port_events: 1 the pin change flag, 0 INTF0.
    input  wire [3:0]  timer_events,
    input  wire [1:0]  port_events,
    input  wire        acomp_event,

    // To the port logic: the digital input disable bits (DIDR0)
    output wire [3:0]  didr,

    // To the analog block: the channel its multiplexer selects, and whether it is on
    output wire [1:0]  channel,
    output wire        adc_en,       // ADEN

    // To the sequencer
    output wire        sar_start,    // the first clock of a pass: it restarts at phase 0
    output wire        sar_clk,      // the sequencer's clock, from u_sar_gate
    output wire        cmp_clk,      // the comparator strobe of the analog block
    input  wire [9:1]  sar_c         // the sequencer's 10-bit code; bit 0 does not reach the result
);
    localparam [5:0] DIDR0 = 6'h17, ADCL = 6'h19, ADMUX = 6'h1B, ADCSRB = 6'h1C,
                      ADCSRA = 6'h1D;  // DS p. 157

    reg       aden, adate, adif, adie;
    reg [2:0] adps, adts;
    reg [1:0] mux;
    reg [1:0] channel_now;           // the channel the multiplexer has: ADMUX, or the one a running conversion keeps
    reg [3:0] didr_now;
    reg [7:0] adcl;

    wire [7:0] ones = io_wmask & io_wdata;  // the ones that are written
    wire       write = |io_wmask;
    wire       write_sra = write && io_addr == ADCSRA;

    // ---- the registers (DS pp. 95-97) ----
    wire turning_off = write_sra && io_wmask[7] && !io_wdata[7] && aden;
    always @(posedge clk)
        if (!rst_n) begin
            aden <= 1'b0;  adate <= 1'b0;  adie <= 1'b0;
            adps <= 3'd0;  adts <= 3'd0;  mux <= 2'd0;  didr_now <= 4'd0;
        end else begin
            if (write_sra) begin
                if (io_wmask[7]) aden  <= io_wdata[7];
                if (io_wmask[5]) adate <= io_wdata[5];
                if (io_wmask[3]) adie  <= io_wdata[3];
                adps <= (adps & ~io_wmask[2:0]) | ones[2:0];
            end
            if (write && io_addr == ADCSRB)  adts <= (adts & ~io_wmask[2:0]) | ones[2:0];
            if (write && io_addr == ADMUX)   mux  <= (mux  & ~io_wmask[1:0]) | ones[1:0];
            if (write && io_addr == DIDR0)   didr_now <= (didr_now & ~io_wmask[3:0]) | ones[3:0];
        end

    // ---- the auto trigger (DS pp. 92-93) ----
    // The sources are the rising edges of the interrupt flags, Table 14-4. Source 0 is no
    // flag: with ADATE set it is the free running mode, where each conversion starts the next.
    wire free_run = adate && adts == 3'd0;
    wire trigger_in = (!adate || free_run) ? 1'b0
                    : adts == 1 ? acomp_event
                    : adts == 2 ? port_events[0]
                    : adts == 3 ? timer_events[2]
                    : adts == 4 ? timer_events[1]
                    : adts == 5 ? timer_events[3]
                    : adts == 6 ? port_events[1]
                                : timer_events[0];
    // Two flip-flops, which with the one that gives an event its clock are the three
    // clock cycles of synchronisation the data sheet counts (DS p. 93).
    reg [1:0] trigger_sync;
    always @(posedge clk)
        if (!rst_n) trigger_sync <= 2'd0;
        else        trigger_sync <= {trigger_sync[0], trigger_in};
    wire trigger = trigger_sync[1];

    // ---- the state of a conversion ----
    reg        converting;   // from the edge that starts the conversion to the edge that ends it
    reg        warming;      // it is in its initialisation pass (README.md)
    reg        first_conv;   // the conversion that follows the initialisation
    reg        need_init;    // the next conversion is the first one after ADEN was set
    reg        pending;      // ADSC was written or a trigger came: the next ADC clock edge starts
    reg [3:0]  phase;        // the sequencer's phase, 0 to 15
    reg [4:0]  units;        // half ADC clocks left in the phase
    reg [5:0]  count;        // clk cycles counted towards the present half ADC clock

    // ---- the ADC clock (DS pp. 92-93) ----
    // A prescaler from clkI/O by 2 to 128 (Table 14-3). It counts from where ADEN was set
    // for as long as ADEN is set, and is held at 0 while the ADC is off. A trigger makes it
    // restart half a clock in, which is the half clock that Table 14-1 adds to a conversion
    // that a trigger starts.
    reg [6:0] prescaler;
    wire [2:0] half_shift = adps == 3'd0 ? 3'd0 : adps - 3'd1;   // 000 and 001 both divide by 2
    wire [6:0] half_len = 7'd1 << half_shift;                     // clk cycles in half an ADC clock
    wire [6:0] full_len = {half_len[5:0], 1'b0};                  // clk cycles in an ADC clock
    wire       adc_edge = prescaler == full_len - 7'd1;           // the ADC clock rises at the end of this cycle
    // ADSC: from the write or the trigger that asks for a conversion to the edge that ends
    // it, so also while it waits for the ADC clock (DS p. 96).
    wire       adsc = pending || converting;
    wire       trigger_now = trigger && aden && !adsc;            // a trigger while ADSC is set is ignored

    always @(posedge clk)
        if (!rst_n)       prescaler <= 7'd0;
        else if (!aden)   prescaler <= 7'd0;
        else if (trigger_now) prescaler <= half_len;
        else if (adc_edge)    prescaler <= 7'd0;
        else                  prescaler <= prescaler + 7'd1;

    // ---- a conversion (DS pp. 92-93 and Table 14-1) ----
    // The sequencer has 16 phases and a conversion has 13 ADC clocks, so its clock is made
    // from the cycles the conversion picks (u_sar_gate): 16 rising edges in 13 ADC clocks.
    // The time is kept in half ADC clocks: `units` are left in the phase, `count` counts the
    // clk cycles of the present one.
    wire unit_end  = count == half_len - 7'd1;
    wire last_unit = units == 5'd1;
    wire phase_end = last_unit && unit_end;
    wire warm_end  = converting &&  warming && phase == 4'd15 && phase_end;
    wire conv_end  = converting && !warming && phase == 4'd15 && phase_end;
    wire restart   = conv_end && free_run;
    wire begin_tick = adc_edge && pending && aden;
    wire tick      = converting && phase_end && phase != 4'd15;

    // Half ADC clocks in a sequencer phase. The top-plate switch closes at the start and
    // opens into phase 3, after 2 + 2 + 3: the sampling instant of Table 14-1, 3.5 clocks
    // into a conversion. The first conversion after ADEN samples at 16.5: its
    // initialisation takes 13 clocks, the sampling before it is the same 3.5, and what
    // follows is one clock less. That makes 25 with the conversion.
    function [2:0] phase_len;
        input [3:0] p;
        input first;
        input warm;
        begin
            if (warm)     phase_len = p < 4'd10 ? 3'd2 : 3'd1;  // 16 phases in the 13 clocks before
            else case (p)
                4'd0:     phase_len = 3'd2;
                4'd1:     phase_len = 3'd2;
                4'd2:     phase_len = 3'd3;
                4'd3:     phase_len = 3'd1;
                default:  phase_len = p < (first ? 4'd8 : 4'd10) ? 3'd2 : 3'd1;
            endcase
        end
    endfunction

    // 1 written to ADSC starts a conversion, also when the same write sets ADEN (DS p. 96)
    wire aden_next = write_sra && io_wmask[7] ? io_wdata[7] : aden;
    wire start_write = write_sra && ones[6] && aden_next && !converting;

    always @(posedge clk)
        if (!rst_n) begin
            converting <= 1'b0;  warming <= 1'b0;  first_conv <= 1'b0;  need_init <= 1'b1;
            pending <= 1'b0;  phase <= 4'd0;  units <= 5'd0;  count <= 6'd0;
        end else if (turning_off) begin
            // ADEN cleared ends a conversion in progress (DS p. 96)
            converting <= 1'b0;  warming <= 1'b0;  first_conv <= 1'b0;
            pending <= 1'b0;  need_init <= 1'b1;
        end else begin
            if (start_write || trigger_now) pending <= 1'b1;
            if (begin_tick) begin
                pending <= 1'b0;  converting <= 1'b1;  warming <= need_init;  need_init <= 1'b0;
                phase <= 4'd0;  count <= 6'd0;
                units <= need_init ? phase_len(4'd0, 1'b0, 1'b1) : phase_len(4'd0, 1'b0, 1'b0);
            end else if (converting) begin
                if (unit_end) begin count <= 6'd0;  units <= units - 5'd1; end
                else count <= count + 6'd1;
                if (phase_end)
                    units <= warm_end ? phase_len(4'd0, 1'b1, 1'b0)
                           : restart  ? phase_len(4'd0, 1'b0, 1'b0)
                                      : phase_len(phase + 4'd1, first_conv, warming);
                if (warm_end) begin
                    warming <= 1'b0;  first_conv <= 1'b1;  phase <= 4'd0;
                end else if (restart)
                    phase <= 4'd0;
                else if (tick)
                    phase <= phase + 4'd1;
                if (conv_end) begin
                    first_conv <= 1'b0;
                    if (!restart) converting <= 1'b0;
                end
            end
        end

    // The clock of the sequencer: a rising edge of clk at the start of a pass, at the end
    // of every phase but the last, and at the end of a conversion that starts the next one.
    wire sar_en = begin_tick || tick || warm_end || restart;
    assign sar_start = begin_tick || warm_end || restart;
    clk_gate u_sar_gate (
        .clk(clk), .en(sar_en), .gated(sar_clk), .strobe(cmp_clk)
    );

    // ---- the result, the channel and the flag (DS pp. 92, 94, 96) ----
    // The channel is the ADMUX bits until a conversion starts, and the one it started with
    // until it ends. The flag is set when a conversion ends; an end in the clock of a clear
    // is a new event, as in timer.v.
    wire clear_adif = write_sra && ones[4];

    // The result is the 10-bit code rounded to 8 bits, held at 0xFF at the top (DR-0008).
    // Adding 2 to the code before dropping its two low bits is adding bit 1 to the top 8.
    wire [7:0] rounded = sar_c[9:2] + {7'd0, sar_c[1] && sar_c[9:2] != 8'hFF};

    always @(posedge clk)
        if (!rst_n) begin
            adcl <= 8'd0;  channel_now <= 2'd0;  adif <= 1'b0;
        end else begin
            if (conv_end) begin
                adcl <= rounded;
                channel_now <= mux;
                adif <= 1'b1;
            end else begin
                if (!converting) channel_now <= mux;
                if (irq_ack || clear_adif) adif <= 1'b0;
            end
        end

    assign irq = adie & adif;
    assign didr = didr_now;
    assign channel = channel_now;
    assign adc_en = aden;

    // ---- what the CPU reads ----
    assign io_rdata =
        io_addr == DIDR0  ? {4'd0, didr_now} :
        io_addr == ADCL   ? adcl :
        io_addr == ADMUX  ? {6'd0, mux} :
        io_addr == ADCSRB ? {5'd0, adts} :
        io_addr == ADCSRA ? {aden, adsc, adate, adif, adie, adps} : 8'd0;
endmodule

`default_nettype wire
