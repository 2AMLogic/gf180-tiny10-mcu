// The bytes that a program and the programming port read at data addresses
// 0x3F00 to 0x3FC3: the lock bits, the configuration byte, the calibration byte
// and the signature (DS40002060A pp. 25, 116-118). How they are stored is
// DR-0004 and DR-0006; README.md has the behaviour.
//
// The configuration and calibration bytes are registers. Only a power-on reset
// clears them. The lock bits read as unlocked and the signature is fixed in
// logic, so neither can be written.
`default_nettype none

module nvm_regs (
    input  wire       por_n,        // power-on reset, asynchronous
    // The loader: the programming port now. Each strobe is one ld_clk cycle.
    input  wire       ld_clk,
    input  wire       cfg_write,
    input  wire [7:0] cfg_data,
    input  wire       cfg_erase,    // the configuration section is erased
    input  wire       cal_write,
    input  wire [7:0] cal_data,
    input  wire       cal_erase,
    // To the clock and reset block: the bits that are latched at reset or at the
    // end of a session (DS p. 117), and whether a calibration byte was ever written
    output wire [7:0] cfg_byte,       // 2 CKOUT, 1 WDTON, 0 RSTDISBL; the others read 1
    output wire [7:0] calibration,
    output wire       cal_valid,
    // Two readers of the same bytes, which never read at once: the core, and the
    // loader. The address is the data address 0x3F00 to 0x3FFF.
    input  wire [9:0] core_addr,
    output wire [7:0] core_byte,
    input  wire [9:0] ld_addr,
    output wire [7:0] ld_byte
);
    // The device signature in address order: the maker at 0x3FC0, then the two
    // device bytes. The value waits for O12; this is the suggestion of DR-0004.
    parameter [23:0] SIGNATURE = 24'h10_54_A5;

    reg [7:0] cfg;              // the configuration byte: unprogrammed bits read 1
    reg [7:0] cal;              // the calibration byte
    reg       cal_seen;

    always @(posedge ld_clk or negedge por_n)
        if (!por_n) begin
            cfg      <= 8'hFF;
            cal      <= 8'hFF;
            cal_seen <= 1'b0;
        end else begin
            if (cfg_erase)            cfg <= 8'hFF;
            else if (cfg_write)       cfg <= 8'hF8 | cfg_data[2:0];
            if (cal_erase)            cal <= 8'hFF;
            else if (cal_write)       cal <= cal_data;
            if (cal_erase)            cal_seen <= 1'b0;
            else if (cal_write)       cal_seen <= 1'b1;
        end

    assign cfg_byte    = cfg;
    assign calibration = cal;
    assign cal_valid   = cal_seen;

    function [7:0] byte_at;
        input [9:0] a;
        case (a)
            10'h300, 10'h301: byte_at = 8'hFF;               // lock bits: unlocked
            10'h340:          byte_at = cfg;                 // configuration byte 0
            10'h380:          byte_at = cal;                 // calibration byte
            10'h3C0:          byte_at = SIGNATURE[7:0];
            10'h3C1:          byte_at = SIGNATURE[15:8];
            10'h3C2:          byte_at = SIGNATURE[23:16];
            default:          byte_at = 8'h00;               // reserved
        endcase
    endfunction

    assign core_byte = byte_at(core_addr);
    assign ld_byte   = byte_at(ld_addr);
endmodule

`default_nettype wire
