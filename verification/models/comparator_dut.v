// Behavioural model of the analog comparator of gf180-comparator, comparator_dut, for the
// digital tests. Never synthesized. The real comparator is design/comparator.spice of that
// repository at bfcd2ce (DR-0005); its pin names are kept, so that it can replace this
// model where the names are connected.
//
// What the comparator does, from the sibling's interface contract (sim/dut/README.md): clk
// is a strobe, low is reset and high is evaluate; dout is 1 when the positive input is
// above the negative one, and is held between strobes.
//
// Icarus has no analog nets. The pins that carry voltages are in the port list, as 1-bit
// inputs that a digital bench ties to 0: vinp, vinn, ibias, vdd and vss. The decision the
// analog input pair would make comes in on `above`, which is not a pin of the comparator.
`default_nettype none

module comparator_dut (
    input  wire vinp,
    input  wire vinn,
    input  wire clk,       // the strobe: it decides on its rising edge
    input  wire ibias,
    output reg  dout,      // 1 when AIN0 is above AIN1; held between strobes
    output wire doutb,
    input  wire vdd,
    input  wire vss,

    input  wire above      // test only: 1 when v(vinp) is above v(vinn)
);
    always @(posedge clk)
        dout <= ibias & above;

    assign doutb = ~dout;
endmodule

`default_nettype wire
