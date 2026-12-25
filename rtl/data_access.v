// Loads, stores, stack transfers and I/O: decode, clocks, and the data space.
//
// An instruction reads or writes the data space in one clock, its access clock.
// It may wait before that, and a program byte arrives in the clock after it.
// README.md has the timing. "DS" is data sheet DS40002060A and "ISM" is the
// instruction set manual DS40002198B; verification/tests/core/isa.py has the
// page for each encoding.
`default_nettype none

module data_access (
    input  wire        clk,
    input  wire        rst_n,        // active low, changes only after a clk edge

    input  wire        instr_valid,
    input  wire [15:0] instr,
    input  wire [2:0]  waited,       // clocks it has been held
    output wire        hold,         // instr is one of these and has to wait
    output wire        done,         // one of these completes in this clock

    // Registers
    input  wire [7:0]  rr,           // the register to store
    input  wire [15:0] pointer,      // X, Y or Z, whichever instr names
    output wire        pointer_write,
    output wire [15:0] pointer_next,
    output wire        load,         // load_data goes to register load_num
    output wire [3:0]  load_num,
    output wire [7:0]  load_data,

    // For control.v: the stack, and the I/O byte that SBIC and SBIS test
    input  wire        push,         // store push_data at SP, then SP moves down
    input  wire [7:0]  push_data,
    input  wire        sp_up,        // SP moves up at the end of this clock
    input  wire        pull,         // read the byte at SP
    output wire [7:0]  rdata,        // the byte read in this clock

    // The status register is in core.v
    input  wire [7:0]  sreg,
    output wire        sreg_write,
    output reg  [7:0]  wdata,

    // Program byte read: request in one clock, data in the next. byte_nvm says
    // the byte is one of the lock, configuration, calibration and signature
    // bytes, which are registers: the memory is left alone and the byte comes
    // back on nvm_rdata.
    output wire        byte_req,
    output wire        byte_nvm,
    output wire [9:0]  byte_addr,
    input  wire        byte_valid,
    input  wire [7:0]  byte_data,

    // Peripheral bus, described in README.md. Its write data is wdata.
    output wire [5:0]  io_addr,
    output wire        io_read,
    input  wire [7:0]  io_rdata,
    output wire [7:0]  io_wmask
);
    // The clock counts on which DS and ISM disagree. Each is set here and
    // nowhere else. README.md gives both values and says why we build these.
    localparam [2:0] LDS_CLOCKS          = 3'd1,
                     PUSH_CLOCKS         = 3'd2,
                     POP_CLOCKS          = 3'd2,  // 2 or more: SP moves first
                     LD_POST_PROG_CLOCKS = 3'd3;  // 2 or more: the byte is a clock late

    localparam [5:0] SPL = 6'h3D, SPH = 6'h3E, SREG = 6'h3F;  // DS p. 157

    // Where the address of an access comes from. One bit of source is set.
    localparam [3:0] FROM_POINTER = 4'b0001,  // X, Y or Z
                     FROM_SP      = 4'b0010,  // the stack
                     FROM_LDS     = 4'b0100,  // the address in LDS and STS, 0x40 to 0xBF
                     FROM_IO      = 4'b1000;  // an I/O address in the instruction: IN, OUT,
                                            // CBI, SBI, SBIC and SBIS, 0x00 to 0x3F

    reg [15:0] sp;                   // all 16 bits exist: see README.md
    reg [3:0]  byte_num;             // the register that a program byte goes to

    // Set by the decoder below
    reg        known;                // instr is one of the instructions here
    reg        store;                // else it is a load
    reg        test;                 // a load for control.v, which also completes it
    reg        pre, post;            // the address register moves before or after the access
    reg [2:0]  waits;                // clocks to wait before the access
    reg [15:0] addr;
    reg [7:0]  wmask;                // bits to store; only I/O uses less than all
    reg [3:0]  source;

    wire from_sp = source[1], from_lds = source[2], from_io = source[3];

    // ---- the data space (DS pp. 25, 115-118) ----
    // Which space an address is in is found for each source on its own: X, Y, Z
    // and SP are registers, and an address written in an instruction is in one
    // known space. The decoder then only selects, so that a read from the
    // peripheral bus does not wait for the address to be decoded.
    wire ptr_io   = pointer[15:6]  == 10'h000;  // 0x0000 to 0x003F
    wire ptr_ram  = pointer[15:5]  == 11'h002;  // 0x0040 to 0x005F
    wire ptr_prog = pointer[15:10] == 6'h10;    // 0x4000 to 0x43FF
    wire ptr_nvm  = pointer[15:8]  == 8'h3F;    // 0x3F00 to 0x3FFF
    wire sp_io    = sp[15:6]  == 10'h000;
    wire sp_ram   = sp[15:5]  == 11'h002;
    wire sp_prog  = sp[15:10] == 6'h10;

    wire sp_nvm  = sp[15:8]  == 8'h3F;

    // The address of LDS and STS is 0x40 to 0xBF (DS p. 24), with instr[8] as
    // its bit 6 and instr[10] as its bit 5: RAM is 0x40 to 0x5F, and the rest is
    // reserved.
    wire in_io   = from_io || (from_lds ? 1'b0            : from_sp ? sp_io   : ptr_io);
    wire in_ram  = from_lds ? instr[8] & ~instr[10]      : from_io ? 1'b0    : from_sp ? sp_ram  : ptr_ram;
    wire in_prog = from_lds || from_io  ? 1'b0   : from_sp ? sp_prog : ptr_prog;
    // Lock bits, configuration, calibration and signature bytes. LDS, STS and
    // the I/O instructions cannot reach them.
    wire in_nvm   = from_lds || from_io  ? 1'b0   : from_sp ? sp_nvm  : ptr_nvm;
    wire in_flash = in_prog || in_nvm;  // read first, like any non-volatile byte: one
                                        // clock more, whichever of the two it is

    // These three registers belong to the CPU and stay off the peripheral bus.
    // Only IN and OUT can name them: their address is bits 10:9 and 3:0 of the
    // instruction, and CBI, SBI, SBIC and SBIS have a 0 at bit 10.
    wire [5:0] low = from_io ? {instr[10:9], instr[3:0]} : from_sp ? sp[5:0] : pointer[5:0];
    wire at_spl  = in_io && low == SPL;
    wire at_sph  = in_io && low == SPH;
    wire at_sreg = in_io && low == SREG;
    wire on_bus  = in_io && !(at_spl || at_sph || at_sreg);

    // ---- clocks ----
    wire active = instr_valid && known;
    wire access = active && waited == waits;
    wire to_reg = access && !store && !test;  // a load to a register
    wire read   = (access && !store) || pull;
    wire write  = (access && store) || push;

    assign hold     = active && waited != waits;
    assign byte_req = to_reg && in_flash;
    assign byte_nvm = byte_req && in_nvm;
    assign done     = (access && !byte_req && !test) || byte_valid;

    // ---- loads ----
    wire [7:0] ram_rdata;
    assign rdata = in_ram  ? ram_rdata :
                   on_bus  ? io_rdata  :
                   at_spl  ? sp[7:0]   :
                   at_sph  ? sp[15:8]  :
                   at_sreg ? sreg      : 8'h00;  // reserved addresses read as 0

    assign byte_addr = addr[9:0];
    assign load      = (to_reg && !in_flash) || byte_valid;
    assign load_num  = byte_valid ? byte_num  : instr[7:4];
    assign load_data = byte_valid ? byte_data : rdata;

    // ---- stores ----
    // Nothing is selected for program memory or a reserved address, so a store
    // there has no effect (DS p. 24).
    data_ram u_ram (
        .clk(clk), .addr(addr[4:0]), .rdata(ram_rdata),
        .write(write && in_ram), .wdata(wdata)
    );
    assign sreg_write = write && at_sreg;

    assign io_addr  = addr[5:0];
    assign io_read  = read && on_bus;
    assign io_wmask = write && on_bus ? wmask : 8'h00;

    // ---- the address registers ----
    // X, Y and Z move down before an access and up after it. SP moves up before
    // a POP or a return, and down after a PUSH or a call (ISM pp. 108-111).
    wire        move = active && (pre ? waited == 3'd0 : post && access);
    wire        up   = ~(pre ^ from_sp);
    wire [15:0] next;
    // The pointer or SP is a register that was read through a multiplexer chosen
    // by the instruction, so the one is added with parallel carries.
    carry_add #(.WIDTH(16)) u_next (
        .a(from_sp ? sp : pointer), .b(up ? 16'd0 : 16'hFFFF), .cin(up), .sum(next)
    );

    assign pointer_write = move && !from_sp;
    assign pointer_next  = next;

    always @(posedge clk)
        if (!rst_n) begin
            sp       <= 16'h005F;    // the last byte of RAM (DS pp. 22, 25)
        end else begin
            byte_num <= instr[7:4];
            if (write && at_spl) sp[7:0]  <= wdata;
            if (write && at_sph) sp[15:8] <= wdata;
            if ((move && from_sp) || push || sp_up) sp <= next;
        end

    always @* begin
        known  = 1'b1;
        store  = instr[9];           // for LD, ST, POP and PUSH
        test   = 1'b0;
        pre    = 1'b0;
        post   = 1'b0;
        waits  = 3'd0;
        source = FROM_POINTER;
        addr   = pointer;
        wdata  = rr;
        wmask  = 8'hFF;

        casez (instr)
            // LD, ST: X, Y, Z
            16'b1001_00??_????_1100,
            16'b1000_00??_????_?000: ;
            // LD, ST: X+, Y+, Z+
            16'b1001_00??_????_1101,
            16'b1001_00??_????_?001: begin
                post = 1;
                if (!store) waits = in_flash ? LD_POST_PROG_CLOCKS - 3'd2 : 3'd1;
            end
            // LD, ST: -X, -Y, -Z
            16'b1001_00??_????_1110,
            16'b1001_00??_????_?010: begin pre = 1; waits = 3'd1; end
            // POP, PUSH
            16'b1001_000?_????_1111: begin
                source = FROM_SP; addr = sp; pre = 1; waits = POP_CLOCKS - 3'd1;
            end
            16'b1001_001?_????_1111: begin
                source = FROM_SP; addr = sp; post = 1; waits = PUSH_CLOCKS - 3'd1;
            end
            // LDS, STS: bit 7 of the address is the inverse of bit 6 (ISM pp. 94, 142)
            16'b1010_????_????_????: begin
                store = instr[11];
                source = FROM_LDS;
                addr  = {8'h00, ~instr[8], instr[8], instr[10:9], instr[3:0]};
                if (!store) waits = LDS_CLOCKS - 3'd1;
            end
            // IN, OUT
            16'b1011_????_????_????: begin
                store = instr[11];
                source = FROM_IO;
                addr  = {10'd0, instr[10:9], instr[3:0]};
            end
            // CBI, SBI: only the named bit (DS p. 26)
            16'b1001_10?0_????_????: begin
                store = 1;
                source = FROM_IO;
                addr  = {11'd0, instr[7:3]};
                wdata = {8{instr[9]}};
                wmask = 8'd1 << instr[2:0];
            end
            // SBIC, SBIS: read the port, and control.v tests the bit
            16'b1001_10?1_????_????: begin
                store = 0;
                test  = 1;
                source = FROM_IO;
                addr  = {11'd0, instr[7:3]};
            end
            default: known = 0;
        endcase

        // A return address moves. In an interrupt entry, instr does not execute.
        if (push || pull || sp_up) begin
            source = FROM_SP;
            pre   = sp_up;
            addr  = sp;
            wdata = push_data;
            wmask = 8'hFF;
        end
    end
endmodule

`default_nettype wire
