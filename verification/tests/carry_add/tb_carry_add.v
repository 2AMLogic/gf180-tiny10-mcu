// carry_add at the three widths the core uses.
`default_nettype none

module tb_carry_add (
    input  wire [7:0]  a8, b8,
    input  wire        cin8,
    output wire [7:0]  sum8, carries8,
    output wire        cout8,
    input  wire [8:0]  a9, b9,
    input  wire        cin9,
    output wire [8:0]  sum9, carries9,
    output wire        cout9,
    input  wire [15:0] a16, b16,
    input  wire        cin16,
    output wire [15:0] sum16, carries16,
    output wire        cout16
);
    carry_add #(.WIDTH(8)) u8 (a8, b8, cin8, sum8, carries8, cout8);
    carry_add #(.WIDTH(9)) u9 (a9, b9, cin9, sum9, carries9, cout9);
    carry_add #(.WIDTH(16)) u16 (a16, b16, cin16, sum16, carries16, cout16);
endmodule

`default_nettype wire
