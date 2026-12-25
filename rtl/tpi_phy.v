// The physical layer of the programming port, on the clock the programmer drives.
//
// It receives and sends the twelve-bit frames of the port: a start bit, eight
// data bits least significant first, an even parity bit and two stop bits
// (DS40002060A pp. 106-108). A frame of all zeros is a BREAK. The layer is
// reset while the session is off. The access layer is tpi.v, and README.md has
// the behaviour and the readings of the data sheet.
`default_nettype none

module tpi_phy (
    input  wire       clk,          // TPICLK, as the programmer drives it
    input  wire       session,     // high while the session is on; asynchronous
    input  wire       data_in,      // the TPIDATA pin
    output reg        data_oe,      // drive the pin with data_out; low: released
    output reg        data_out,
    output reg        rx_done,      // one clk: a character ended, well or badly
    output reg  [7:0] rx_data,      // its data bits
    output reg        rx_break,     // it was all zeros
    output reg        rx_error,     // a stop bit was low, or the parity bit was wrong
    input  wire [2:0] guard,        // GT2:0 of TPIPCR: idle bits before a reply
    input  wire       tx_start,     // one clk: send tx_byte
    input  wire       tx_mem,       // with tx_start: two clocks went on reading the program memory
    input  wire [7:0] tx_byte,
    output reg        collision     // one clk: the programmer pulled the pin low during a reply
);
    localparam [1:0] TX_IDLE = 2'd0, TX_GUARD = 2'd1, TX_SHIFT = 2'd2;

    reg [1:0]  tx_state;
    wire       transmitting = tx_state != TX_IDLE;

    // ---- reception ----
    // The programmer is asked to keep the pin high for 16 clocks after the reset
    // (DS p. 105). A frame that starts earlier is not promised anything: here it
    // is not seen. Bits are sampled at rising edges (DS p. 107).
    reg [4:0]  since_start;      // clocks since the session began
    reg        in_frame;
    reg [3:0]  bit_cnt;          // the next sample is this one after the start bit
    reg [10:0] shreg;            // the start bit, then each sample, lowest first
    reg        in_break;         // a BREAK was received and the line has not been high since

    always @(posedge clk or negedge session) begin
        if (!session) begin
            since_start <= 5'd0;
            in_frame    <= 1'b0;
            bit_cnt     <= 4'd0;
            rx_done     <= 1'b0;
            rx_break    <= 1'b0;
            rx_error    <= 1'b0;
            in_break    <= 1'b0;
        end else begin
            if (data_in)
                in_break <= 1'b0;
            rx_done  <= 1'b0;
            rx_break <= 1'b0;
            rx_error <= 1'b0;
            if (!since_start[4])
                since_start <= since_start + 5'd1;
            if (transmitting)
                in_frame <= 1'b0;         // the receiver is off during a reply
            else if (!in_frame) begin
                // A BREAK may be longer than a frame (DS p. 109): its later zeros
                // are not a start bit, so the line has to be high first.
                if (since_start[4] && !in_break && !data_in) begin
                    in_frame <= 1'b1;
                    bit_cnt  <= 4'd1;
                    shreg    <= 11'd0;
                end
            end else begin
                // When the eleventh bit after the start bit arrives, shreg holds the
                // start bit in bit 0, the data in bits 8:1, the parity in bit 9 and
                // the first stop bit in bit 10.
                if (bit_cnt == 4'd11) begin
                    in_frame <= 1'b0;
                    bit_cnt  <= 4'd0;
                    rx_done  <= 1'b1;
                    rx_data  <= shreg[8:1];
                    rx_break <= !(|{data_in, shreg});
                    in_break <= !(|{data_in, shreg});
                    rx_error <= !(data_in && shreg[10]) || ((^shreg[8:1]) != shreg[9]);
                end else begin
                    shreg   <= {data_in, shreg[10:1]};
                    bit_cnt <= bit_cnt + 4'd1;
                end
            end
        end
    end

    // ---- transmission ----
    // The access layer asks for a reply with tx_start. The line is then to stay
    // idle for the guard time and two bits more before the start bit (DS p. 108),
    // counted from the last stop bit of the instruction. Some of those bits pass
    // in this port in any case: rx_done, tx_start and the load of this counter
    // take a clock each, and a read of the program memory two more. So the line
    // is idle for at least three bit times, five for the program memory, and the
    // counter holds only what the guard time asks beyond that.
    reg [7:0]  idle_cnt;         // idle clocks still to wait
    reg [3:0]  tx_bit;           // the bit the programmer samples next; 0 is the start bit
    reg [11:0] tx_shift;         // start, data, parity, stop, stop: the next is bit 0

    // GT2:0 to idle bits (DS Table 15-13)
    function [7:0] guard_bits;
        input [2:0] gt;
        case (gt)
            3'd0: guard_bits = 8'd128;
            3'd1: guard_bits = 8'd64;
            3'd2: guard_bits = 8'd32;
            3'd3: guard_bits = 8'd16;
            3'd4: guard_bits = 8'd8;
            3'd5: guard_bits = 8'd4;
            3'd6: guard_bits = 8'd2;
            default: guard_bits = 8'd0;
        endcase
    endfunction

    // The clocks already spent, less the two bits that the data sheet adds
    wire [1:0] spent = tx_mem ? 2'd3 : 2'd1;

    always @(posedge clk or negedge session) begin
        if (!session) begin
            tx_state   <= TX_IDLE;
            tx_bit     <= 4'd0;
            tx_shift   <= 12'hFFF;
            collision  <= 1'b0;
        end else begin
            collision <= 1'b0;
            case (tx_state)
                TX_IDLE:
                    if (tx_start) begin
                        tx_shift  <= {2'b11, ^tx_byte, tx_byte, 1'b0};
                        idle_cnt  <= guard_bits(guard) > {6'd0, spent} ?
                                     guard_bits(guard) - {6'd0, spent} : 8'd0;
                        tx_state  <= TX_GUARD;
                    end
                TX_GUARD:
                    if (idle_cnt == 8'd0) begin
                        tx_state <= TX_SHIFT;
                        tx_bit   <= 4'd0;
                    end else
                        idle_cnt <= idle_cnt - 8'd1;
                TX_SHIFT: begin
                    // The falling edge before this one put tx_shift[0] on the pin.
                    tx_shift <= {1'b1, tx_shift[11:1]};
                    // While a one is not driven, the pin should be high. Low means the
                    // programmer is driving too: stop and let the access layer recover.
                    if (!data_oe && !data_in) begin
                        collision <= 1'b1;
                        tx_state  <= TX_IDLE;
                    end else if (tx_bit == 4'd11)
                        tx_state <= TX_IDLE;
                    else
                        tx_bit <= tx_bit + 4'd1;
                end
                default: tx_state <= TX_IDLE;
            endcase
        end
    end

    // The pin changes at falling edges (DS p. 107). A zero is always driven, and a
    // one only when it follows a zero: then the pin is released and the pull-up
    // keeps it high, which is what makes a collision visible (DS p. 108).
    reg prev_bit;                 // the bit sent before the one in tx_shift[0]

    always @(negedge clk or negedge session) begin
        if (!session) begin
            data_oe  <= 1'b0;
            data_out <= 1'b1;
            prev_bit <= 1'b0;
        end else if (tx_state == TX_SHIFT) begin
            data_out <= tx_shift[0];
            data_oe  <= ~tx_shift[0] | ~prev_bit;
            prev_bit <= tx_shift[0];
        end else begin
            data_oe  <= 1'b0;
            data_out <= 1'b1;
        end
    end
endmodule

`default_nettype wire
