// An adder whose carries are found in parallel, in the way of Kogge and Stone.
//
// A ripple adder is as deep as it is wide. The three adders of the core all
// add something that arrives late in the clock: an offset from the instruction,
// a pointer, or an operand. So the carries are made in log2 steps: in step l,
// bit i takes in the 2^(l-1) bits below it.
`default_nettype none

module carry_add #(
    parameter WIDTH = 9
) (
    input  wire            [WIDTH-1:0] a,
    input  wire            [WIDTH-1:0] b,
    input  wire                       cin,
    output wire            [WIDTH-1:0] sum,
    output wire            [WIDTH-1:0] carries,  // the carry into each bit
    output wire                       cout        // the carry out of the top bit
);
    localparam LEVELS = $clog2(WIDTH);

    wire [WIDTH-1:0] prop = a ^ b;   // this bit passes a carry on
    // this bit makes one, from its inputs or, for bit 0, from cin
    wire [WIDTH-1:0] gen = (a & b) | (prop & {{WIDTH-1{1'b0}}, cin});

    // [l][i]: bits i - 2^l + 1 up to i, together, make a carry, and pass one on
    wire [WIDTH-1:0] all_g [0:LEVELS];
    wire [WIDTH-1:0] all_p [0:LEVELS];
    assign all_g[0] = gen;
    assign all_p[0] = prop;

    genvar l, i;
    generate
        for (l = 1; l <= LEVELS; l = l + 1) begin : level
            for (i = 0; i < WIDTH; i = i + 1) begin : place
                if (i < (1 << (l - 1))) begin : fewer
                    assign all_g[l][i] = all_g[l - 1][i];
                    assign all_p[l][i] = all_p[l - 1][i];
                end else begin : merge
                    assign all_g[l][i] = all_g[l - 1][i] |
                                         all_p[l - 1][i] & all_g[l - 1][i - (1 << (l - 1))];
                    assign all_p[l][i] = all_p[l - 1][i] & all_p[l - 1][i - (1 << (l - 1))];
                end
            end
        end
    endgenerate

    // The carry into bit i is made by the bits below it, all of them by LEVELS.
    assign carries = {all_g[LEVELS][WIDTH-2:0], cin};
    assign cout    = all_g[LEVELS][WIDTH-1];
    assign sum     = prop ^ carries;
endmodule

`default_nettype wire
