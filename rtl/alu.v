// The register, ALU and status-bit instructions: decode, result and flags.
//
// Combinational. The encodings and flag rules are from the instruction set
// manual, DS40002198B; verification/tests/core/isa.py has the page for each.
`default_nettype none

module alu (
    input  wire [15:0] instr,
    input  wire [7:0]  rd,           // destination register, before
    input  wire [7:0]  rr,
    input  wire [7:0]  sreg,         // I T H S V N Z C

    output reg         known,        // instr is one of the instructions here
    output reg         write,        // result goes to the destination register
    output wire [7:0]  result,
    output wire [7:0]  sreg_next
);
    localparam C = 0, Z = 1, T = 6;  // SREG bits

    // SREG bits that a kind of instruction updates: H S V N Z C
    localparam [7:0] ARITHMETIC = 8'b0011_1111,
                     SHIFT      = 8'b0001_1111,
                     LOGIC      = 8'b0001_1110,
                     C_ONLY     = 8'b0000_0001,
                     T_ONLY     = 8'b0100_0000;

    // Of the two-operand encodings, those from 0x3000 up have a constant.
    wire [7:0] operand  = instr[15:12] < 4'h3 ? rr : {instr[11:8], instr[3:0]};
    wire [7:0] reg_bit  = 8'd1 << instr[2:0];
    wire [7:0] sreg_bit = 8'd1 << instr[6:4];

    // Set by the decoder below
    reg       add, sub;              // result is x + y or x - y, else `other`
    reg       with_carry;
    reg       shift;                 // `other` is rd shifted right
    reg [7:0] x, y, other;
    reg [7:0] update;                // SREG bits to change
    reg       direct, direct_value;  // they take this value, not a computed one

    // x - y - borrow is x + ~y + !borrow, and a borrow out is an inverted carry.
    // The operands are chosen by the instruction, which arrives from the memory
    // late in the clock, so the sum is made by the adder with parallel carries.
    wire       adder  = add | sub;
    wire [7:0] addend = sub ? ~y : y;
    wire       cin    = sub ^ (with_carry & sreg[C]);
    wire [7:0] sum, carries;
    wire       cout;

    carry_add #(.WIDTH(8)) u_add (
        .a(x), .b(addend), .cin(cin), .sum(sum), .carries(carries), .cout(cout)
    );

    assign result = adder ? sum : other;

    // Apart from the adder and the shifts, only COM updates C, and it sets C.
    wire h = carries[4] ^ sub;
    wire c = adder ? cout ^ sub : shift ? rd[0] : 1'b1;
    wire n = result[7];
    wire v = adder ? (x[7] == addend[7]) & (n != x[7]) : shift & (n ^ c);
    wire s = n ^ v;
    // SBC, SBCI and CPC clear Z but never set it, so that Z covers every byte.
    wire z = (result == 8'd0) & (sreg[Z] | ~(sub & with_carry));

    wire [7:0] value = direct ? {8{direct_value}} : {2'b00, h, s, v, n, z, c};
    assign sreg_next = (sreg & ~update) | (value & update);

    always @* begin
        known        = 1'b1;
        write        = 1'b1;
        add          = 1'b0;
        sub          = 1'b0;
        with_carry   = 1'b0;
        shift        = 1'b0;
        x            = rd;
        y            = operand;
        other        = operand;
        update       = 8'd0;
        direct       = 1'b0;
        direct_value = 1'b0;

        casez (instr)
            // ADD
            16'b0000_11??_????_????: begin add = 1; update = ARITHMETIC; end
            // ADC
            16'b0001_11??_????_????: begin add = 1; update = ARITHMETIC; with_carry = 1; end
            // SUB, SUBI
            16'b0001_10??_????_????,
            16'b0101_????_????_????: begin sub = 1; update = ARITHMETIC; end
            // SBC, SBCI
            16'b0000_10??_????_????,
            16'b0100_????_????_????: begin sub = 1; update = ARITHMETIC; with_carry = 1; end
            // CP, CPI
            16'b0001_01??_????_????,
            16'b0011_????_????_????: begin sub = 1; update = ARITHMETIC; write = 0; end
            // CPC
            16'b0000_01??_????_????: begin sub = 1; update = ARITHMETIC; with_carry = 1; write = 0; end
            // NEG, INC, DEC
            16'b1001_010?_????_0001: begin sub = 1; update = ARITHMETIC; x = 8'd0; y = rd; end
            16'b1001_010?_????_0011: begin add = 1; update = LOGIC; y = 8'd1; end
            16'b1001_010?_????_1010: begin sub = 1; update = LOGIC; y = 8'd1; end
            // AND, ANDI
            16'b0010_00??_????_????,
            16'b0111_????_????_????: begin other = rd & operand; update = LOGIC; end
            // OR, ORI
            16'b0010_10??_????_????,
            16'b0110_????_????_????: begin other = rd | operand; update = LOGIC; end
            // EOR, COM
            16'b0010_01??_????_????: begin other = rd ^ operand; update = LOGIC; end
            16'b1001_010?_????_0000: begin other = ~rd; update = LOGIC | C_ONLY; end
            // LSR, ROR, ASR, SWAP
            16'b1001_010?_????_0110: begin other = {1'b0, rd[7:1]}; shift = 1; update = SHIFT; end
            16'b1001_010?_????_0111: begin other = {sreg[C], rd[7:1]}; shift = 1; update = SHIFT; end
            16'b1001_010?_????_0101: begin other = {rd[7], rd[7:1]}; shift = 1; update = SHIFT; end
            16'b1001_010?_????_0010: other = {rd[3:0], rd[7:4]};
            // MOV, LDI
            16'b0010_11??_????_????,
            16'b1110_????_????_????: other = operand;
            // BLD, BST
            16'b1111_100?_????_0???: other = sreg[T] ? rd | reg_bit : rd & ~reg_bit;
            16'b1111_101?_????_0???: begin
                write = 0; update = T_ONLY; direct = 1; direct_value = |(rd & reg_bit);
            end
            // BSET, BCLR
            16'b1001_0100_????_1000: begin
                write = 0; update = sreg_bit; direct = 1; direct_value = ~instr[7];
            end
            default: begin known = 0; write = 0; end
        endcase
    end
endmodule

`default_nettype wire
