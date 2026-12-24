// The access layer of the programming port and the memory controller, on the
// clock the programmer drives. The physical layer is tpi_phy.v.
//
// Each message is an instruction byte and then, for all but SKEY, one operand
// byte. Read instructions are answered with a byte from the port (DS40002060A
// pp. 108-112). The memory controller takes the commands of Table 16-10 and maps
// them onto the program memory and the registers of nvm_regs.v, as DR-0004 and
// DR-0007 say. README.md has the behaviour and the readings.
`default_nettype none

module tpi (
    input  wire       clk,          // TPICLK, as the programmer drives it
    input  wire       por_n,        // power-on reset, asynchronous
    input  wire       rst_pin_n,    // the RESET pin: low is the enable of the port
    input  wire       data_in,      // the TPIDATA pin
    output wire       data_oe,      // what to drive it with
    output wire       data_out,
    output wire       session,      // the session is on: RESET is low, NVM programming is
                                    // still enabled (DS pp. 106, 114), or an erase is running
    // The program memory, through sram_port
    output wire       mem_cen,      // active low
    output wire       mem_gwen,     // 0: a write
    output wire [31:0] mem_wen,     // active low, one bit per data bit
    output wire [7:0] mem_addr,
    output wire [31:0] mem_data,
    input  wire [31:0] mem_q,
    // What a program reads at data addresses 0x3F00 to 0x3FC3
    input  wire [9:0] core_addr,
    output wire [7:0] core_byte,
    // To the clock and reset block
    output wire [7:0] cfg_byte,
    output wire [7:0] calibration,
    output wire       cal_valid,
    // To sram_port: a session has written or erased the program memory since power-on
    output reg        loaded
);
    // The device signature in address order: the maker at 0x3FC0, then the two
    // device bytes. The value waits for O12; this is the suggestion of DR-0004.
    parameter [23:0] SIGNATURE = 24'h10_54_A5;

    localparam [5:0] NVMCSR = 6'h32, NVMCMD = 6'h33;                // DS p. 123
    localparam [3:0] TPISR = 4'h0, TPIPCR = 4'h2, TPIIR = 4'hF;     // DS p. 112
    localparam [5:0] NO_OPERATION = 6'h00, CHIP_ERASE = 6'h10,
                      SECTION_ERASE = 6'h14, WORD_WRITE = 6'h1D;   // DS Table 16-10
    // The enable key of Table 15-10, sent least significant byte first
    localparam [63:0] NVM_KEY = 64'h1289AB45_CDD888FF;
    localparam [5:0] CODE = 6'h10;                                 // data 0x4000 to 0x43FF

    localparam [2:0] IDLE = 3'd0,      // waiting for an instruction
                      KEY = 3'd1,      // the eight bytes after SKEY
                      OPERAND = 3'd2,  // the byte after the other instructions
                      READ = 3'd3,     // a byte is being read from the program memory
                      ERROR = 3'd4;    // until a BREAK

    // ---- the session ----
    // Programming that was enabled stays enabled after RESET is released, so
    // only a power cycle ends that session (DS p. 106). An erase also holds the
    // session until its last word, so that RESET never cuts a write of the memory
    // at a moment that has nothing to do with the clock (DR-0007). Everything but
    // these two is reset when a session ends.
    reg  nvmen;
    reg  busy;                     // NVMBSY: an erase of the program memory is running
    reg  erase_tail;               // the clock after an erase's last write
    assign session = ~rst_pin_n | nvmen | busy | erase_tail;

    // ---- the physical layer ----
    wire       rx_done, rx_break, rx_error, collide;
    wire [7:0] rx_data;
    reg        tx_start;
    reg        tx_mem;             // with tx_start: the byte was read from the program memory
    reg [7:0]  tx_byte;
    reg [2:0]  guard;

    tpi_phy u_phy (
        .clk(clk), .session(session), .data_in(data_in),
        .data_oe(data_oe), .data_out(data_out),
        .rx_done(rx_done), .rx_data(rx_data), .rx_break(rx_break), .rx_error(rx_error),
        .guard(guard), .tx_start(tx_start), .tx_mem(tx_mem), .tx_byte(tx_byte), .collision(collide)
    );

    // ---- the state ----
    reg [2:0]  state;
    reg [15:0] pr;                 // the Pointer Register
    reg [5:0]  nvmcmd;
    reg [7:0]  erase_cnt;          // the word being erased, from the last one down
    reg [7:0]  low_byte;           // the low byte of a word, until the high byte comes
    reg        have_low;           // low_byte holds one that no word write has used yet
    reg [2:0]  key_cnt;
    reg        key_ok;
    reg [7:0]  insn;               // the instruction whose operand is expected
    reg [1:0]  read_lane;          // the byte lane of the word being read
    reg [1:0]  read_cnt;
    reg        touched;            // one clk: the program memory was written or is being erased

    reg        mem_rd, mem_wr;     // one clk: the memory takes the cycle at the next edge
    reg [7:0]  mem_a;
    reg [31:0] mem_d, mem_wmask;
    reg        cfg_write, cfg_erase, cal_write, cal_erase;

    // ---- decoding ----
    // An instruction is a byte; its bits are named as in Tables 15-2 to 15-9.
    // A frame of all zeros is a BREAK wherever it comes, an operand or a key byte
    // included (DS pp. 106, 109). The byte 0x00 has its stop bits high, so it is not
    // one. A frame with a wrong parity or stop bit gives no byte at all.
    wire       take = rx_done && !collide && !rx_break && !rx_error;
    wire [7:0] b = rx_data;
    wire       is_sld   = b[7:4] == 4'h2 && b[3] == 1'b0 && b[1:0] == 2'b00,  // 0010 0a00
               is_sst   = b[7:4] == 4'h6 && b[3] == 1'b0 && b[1:0] == 2'b00,  // 0110 0a00
               is_sstpr = b[7:3] == 5'b01101,                                 // 0110 100a
               is_sin   = ~b[7] & b[4],                                       // 0aa1 aaaa
               is_sout  =  b[7] & b[4],                                       // 1aa1 aaaa
               is_sldcs = b[7:4] == 4'h8,                                     // 1000 aaaa
               is_sstcs = b[7:4] == 4'hC,                                     // 1100 aaaa
               is_skey  = b == 8'hE0;                                         // 1110 0000
    // The six bits of an I/O address sit around the fixed bit of the opcode
    wire [5:0] a_io = {b[6:5], b[3:0]};
    // The instruction whose operand is expected, decoded the same way
    wire [7:0] i = insn;
    wire       i_sout = i[7] & i[4];
    wire [5:0] ai_io = {i[6:5], i[3:0]};

    // ---- what a read gives ----
    wire [7:0] ld_byte;
    nvm_regs #(.SIGNATURE(SIGNATURE)) u_regs (
        .por_n(por_n), .ld_clk(clk),
        .cfg_write(cfg_write), .cfg_data(low_byte), .cfg_erase(cfg_erase),
        .cal_write(cal_write), .cal_data(low_byte), .cal_erase(cal_erase),
        .cfg_byte(cfg_byte), .calibration(calibration), .cal_valid(cal_valid),
        .core_addr(core_addr), .core_byte(core_byte),
        .ld_addr(pr[9:0]), .ld_byte(ld_byte)
    );

    function [7:0] io_byte;        // what I/O space holds for the port
        input [5:0] a;
        if (a == NVMCSR)      io_byte = {busy, 7'd0};
        else if (a == NVMCMD) io_byte = {2'd0, nvmcmd};
        else                  io_byte = 8'd0;
    endfunction

    function [7:0] css_byte;       // the Control and Status Space (DS Table 15-11)
        input [3:0] a;
        if (a == TPISR)       css_byte = {6'd0, nvmen, 1'b0};
        else if (a == TPIPCR) css_byte = {5'd0, guard};
        else if (a == TPIIR)  css_byte = 8'h80;
        else                  css_byte = 8'd0;
    endfunction

    // The data space through the Pointer Register. Program memory is read
    // through the port, so it is not here.
    wire in_flash = pr[15:10] == CODE;                      // 0x4000 to 0x43FF
    function [7:0] ds_byte;
        input [15:0] a;
        if (a[15:8]  == 8'h3F)     ds_byte = ld_byte;
        else if (a[15:6] == 10'd0) ds_byte = io_byte(a[5:0]);
        else                       ds_byte = 8'd0;
    endfunction

    // ---- the program memory ----
    // An erase writes one word a clock, from the last to the first, so it ends
    // only while the programmer keeps clocking. One read cycle follows the last
    // write, with the address, data and masks unchanged: the chip enable is then
    // held for a whole TPICLK after that write, and the session, which may end
    // after this cycle, cuts the enable of a read and not of a write.
    wire erasing = busy | erase_tail;
    assign mem_cen  = ~(mem_rd | mem_wr | erasing);
    assign mem_gwen = ~(mem_wr | busy);
    assign mem_addr = erasing ? erase_cnt : mem_a;
    assign mem_data = erasing ? 32'hFFFF_FFFF : mem_d;   // an erased word is all ones
    assign mem_wen  = erasing ? 32'd0 : mem_wmask;

    // ---- the registers a session does not reset ----
    // A session cannot end while nvmen, busy or erase_tail is set, so none needs a clear of
    // its own; one from `session` would be a loop through the register itself.
    always @(posedge clk or negedge por_n)
        if (!por_n) nvmen <= 1'b0;
        else if (take && state == OPERAND && i[7:4] == 4'hC && i[3:0] == TPISR)
            nvmen <= nvmen & b[1];       // NVM programming is disabled by writing a zero
        else if (take && state == KEY && key_cnt == 3'd7 && key_ok && b == NVM_KEY[63:56])
            nvmen <= 1'b1;               // the whole key was right

    // An SST of the code section with an erase command starts the erase.
    wire erase_start = take && state == OPERAND && i[7:4] == 4'h6 && !i[3] && nvmen && !busy &&
                       in_flash && (nvmcmd == CHIP_ERASE || nvmcmd == SECTION_ERASE);

    always @(posedge clk or negedge por_n)
        if (!por_n)                         busy <= 1'b0;
        else if (erase_start)               busy <= 1'b1;
        else if (busy && erase_cnt == 8'd0) busy <= 1'b0;

    always @(posedge clk or negedge por_n)
        if (!por_n) erase_tail <= 1'b0;
        else        erase_tail <= busy && erase_cnt == 8'd0;

    // Only a power-on reset clears it, so the program runs again after any other reset.
    always @(posedge clk or negedge por_n)
        if (!por_n)       loaded <= 1'b0;
        else if (touched) loaded <= 1'b1;

    // ---- one clock ----
    always @(posedge clk or negedge session) begin
        if (!session) begin
            state <= IDLE;  pr <= 16'd0;  nvmcmd <= NO_OPERATION;
            erase_cnt <= 8'd0;  low_byte <= 8'd0;  have_low <= 1'b0;  key_cnt <= 3'd0;  key_ok <= 1'b0;
            insn <= 8'd0;  read_lane <= 2'd0;  read_cnt <= 2'd0;  guard <= 3'd0;
            tx_start <= 1'b0;  tx_mem <= 1'b0;  tx_byte <= 8'd0;  touched <= 1'b0;
            mem_rd <= 1'b0;  mem_wr <= 1'b0;  mem_a <= 8'd0;  mem_d <= 32'd0;
            mem_wmask <= 32'hFFFF_FFFF;
            cfg_write <= 1'b0;  cfg_erase <= 1'b0;  cal_write <= 1'b0;  cal_erase <= 1'b0;
        end else begin
            tx_start <= 1'b0;  tx_mem <= 1'b0;  mem_rd <= 1'b0;  mem_wr <= 1'b0;  touched <= 1'b0;
            cfg_write <= 1'b0;  cfg_erase <= 1'b0;  cal_write <= 1'b0;  cal_erase <= 1'b0;

            if (busy) begin
                touched <= 1'b1;
                if (erase_cnt != 8'd0) erase_cnt <= erase_cnt - 8'd1;
            end

            // Every exception aborts what is going on, and a BREAK is the way back.
            if (collide)
                state <= ERROR;
            else if (rx_done && rx_break)
                state <= IDLE;
            else if (rx_done && rx_error)
                state <= ERROR;
            else if (take) begin
                    case (state)
                        IDLE: begin
                            if (b == 8'h24) pr <= pr + 16'd1;      // SLD with post-increment
                            if (is_sld) begin
                                if (in_flash && !busy) begin
                                    mem_rd    <= 1'b1;            // the byte comes from the memory
                                    mem_a     <= pr[9:2];
                                    read_lane <= pr[1:0];
                                    read_cnt  <= 2'd2;
                                    state     <= READ;
                                end else begin
                                    tx_byte  <= in_flash ? 8'd0 : ds_byte(pr);
                                    tx_start <= 1'b1;
                                end
                            end else if (is_sin) begin
                                tx_byte  <= io_byte(a_io);
                                tx_start <= 1'b1;
                            end else if (is_sldcs) begin
                                tx_byte  <= css_byte(b[3:0]);
                                tx_start <= 1'b1;
                            end else if (is_skey) begin
                                state   <= KEY;
                                key_cnt <= 3'd0;
                                key_ok  <= 1'b1;
                            end else if (is_sst || is_sstpr || is_sout || is_sstcs) begin
                                state <= OPERAND;
                                insn  <= b;
                            end else
                                state <= ERROR;          // not an instruction of the port
                        end
                        KEY: begin
                            if (b != NVM_KEY[8 * key_cnt +: 8]) key_ok <= 1'b0;
                            if (key_cnt == 3'd7) begin
                                state <= IDLE;               // the enable bit is set in its own register
                            end else
                                key_cnt <= key_cnt + 3'd1;
                        end
                        OPERAND: begin
                            state <= IDLE;
                            if (i_sout) begin
                                // Only the command register takes a write, and not while
                                // the controller is busy (DS p. 119)
                                if (ai_io == NVMCMD && nvmen && !busy) nvmcmd <= b[5:0];
                            end else if (i[7:4] == 4'hC) begin         // SSTCS
                                if (i[3:0] == TPIPCR)
                                    guard <= b[2:0];
                            end else if (i[7:3] == 5'b01101) begin    // SSTPR
                                if (i[0]) pr[15:8] <= b;
                                else      pr[7:0]  <= b;
                            end else begin                            // SST
                                if (i == 8'h64) pr <= pr + 16'd1;
                                write_data(pr, b);
                            end
                        end
                        default: ;
                    endcase
            end else if (state == READ) begin
                read_cnt <= read_cnt - 2'd1;
                if (read_cnt == 2'd1) begin
                    tx_byte  <= mem_q[{read_lane, 3'b000} +: 8];
                    tx_start <= 1'b1;
                    tx_mem   <= 1'b1;
                    state    <= IDLE;
                end
            end
        end
    end

    // A byte written to the data space. The code section takes a word write or
    // an erase, and the configuration and calibration words a word write or a
    // section erase. The lock bits and the signature take nothing.
    task write_data;
        input [15:0] a;
        input [7:0]  d;
        begin
            if (nvmen && !busy) begin
                if (a[15:10] == CODE) begin
                    if (nvmcmd == WORD_WRITE) begin
                        if (!a[0]) begin
                            low_byte <= d;                       // the low byte waits
                            have_low <= 1'b1;
                        end else if (have_low) begin
                            have_low <= 1'b0;
                            mem_wr    <= 1'b1;                   // the high byte starts it
                            mem_a     <= a[9:2];
                            mem_d     <= a[1] ? {d, low_byte, 16'd0} : {16'd0, d, low_byte};
                            mem_wmask <= a[1] ? 32'h0000_FFFF : 32'hFFFF_0000;  // the other half is kept
                            touched   <= 1'b1;
                        end
                    end else if (nvmcmd == CHIP_ERASE || nvmcmd == SECTION_ERASE) begin
                        erase_cnt <= 8'hFF;
                        touched   <= 1'b1;
                    end
                end else if (a == 16'h3F40 || a == 16'h3F41) begin
                    if (nvmcmd == WORD_WRITE) begin
                        if (!a[0]) begin
                            low_byte <= d;
                            have_low <= 1'b1;
                        end else if (have_low) begin
                            cfg_write <= 1'b1;
                            have_low  <= 1'b0;
                        end
                    end else if (nvmcmd == SECTION_ERASE)
                        cfg_erase <= 1'b1;
                end else if (a == 16'h3F80 || a == 16'h3F81) begin
                    if (nvmcmd == WORD_WRITE) begin
                        if (!a[0]) begin
                            low_byte <= d;
                            have_low <= 1'b1;
                        end else if (have_low) begin
                            cal_write <= 1'b1;
                            have_low  <= 1'b0;
                        end
                    end else if (nvmcmd == SECTION_ERASE)
                        cal_erase <= 1'b1;
                end
            end
        end
    endtask
endmodule

`default_nettype wire
