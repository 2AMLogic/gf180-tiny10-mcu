// The 16-bit timer/counter 0: the counter with its prescaler and its external clock,
// two output compare units with their waveform generators, the input capture unit
// with its noise canceler, and the four interrupt flags.
//
// README.md has the behaviour and the readings of the data sheet. "DS" is data
// sheet DS40002060A: the timer is on pp. 62-88, its registers on p. 157.
`default_nettype none

module timer (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    // Peripheral bus, described in README.md. Only the addresses below answer.
    input  wire [5:0]  io_addr,
    input  wire        io_read,      // the core uses io_rdata in this clock
    output wire [7:0]  io_rdata,     // the byte at io_addr, in the same clock
    input  wire [7:0]  io_wmask,     // bits to write at the end of this clock
    input  wire [7:0]  io_wdata,

    // Interrupts, as in core: bit n has its vector at word address n (DS p. 45).
    output wire [6:3]  irq,          // 3 is the capture, 4 the overflow, 5 and 6 the matches on A and B
    input  wire [6:3]  irq_ack,      // for one clock: this one is served

    // The pins these functions are on (DS p. 8), as the pads give them. Each has its own
    // synchroniser here.
    input  wire        t0,           // PB2: the external clock
    input  wire        icp0,         // PB1: the input capture pin
    // The analog comparator as the capture source (#34): while acic (ACSR bit 2) is set the
    // capture logic sees aco, the comparator's synchronised output, instead of the pin
    input  wire        acic,
    input  wire        aco,

    // The compare outputs, to the port logic (DS p. 70)
    output wire        oc0a,         // OC0A is on PB0
    output wire        oc0a_over,    // it overrides the port while this is high
    output wire        oc0b,         // OC0B is on PB1
    output wire        oc0b_over,

    // For the ADC, which these four events can trigger (#34): for one clock in which a
    // flag rises, 0 ICF0, 1 TOV0, 2 OCF0A and 3 OCF0B
    output wire [3:0]  events
);
    localparam [5:0] ICR0L = 6'h22, ICR0H = 6'h23, OCR0BL = 6'h24, OCR0BH = 6'h25,
                      OCR0AL = 6'h26, OCR0AH = 6'h27, TCNT0L = 6'h28, TCNT0H = 6'h29,
                      TIFR0 = 6'h2A, TIMSK0 = 6'h2B, TCCR0C = 6'h2C, TCCR0B = 6'h2D,
                      TCCR0A = 6'h2E, GTCCR = 6'h2F;  // DS p. 157

    reg [7:0]  tccra, tccrb, timsk, tifr;
    reg        tsm, psr;             // GTCCR
    reg [7:0]  temp;                 // the high byte temporary register, shared by the 16-bit registers
    reg [15:0] tcnt, ocr_a, ocr_a_buf, ocr_b, ocr_b_buf, icr;
    reg        up, blocked, oc_a, oc_b;
    reg [9:0]  prescaler;

    wire [1:0] com_a = tccra[7:6], com_b = tccra[5:4];
    wire [3:0] wgm = {tccrb[4], tccrb[3], tccra[1:0]};
    wire [2:0] cs = tccrb[2:0];
    wire icnc = tccrb[7], ices = tccrb[6];

    wire [7:0] ones = io_wmask & io_wdata;   // the ones that are written
    wire write = |io_wmask;
    wire write_tcnt = write && io_addr == TCNT0L;
    wire write_high = write && (io_addr == TCNT0H || io_addr == OCR0AH
                             || io_addr == OCR0BH || io_addr == ICR0H);

    // The modes of Table 12-5 (DS p. 83). Mode 13 is reserved; it is built as mode 14.
    wire normal = wgm == 4'd0;
    wire ctc    = wgm == 4'd4 || wgm == 4'd12;
    wire fast   = wgm == 4'd5 || wgm == 4'd6 || wgm == 4'd7 || wgm >= 4'd13;
    wire dual   = (wgm >= 4'd1 && wgm <= 4'd3) || (wgm >= 4'd8 && wgm <= 4'd11);
    wire pwm    = fast || dual;
    wire pfc    = wgm == 4'd8 || wgm == 4'd9;   // phase and frequency correct: OCR0x is taken at BOTTOM
    wire fixed  = (wgm >= 4'd1 && wgm <= 4'd3) || (wgm >= 4'd5 && wgm <= 4'd7);
    wire top_a  = wgm == 4'd4 || wgm == 4'd9 || wgm == 4'd11 || wgm == 4'd15;   // OCR0A is TOP
    wire top_i  = wgm == 4'd8 || wgm == 4'd10 || wgm == 4'd12 || wgm == 4'd13 || wgm == 4'd14;  // ICR0 is TOP
    wire [15:0] top = fixed ? (wgm[1] ? (wgm[0] ? 16'h03FF : 16'h01FF) : 16'h00FF)
                    : top_a ? ocr_a : top_i ? icr : 16'hFFFF;
    wire [15:0] ocr_keep = fixed ? top : 16'hFFFF;   // the bits an OCR0x keeps when it is written (DS p. 73)

    // ---- the clock of the counter (DS pp. 64-65) ----
    // T0 goes through the synchroniser of Figure 12-3: a latch that is open while clk is high,
    // then two flip-flops, and an edge detector that gives one clock for each edge. As in
    // port_b.v, a register on the falling edge stands in for the latch.
    reg t0_lat, t0_s0, t0_s1, t0_then;
    always @(negedge clk) t0_lat <= t0;
    always @(posedge clk)
        if (!rst_n) begin
            t0_s0 <= 1'b0;  t0_s1 <= 1'b0;  t0_then <= 1'b0;
        end else begin
            t0_s0 <= t0_lat;  t0_s1 <= t0_s0;  t0_then <= t0_s1;
        end
    wire t0_edge = t0_s1 ^ t0_then;

    // The prescaler is free running. A tap gives one clock when its bit rises.
    wire psr_strobe = write && io_addr == GTCCR && ones[0];
    wire tick = cs == 3'd1
             || cs == 3'd2 && prescaler[2:0] == 3'b011
             || cs == 3'd3 && prescaler[5:0] == 6'b011111
             || cs == 3'd4 && prescaler[7:0] == 8'b01111111
             || cs == 3'd5 && prescaler == 10'b0111111111
             || cs >= 3'd6 && t0_edge && (t0_s1 == cs[0]);   // 6 is a falling edge on T0, 7 a rising one

    always @(posedge clk)
        if (!rst_n)                  prescaler <= 10'd0;
        else if (psr || psr_strobe)  prescaler <= 10'd0;   // the prescaler reset (DS p. 88)
        else                         prescaler <= prescaler + 10'd1;

    // ---- the counter and the compare units (DS pp. 66, 68-69) ----
    wire match_a = tcnt == ocr_a && !blocked;   // a compare match in this timer clock cycle
    wire match_b = tcnt == ocr_b && !blocked;
    wire top_here = top_a ? match_a : tcnt == top;
    wire leaves_top = (fast || ctc) ? top_here    // cleared to BOTTOM at the end of this cycle
                    : dual && up && top_here;     // or leaving TOP downwards
    wire leaves_bottom = dual && !up && tcnt == 16'd0;

    always @(posedge clk)
        if (!rst_n) begin
            tcnt <= 16'd0;
            up   <= 1'b1;
        end else if (write_tcnt) begin
            tcnt <= {temp, io_wdata};     // the CPU's write comes before any count or clear (DS p. 66)
        end else if (tick) begin
            if (fast || ctc)
                tcnt <= top_here ? 16'd0 : tcnt + 16'd1;
            else if (dual) begin
                if (up) tcnt <= top_here ? tcnt - 16'd1 : tcnt + 16'd1;
                else    tcnt <= leaves_bottom ? tcnt + 16'd1 : tcnt - 16'd1;
                up <= up ? !top_here : leaves_bottom;
            end else
                tcnt <= tcnt + 16'd1;      // normal mode: 0xFFFF is followed by 0x0000
            if (!dual) up <= 1'b1;
        end

    always @(posedge clk)
        if (!rst_n)          blocked <= 1'b0;
        else if (write_tcnt) blocked <= 1'b1;   // no compare match in the next timer clock cycle (DS p. 69)
        else if (tick)       blocked <= 1'b0;

    // ---- the 16-bit registers and their temporary byte (DS pp. 66, 69, 79-81) ----
    always @(posedge clk)
        if (!rst_n)                              temp <= 8'd0;
        else if (write_high)                     temp <= io_wdata;
        else if (io_read && io_addr == TCNT0L)   temp <= tcnt[15:8];
        else if (io_read && io_addr == ICR0L)    temp <= icr[15:8];

    // ---- the input capture unit (DS pp. 66-68) ----
    // ICP0 is sampled like T0. With the noise canceler on, four equal samples are needed
    // before the level the edge detector sees changes.
    // The comparator's output has been sampled on clkI/O already (acomp.v), so it takes the
    // place of the pin's synchroniser and goes straight to the noise canceler.
    reg icp_lat, icp_s0, icp_s1, icp_then, icnc_changed;
    reg [2:0] noise;
    reg noise_out;
    always @(negedge clk) icp_lat <= icp0;
    wire capture_in = acic ? aco : icp_s1;
    wire icp_selected = icnc ? noise_out : capture_in;
    always @(posedge clk)
        if (!rst_n) begin
            icp_s0 <= 1'b0;  icp_s1 <= 1'b0;  icp_then <= 1'b0;  icnc_changed <= 1'b0;
            noise <= 3'd0;  noise_out <= 1'b0;
        end else begin
            icp_s0 <= icp_lat;
            icp_s1 <= icp_s0;
            noise <= {noise[1:0], capture_in};
            if (&{capture_in, noise[2:0]})       noise_out <= 1'b1;
            else if (~|{capture_in, noise[2:0]}) noise_out <= 1'b0;
            icp_then <= icp_selected;
            icnc_changed <= write && io_addr == TCCR0B && io_wmask[7] && io_wdata[7] != icnc;
        end
    // The edge detector gives one clock for each change, and ICES0 selects the level it ends at.
    wire icp_edge = !icnc_changed && (icp_selected != icp_then)
                    && (ices ? icp_selected : !icp_selected);
    wire capture = icp_edge && !top_i;    // ICP0 is disconnected when ICR0 is the TOP (DS p. 83)

    wire [15:0] ocr_written = {temp & ocr_keep[15:8], io_wdata};
    wire update_ocr = tick && pwm && (pfc ? leaves_bottom : leaves_top);

    always @(posedge clk)
        if (!rst_n) begin
            ocr_a <= 16'd0;  ocr_a_buf <= 16'd0;  ocr_b <= 16'd0;  ocr_b_buf <= 16'd0;  icr <= 16'd0;
        end else begin
            if (write && io_addr == OCR0AL) begin
                ocr_a_buf <= ocr_written;
                if (!pwm) ocr_a <= ocr_written;   // no double buffer outside the PWM modes (DS p. 69)
            end
            if (write && io_addr == OCR0BL) begin
                ocr_b_buf <= ocr_written;
                if (!pwm) ocr_b <= ocr_written;
            end
            if (update_ocr) begin
                ocr_a <= ocr_a_buf;
                ocr_b <= ocr_b_buf;
            end
            if (capture)                                 icr <= tcnt;
            else if (write && io_addr == ICR0L && top_i)  icr <= {temp, io_wdata};   // DS p. 67
        end

    // ---- the control registers (DS pp. 81-87) ----
    always @(posedge clk)
        if (!rst_n) begin
            tccra <= 8'd0;  tccrb <= 8'd0;  timsk <= 8'd0;  tsm <= 1'b0;  psr <= 1'b0;
        end else if (write) begin
            case (io_addr)
                TCCR0A: tccra <= (tccra & ~io_wmask) | (ones & 8'b11110011);
                TCCR0B: tccrb <= (tccrb & ~io_wmask) | (ones & 8'b11011111);
                TIMSK0: timsk <= (timsk & ~io_wmask) | (ones & 8'b00100111);
                GTCCR: begin
                    if (io_wmask[7]) tsm <= io_wdata[7];
                    // TSM keeps PSR set. Without TSM, PSR is cleared by hardware (DS pp. 87-88).
                    if (io_wmask[0])                    psr <= io_wdata[0] && (io_wmask[7] ? io_wdata[7] : tsm);
                    else if (io_wmask[7] && !io_wdata[7]) psr <= 1'b0;
                end
                default: ;
            endcase
        end

    // ---- the flags (DS p. 87) ----
    // TOV0 is set on MAX in the normal and CTC modes, on TOP in the fast PWM modes and on
    // BOTTOM in the dual-slope modes. ICF0 is set by a capture, and on TOP when ICR0 is the TOP.
    wire set_tov  = tick && ((normal || ctc) ? tcnt == 16'hFFFF : fast ? top_here : leaves_bottom);
    wire set_ocfa = tick && match_a;
    wire set_ocfb = tick && match_b;
    wire set_icf  = capture || tick && top_i && leaves_top;
    wire clear_flag = write && io_addr == TIFR0;

    always @(posedge clk)
        if (!rst_n) tifr <= 8'd0;
        else begin
            // A flag that is set in the clock of a clear is a new event, so it wins, as in port_b.v.
            if (set_tov)                                  tifr[0] <= 1'b1;
            else if (irq_ack[4] || clear_flag && ones[0])  tifr[0] <= 1'b0;
            if (set_ocfa)                                 tifr[1] <= 1'b1;
            else if (irq_ack[5] || clear_flag && ones[1])  tifr[1] <= 1'b0;
            if (set_ocfb)                                 tifr[2] <= 1'b1;
            else if (irq_ack[6] || clear_flag && ones[2])  tifr[2] <= 1'b0;
            if (set_icf)                                  tifr[5] <= 1'b1;
            else if (irq_ack[3] || clear_flag && ones[5])  tifr[5] <= 1'b0;
        end

    // The enable bits let the requests through. They do not gate the flags (DS p. 86).
    assign irq[3] = timsk[5] & tifr[5];
    assign irq[4] = timsk[0] & tifr[0];
    assign irq[5] = timsk[1] & tifr[1];
    assign irq[6] = timsk[2] & tifr[2];

    // ---- the waveform generators (DS pp. 69-71, 82) ----
    wire foc_a = write && io_addr == TCCR0C && ones[7] && !pwm;   // FOC0A: a strobe, in a non-PWM mode only
    wire foc_b = write && io_addr == TCCR0C && ones[6] && !pwm;
    // In a dual-slope mode the cycle at TOP counts as one while down, and the cycle at BOTTOM
    // as one while up.
    wire counting_up = tcnt == top ? 1'b0 : tcnt == 16'd0 ? 1'b1 : up;

    // What a compare match does with an output: 01 toggle, 10 clear, 11 set, 00 nothing.
    function [1:0] match_action;
        input [1:0] com;
        input at_top;
        input rising;
        begin
            match_action =
                !pwm                     ? com :                        // toggle, clear or set
                com == 2'b01             ? (wgm[3] ? 2'b01 : 2'b00) :   // a toggle only with WGM03 set
                fast && com[1] && at_top ? 2'b00 :                      // OCR0x equals TOP: the match is ignored
                fast                     ? com :                        // non-inverted clears, inverted sets
                com[1]                   ? {1'b1, ~(com[0] ^ rising)} : 2'b00;
        end
    endfunction
    wire [1:0] match_a_act = match_action(com_a, ocr_a == top, counting_up);
    wire [1:0] match_b_act = match_action(com_b, ocr_b == top, counting_up);
    // In the fast PWM modes BOTTOM sets a non-inverted output and clears an inverted one.
    wire [1:0] bottom_a_act = fast && tick && top_here && com_a[1] ? {1'b1, ~com_a[0]} : 2'b00;
    wire [1:0] bottom_b_act = fast && tick && top_here && com_b[1] ? {1'b1, ~com_b[0]} : 2'b00;

    wire [1:0] act_a = bottom_a_act != 2'b00 ? bottom_a_act
                     : tick && match_a       ? match_a_act
                     : foc_a                 ? com_a : 2'b00;
    wire [1:0] act_b = bottom_b_act != 2'b00 ? bottom_b_act
                     : tick && match_b       ? match_b_act
                     : foc_b                 ? com_b : 2'b00;

    always @(posedge clk)
        if (!rst_n) begin
            oc_a <= 1'b0;  oc_b <= 1'b0;
        end else begin
            if (act_a == 2'b01) oc_a <= ~oc_a;
            else if (act_a[1])  oc_a <= act_a[0];
            if (act_b == 2'b01) oc_b <= ~oc_b;
            else if (act_b[1])  oc_b <= act_b[0];
        end

    assign oc0a = oc_a;
    assign oc0b = oc_b;
    // The output overrides the port when either COM bit is set, save COM = 01 in a PWM mode
    // with WGM03 clear, which leaves the pin to the port (DS pp. 70-71, 82).
    assign oc0a_over = |com_a && !(pwm && com_a == 2'b01 && !wgm[3]);
    assign oc0b_over = |com_b && !(pwm && com_b == 2'b01 && !wgm[3]);

    // An event whose flag is set already gives nothing: the ADC triggers on the rising edge
    // of a flag, and that flag has not risen (DS p. 93).
    reg [3:0] event_pulse;
    always @(posedge clk)
        if (!rst_n)  event_pulse <= 4'd0;
        else         event_pulse <= {set_ocfb && !tifr[2], set_ocfa && !tifr[1],
                                     set_tov && !tifr[0], set_icf && !tifr[5]};
    assign events = event_pulse;

    // ---- what the CPU reads ----
    // In the PWM modes the CPU sees the OCR0x buffers (DS p. 69).
    wire [15:0] ocr_a_cpu = pwm ? ocr_a_buf : ocr_a;
    wire [15:0] ocr_b_cpu = pwm ? ocr_b_buf : ocr_b;
    assign io_rdata =
        io_addr == TCCR0A ? {com_a, com_b, 2'b00, wgm[1:0]} :
        io_addr == TCCR0B ? {icnc, ices, 1'b0, wgm[3:2], cs} :
        io_addr == TCCR0C ? 8'd0 :                       // the FOC0x strobes read as zero
        io_addr == TIMSK0 ? {2'b00, timsk[5], 2'b00, timsk[2:0]} :
        io_addr == TIFR0  ? {2'b00, tifr[5], 2'b00, tifr[2:0]} :
        io_addr == TCNT0H ? temp :
        io_addr == TCNT0L ? tcnt[7:0] :
        io_addr == OCR0AH ? ocr_a_cpu[15:8] :
        io_addr == OCR0AL ? ocr_a_cpu[7:0] :
        io_addr == OCR0BH ? ocr_b_cpu[15:8] :
        io_addr == OCR0BL ? ocr_b_cpu[7:0] :
        io_addr == ICR0H  ? temp :
        io_addr == ICR0L  ? icr[7:0] :
        io_addr == GTCCR  ? {tsm, 6'd0, psr} : 8'd0;
endmodule

`default_nettype wire
