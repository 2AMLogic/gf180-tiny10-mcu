// Behavioural model of the ADC analog block of gf180-sar-adc, ADC_BLOCK, for the digital
// tests. Never synthesized. The real block is layout/adc-top/adc_block.spice of that
// repository at 7a03c75 (DR-0005); its pin names are kept, so that it can replace this
// model where the names are connected.
//
// What the block does, from the sibling's own sources at that commit: each capacitor cell
// of each side has three switches besides the input switch. rel_* puts its bottom plate on
// V_CM, hi_* on V_REF and lo_* on ground; one of them is closed while its pin is high, and
// none while the input switch sel_in is closed. tp_gn holds the top plates on V_CM while
// high: its falling edge is the sampling instant. The comparator is strobed by cmpclk and
// says whether the p-side top plate is above the n-side one. The sequencer inverts that
// once (sar_ctrl.v), so dout means "the DAC is above the input".
//
// Icarus has no analog nets. The pins that carry voltages are in the port list, as 1-bit
// inputs that a digital bench ties to 0: pinp, pinn, vref, vcm, vdd, vss and ibias, which
// here is only the bias enable. The input voltages come in as codes on vinp_code and
// vinn_code, which are not pins of the block: units of V_REF / 4096, 0 to 4095.
//
// The decision is the sibling's ideal shadow (design/adc-top/gen_adc_top.py, shadow_dac):
// the residue (V_INN - V_INP) + dac_p - dac_n in units of V_REF / 1024, with
// dac_s = sum over the cells of w * (hi - lo), compared with zero.
`default_nettype none

module adc_block (
    input  wire        cmpclk,      // the comparator strobe: it decides on its rising edge
    output reg         dout,        // 1 when the p-side top plate is above the n-side one; held
    output wire        doutb,
    input  wire        sel_in,      // the bottom plates follow the inputs while high
    input  wire        tp_gn,       // the top plates are on V_CM while high

    // the switches of the p side, then the n side, weights 256 down to 1
    input  wire        rel_256_p, hi_256_p, lo_256_p,
    input  wire        rel_128_p, hi_128_p, lo_128_p,
    input  wire        rel_64_p, hi_64_p, lo_64_p,
    input  wire        rel_32_p, hi_32_p, lo_32_p,
    input  wire        rel_16_p, hi_16_p, lo_16_p,
    input  wire        rel_8_p, hi_8_p, lo_8_p,
    input  wire        rel_4_p, hi_4_p, lo_4_p,
    input  wire        rel_2_p, hi_2_p, lo_2_p,
    input  wire        rel_1_p, hi_1_p, lo_1_p,
    input  wire        rel_256_n, hi_256_n, lo_256_n,
    input  wire        rel_128_n, hi_128_n, lo_128_n,
    input  wire        rel_64_n, hi_64_n, lo_64_n,
    input  wire        rel_32_n, hi_32_n, lo_32_n,
    input  wire        rel_16_n, hi_16_n, lo_16_n,
    input  wire        rel_8_n, hi_8_n, lo_8_n,
    input  wire        rel_4_n, hi_4_n, lo_4_n,
    input  wire        rel_2_n, hi_2_n, lo_2_n,
    input  wire        rel_1_n, hi_1_n, lo_1_n,

    // the pins that are voltages on the real block: a digital bench ties them
    input  wire        pinp,
    input  wire        pinn,
    input  wire        vref,
    input  wire        vcm,
    input  wire        vdd,
    input  wire        vss,
    input  wire        ibias,       // the comparator's bias is on

    // test only: the inputs as codes
    input  wire [11:0] vinp_code,
    input  wire [11:0] vinn_code
);
    wire [8:0] rel_p = {rel_1_p, rel_2_p, rel_4_p, rel_8_p, rel_16_p, rel_32_p, rel_64_p, rel_128_p, rel_256_p};   // bit 0 is weight 256
    wire [8:0] rel_n = {rel_1_n, rel_2_n, rel_4_n, rel_8_n, rel_16_n, rel_32_n, rel_64_n, rel_128_n, rel_256_n};   // bit 0 is weight 256
    wire [8:0] hi_p = {hi_1_p, hi_2_p, hi_4_p, hi_8_p, hi_16_p, hi_32_p, hi_64_p, hi_128_p, hi_256_p};   // bit 0 is weight 256
    wire [8:0] hi_n = {hi_1_n, hi_2_n, hi_4_n, hi_8_n, hi_16_n, hi_32_n, hi_64_n, hi_128_n, hi_256_n};   // bit 0 is weight 256
    wire [8:0] lo_p = {lo_1_p, lo_2_p, lo_4_p, lo_8_p, lo_16_p, lo_32_p, lo_64_p, lo_128_p, lo_256_p};   // bit 0 is weight 256
    wire [8:0] lo_n = {lo_1_n, lo_2_n, lo_4_n, lo_8_n, lo_16_n, lo_32_n, lo_64_n, lo_128_n, lo_256_n};   // bit 0 is weight 256

    // The sample: the difference follows the inputs while the top plates are on V_CM and is
    // held from the falling edge of tp_gn.
    reg signed [14:0] sampled;
    always @*
        if (tp_gn) sampled = $signed({1'b0, vinp_code}) - $signed({1'b0, vinn_code});

    // The residue in units of V_REF / 4096: four times the DAC sum, less the sampled
    // difference. dout is its sign.
    reg signed [14:0] residue;
    integer k;
    always @* begin
        residue = 15'sd0;
        for (k = 0; k < 9; k = k + 1)
            residue = residue
                     + (hi_p[k] ? (15'sd256 >> k) : 15'sd0) - (lo_p[k] ? (15'sd256 >> k) : 15'sd0)
                     - (hi_n[k] ? (15'sd256 >> k) : 15'sd0) + (lo_n[k] ? (15'sd256 >> k) : 15'sd0);
        residue = residue * 15'sd4 - sampled;
    end

    // The strobe is low in the clock the switches move and high from its falling edge, so
    // the decision is taken after they have settled and is held for the sequencer's edge.
    always @(posedge cmpclk)
        if (!ibias) dout <= 1'b0;
        else        dout <= residue > 15'sd0;

    assign doutb = ~dout;
endmodule

`default_nettype wire
