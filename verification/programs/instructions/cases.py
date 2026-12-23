"""The instruction program: the case table.

One case per row of the data sheet's instruction set summary (DS40002060A,
"Instruction Set Summary", p.159-160), and more than one wherever a row's
outcome depends on the operands. SUMMARY lists those 112 rows; gen.py refuses
a table that leaves one without a case.

Each case runs one instruction from a known register and flag state and
states what the data sheet says comes out:

    mnemonic  the summary row the case exercises, spelled as the table spells it
    page      where that row is printed
    cycles    the row's "#Clocks" for this case's situation
    regs      register contents after the instruction, by register number
    sreg      the SREG byte after the instruction (bits I T H S V N Z C, p.157)
    mem       data bytes the instruction writes, by data address; for SBIC and
              SBIS, which write nothing, the byte the setup wrote
    note      which value of a ranged "#Clocks" the case uses, and why

The expected bytes are literals worked out from the row's operation and
flags columns; none of them is derived from the reference simulator.

Ranged cycle counts, and the reading taken here:

    BRBS, BRBC and the BRxx aliases, "1/2"   1 not taken, 2 taken.
    CPSE, SBRC, SBRS, SBIC, SBIS, "1/2/3"    1 no skip, 2 skipping a one-word
                                              instruction. 3 (skipping a two-word
                                              instruction) cannot arise: every
                                              instruction of this core is one
                                              word, which run_compat.py checks
                                              on the built program.
    RCALL, ICALL "3/4"; RET, RETI "4/5"      the lower number: this core pushes
                                              its program counter as two bytes
                                              (p.21 pops two on a return).
    LD Rd, X, Y, Z "1/2"; LD Rd, -X, -Y,     1 for the data space (I/O and
    -Z "2/3"                                  SRAM); 2 and 3 for the mapped
                                              program memory at 0x4000 and up
                                              (p.24). LDS reaches only
                                              0x0040-0x00BF and is a flat 1,
                                              and the stores, which cannot
                                              reach the read-only mapping,
                                              show no range.
    LD Rd, X+, Y+, Z+ "2"                    flat 2.

Two more readings are recorded in the notes of the cases they concern:
BRGE and BRLT are encoded as tests of the S bit, so their cases load an SREG
in which S agrees with N xor V, as every flag-updating instruction leaves it;
and the data sheet does not say whether PUSH stores at the old or the new
stack pointer, so that case checks the stack pointer and the round trip only.

KNOWN_DIFFERENCES lists, per case, where the reference at its pinned commit
measures something other than the data sheet says. run_compat.py accepts
exactly those values, and fails on any other difference and on a listed
difference that no longer reproduces.

OPEN_DIFFERENCES does the same for the core in rtl/, where the clock count is
still to be settled. run_compat.py --core reports these apart from the passes.
"""

from dataclasses import dataclass, field


@dataclass(frozen=True)
class Case:
    name: str
    mnemonic: str
    page: int
    insn: str
    cycles: int
    setup: tuple = ()
    sreg0: int = 0
    regs: dict = field(default_factory=dict)
    sreg: int = 0
    mem: dict = field(default_factory=dict)
    after: tuple = ()
    flow: str = ""
    taken: bool = False
    stack: bool = False
    note: str = ""


SUMMARY = (
    (159, "ADD"),
    (159, "ADC"),
    (159, "SUB"),
    (159, "SUBI"),
    (159, "SBC"),
    (159, "SBCI"),
    (159, "AND"),
    (159, "ANDI"),
    (159, "OR"),
    (159, "ORI"),
    (159, "EOR"),
    (159, "COM"),
    (159, "NEG"),
    (159, "SBR"),
    (159, "CBR"),
    (159, "INC"),
    (159, "DEC"),
    (159, "TST"),
    (159, "CLR"),
    (159, "SER"),
    (159, "RJMP"),
    (159, "IJMP"),
    (159, "RCALL"),
    (159, "ICALL"),
    (159, "RET"),
    (159, "RETI"),
    (159, "CPSE"),
    (159, "CP"),
    (159, "CPC"),
    (159, "CPI"),
    (159, "SBRC"),
    (159, "SBRS"),
    (159, "SBIC"),
    (159, "SBIS"),
    (159, "BRBS"),
    (159, "BRBC"),
    (159, "BREQ"),
    (159, "BRNE"),
    (159, "BRCS"),
    (159, "BRCC"),
    (159, "BRSH"),
    (159, "BRLO"),
    (159, "BRMI"),
    (159, "BRPL"),
    (159, "BRGE"),
    (159, "BRLT"),
    (159, "BRHS"),
    (159, "BRHC"),
    (159, "BRTS"),
    (159, "BRTC"),
    (159, "BRVS"),
    (159, "BRVC"),
    (159, "BRIE"),
    (159, "BRID"),
    (159, "LSL"),
    (159, "LSR"),
    (159, "ROL"),
    (159, "ROR"),
    (159, "ASR"),
    (159, "SWAP"),
    (159, "BSET"),
    (159, "BCLR"),
    (160, "SBI"),
    (160, "CBI"),
    (160, "BST"),
    (160, "BLD"),
    (160, "SEC"),
    (160, "CLC"),
    (160, "SEN"),
    (160, "CLN"),
    (160, "SEZ"),
    (160, "CLZ"),
    (160, "SEI"),
    (160, "CLI"),
    (160, "SES"),
    (160, "CLS"),
    (160, "SEV"),
    (160, "CLV"),
    (160, "SET"),
    (160, "CLT"),
    (160, "SEH"),
    (160, "CLH"),
    (160, "MOV"),
    (160, "LDI"),
    (160, "LD Rd, X"),
    (160, "LD Rd, X+"),
    (160, "LD Rd, -X"),
    (160, "LD Rd, Y"),
    (160, "LD Rd, Y+"),
    (160, "LD Rd, -Y"),
    (160, "LD Rd, Z"),
    (160, "LD Rd, Z+"),
    (160, "LD Rd, -Z"),
    (160, "LDS"),
    (160, "ST X, Rr"),
    (160, "ST X+, Rr"),
    (160, "ST -X, Rr"),
    (160, "ST Y, Rr"),
    (160, "ST Y+, Rr"),
    (160, "ST -Y, Rr"),
    (160, "ST Z, Rr"),
    (160, "ST Z+, Rr"),
    (160, "ST -Z, Rr"),
    (160, "STS"),
    (160, "IN"),
    (160, "OUT"),
    (160, "PUSH"),
    (160, "POP"),
    (160, "BREAK"),
    (160, "NOP"),
    (160, "SLEEP"),
    (160, "WDR"),
)

_SBI_CBI = {
    "cycles": {
        "reference": 2,
        "why": "the reference charges two cycles for SBI and CBI; the summary gives 1",
    }
}
_RET = {
    "cycles": {
        "reference": 6,
        "why": "the reference charges six cycles for a return; the summary gives 4/5, read as 4 here",
    }
}
_POST = {
    "cycles": {
        "reference": 1,
        "why": "the reference charges one cycle for a post-increment load from the data space; the summary gives 2 without a range",
    }
}

KNOWN_DIFFERENCES = {
    "sbi_low": _SBI_CBI,
    "sbi_high": _SBI_CBI,
    "cbi_low": _SBI_CBI,
    "cbi_high": _SBI_CBI,
    "ret_stack": _RET,
    "reti_sets_i": _RET,
    "ld_x_post_sram": _POST,
    "ld_x_post_io": _POST,
    "ld_y_post_sram": _POST,
    "ld_y_post_io": _POST,
    "ld_z_post_sram": _POST,
    "ld_z_post_io": _POST,
}

_POST_FLASH = {
    "cycles": {
        "core": 3,
        "why": "the summary gives 2 without a range, and p.115 adds a clock to every read of the program memory; rtl/README.md has the core's reading, and issue #1 settles it",
    }
}

OPEN_DIFFERENCES = {
    "ld_x_post_flash": _POST_FLASH,
    "ld_y_post_flash": _POST_FLASH,
    "ld_z_post_flash": _POST_FLASH,
}

# fmt: off
CASES = (
    Case("add_carry", "ADD", 159, "add r16, r17", 1, setup=("ldi r16, 0xF0", "ldi r17, 0x10"), sreg0=0xC1, regs={16: 0x00}, sreg=0xC3),
    Case("add_half", "ADD", 159, "add r16, r17", 1, setup=("ldi r16, 0x0E", "ldi r17, 0x03"), regs={16: 0x11}, sreg=0x20),
    Case("add_overflow", "ADD", 159, "add r16, r17", 1, setup=("ldi r16, 0x7F", "ldi r17, 0x01"), sreg0=0x20, regs={16: 0x80}, sreg=0x2C),
    Case("adc_carry", "ADC", 159, "adc r16, r17", 1, setup=("ldi r16, 0xF0", "ldi r17, 0x0F"), sreg0=0x01, regs={16: 0x00}, sreg=0x23),
    Case("adc_plain", "ADC", 159, "adc r16, r17", 1, setup=("ldi r16, 0x01", "ldi r17, 0x02"), sreg0=0xC3, regs={16: 0x04}, sreg=0xC0),
    Case("sub_half", "SUB", 159, "sub r16, r17", 1, setup=("ldi r16, 0x10", "ldi r17, 0x01"), sreg0=0xC0, regs={16: 0x0F}, sreg=0xE0),
    Case("sub_borrow", "SUB", 159, "sub r16, r17", 1, setup=("ldi r16, 0x00", "ldi r17, 0x01"), regs={16: 0xFF}, sreg=0x35),
    Case("sub_overflow", "SUB", 159, "sub r16, r17", 1, setup=("ldi r16, 0x80", "ldi r17, 0x01"), regs={16: 0x7F}, sreg=0x38),
    Case("subi_plain", "SUBI", 159, "subi r16, 0x0A", 1, setup=("ldi r16, 0x0F",), sreg0=0xC1, regs={16: 0x05}, sreg=0xC0),
    Case("subi_borrow", "SUBI", 159, "subi r16, 0x01", 1, setup=("ldi r16, 0x00",), regs={16: 0xFF}, sreg=0x35),
    Case("sbc_borrow", "SBC", 159, "sbc r16, r17", 1, setup=("ldi r16, 0x10", "ldi r17, 0x00"), sreg0=0x01, regs={16: 0x0F}, sreg=0x20),
    Case("sbc_zero_keeps_z", "SBC", 159, "sbc r16, r17", 1, setup=("ldi r16, 0x01", "ldi r17, 0x00"), sreg0=0x03, regs={16: 0x00}, sreg=0x02),
    Case("sbci_borrow", "SBCI", 159, "sbci r16, 0x00", 1, setup=("ldi r16, 0x00",), sreg0=0x01, regs={16: 0xFF}, sreg=0x35),
    Case("and_plain", "AND", 159, "and r16, r17", 1, setup=("ldi r16, 0x0F", "ldi r17, 0x03"), sreg0=0xC1, regs={16: 0x03}, sreg=0xC1),
    Case("and_zero", "AND", 159, "and r16, r17", 1, setup=("ldi r16, 0x0F", "ldi r17, 0x30"), regs={16: 0x00}, sreg=0x02),
    Case("and_negative", "AND", 159, "and r16, r17", 1, setup=("ldi r16, 0xFF", "ldi r17, 0x80"), regs={16: 0x80}, sreg=0x14),
    Case("andi_plain", "ANDI", 159, "andi r16, 0x0F", 1, setup=("ldi r16, 0xFF",), sreg0=0x21, regs={16: 0x0F}, sreg=0x21),
    Case("or_plain", "OR", 159, "or r16, r17", 1, setup=("ldi r16, 0x0F", "ldi r17, 0x30"), sreg0=0x21, regs={16: 0x3F}, sreg=0x21),
    Case("ori_plain", "ORI", 159, "ori r16, 0x30", 1, setup=("ldi r16, 0x0F",), sreg0=0x21, regs={16: 0x3F}, sreg=0x21),
    Case("eor_plain", "EOR", 159, "eor r16, r17", 1, setup=("ldi r16, 0xFF", "ldi r17, 0x0F"), sreg0=0x21, regs={16: 0xF0}, sreg=0x35),
    Case("eor_zero", "EOR", 159, "eor r16, r17", 1, setup=("ldi r16, 0x5A", "ldi r17, 0x5A"), regs={16: 0x00}, sreg=0x02),
    Case("com_plain", "COM", 159, "com r16", 1, setup=("ldi r16, 0x0F",), sreg0=0x02, regs={16: 0xF0}, sreg=0x15),
    Case("com_zero", "COM", 159, "com r16", 1, setup=("ldi r16, 0xFF",), sreg0=0x04, regs={16: 0x00}, sreg=0x03),
    Case("neg_plain", "NEG", 159, "neg r16", 1, setup=("ldi r16, 0x01",), sreg0=0xC1, regs={16: 0xFF}, sreg=0xF5),
    Case("neg_min", "NEG", 159, "neg r16", 1, setup=("ldi r16, 0x80",), regs={16: 0x80}, sreg=0x0D),
    Case("neg_zero", "NEG", 159, "neg r16", 1, setup=("ldi r16, 0x00",), sreg0=0x35, regs={16: 0x00}, sreg=0x02),
    Case("sbr_plain", "SBR", 159, "sbr r16, 0x06", 1, setup=("ldi r16, 0x11",), sreg0=0x21, regs={16: 0x17}, sreg=0x21),
    Case("cbr_plain", "CBR", 159, "cbr r16, 0x0F", 1, setup=("ldi r16, 0xFF",), sreg0=0x21, regs={16: 0xF0}, sreg=0x35),
    Case("inc_overflow", "INC", 159, "inc r16", 1, setup=("ldi r16, 0x7F",), sreg0=0x21, regs={16: 0x80}, sreg=0x2D),
    Case("inc_zero", "INC", 159, "inc r16", 1, setup=("ldi r16, 0xFF",), sreg0=0x21, regs={16: 0x00}, sreg=0x23),
    Case("dec_overflow", "DEC", 159, "dec r16", 1, setup=("ldi r16, 0x80",), sreg0=0x21, regs={16: 0x7F}, sreg=0x39),
    Case("dec_zero", "DEC", 159, "dec r16", 1, setup=("ldi r16, 0x01",), sreg0=0x21, regs={16: 0x00}, sreg=0x23),
    Case("tst_negative", "TST", 159, "tst r16", 1, setup=("ldi r16, 0x80",), sreg0=0x21, regs={16: 0x80}, sreg=0x35),
    Case("tst_zero", "TST", 159, "tst r16", 1, setup=("ldi r16, 0x00",), sreg0=0x21, regs={16: 0x00}, sreg=0x23),
    Case("clr_plain", "CLR", 159, "clr r16", 1, setup=("ldi r16, 0x5A",), sreg0=0x2D, regs={16: 0x00}, sreg=0x23),
    Case("ser_plain", "SER", 159, "ser r16", 1, setup=("ldi r16, 0x00",), sreg0=0x5A, regs={16: 0xFF}, sreg=0x5A),
    Case("cp_borrow", "CP", 159, "cp r16, r17", 1, setup=("ldi r16, 0x10", "ldi r17, 0x20"), regs={16: 0x10, 17: 0x20}, sreg=0x15),
    Case("cp_equal", "CP", 159, "cp r16, r17", 1, setup=("ldi r16, 0x10", "ldi r17, 0x10"), sreg0=0x01, regs={16: 0x10, 17: 0x10}, sreg=0x02),
    Case("cpc_zero", "CPC", 159, "cpc r16, r17", 1, setup=("ldi r16, 0x10", "ldi r17, 0x0F"), sreg0=0x03, regs={16: 0x10, 17: 0x0F}, sreg=0x22),
    Case("cpi_plain", "CPI", 159, "cpi r16, 0x01", 1, setup=("ldi r16, 0xFF",), sreg0=0x01, regs={16: 0xFF}, sreg=0x14),
    Case("lsl_carry", "LSL", 159, "lsl r16", 1, setup=("ldi r16, 0x81",), sreg0=0x01, regs={16: 0x02}, sreg=0x19),
    Case("lsl_zero", "LSL", 159, "lsl r16", 1, setup=("ldi r16, 0x00",), sreg0=0x3D, regs={16: 0x00}, sreg=0x02),
    Case("lsr_carry", "LSR", 159, "lsr r16", 1, setup=("ldi r16, 0x01",), sreg0=0x20, regs={16: 0x00}, sreg=0x3B),
    Case("lsr_plain", "LSR", 159, "lsr r16", 1, setup=("ldi r16, 0x80",), sreg0=0x20, regs={16: 0x40}, sreg=0x20),
    Case("rol_carry", "ROL", 159, "rol r16", 1, setup=("ldi r16, 0x80",), sreg0=0x01, regs={16: 0x01}, sreg=0x19),
    Case("rol_zero", "ROL", 159, "rol r16", 1, setup=("ldi r16, 0x00",), sreg0=0x3D, regs={16: 0x01}, sreg=0x00),
    Case("ror_carry_in", "ROR", 159, "ror r16", 1, setup=("ldi r16, 0x02",), sreg0=0x01, regs={16: 0x81}, sreg=0x0C),
    Case("ror_carry_out", "ROR", 159, "ror r16", 1, setup=("ldi r16, 0x01",), sreg0=0x20, regs={16: 0x00}, sreg=0x3B),
    Case("asr_negative", "ASR", 159, "asr r16", 1, setup=("ldi r16, 0x81",), sreg0=0x02, regs={16: 0xC0}, sreg=0x15),
    Case("asr_positive", "ASR", 159, "asr r16", 1, setup=("ldi r16, 0x02",), sreg0=0x02, regs={16: 0x01}, sreg=0x00),
    Case("swap_plain", "SWAP", 159, "swap r16", 1, setup=("ldi r16, 0x12",), sreg0=0xAA, regs={16: 0x21}, sreg=0xAA),
    Case("bset_6", "BSET", 159, "bset 6", 1, sreg=0x40),
    Case("bset_0", "BSET", 159, "bset 0", 1, sreg0=0xAA, sreg=0xAB),
    Case("bclr_6", "BCLR", 159, "bclr 6", 1, sreg0=0xFF, sreg=0xBF),
    Case("bclr_0", "BCLR", 159, "bclr 0", 1, sreg0=0xFF, sreg=0xFE),
    Case("sbi_low", "SBI", 160, "sbi 0x10, 3", 1, setup=("ldi r16, 0x05", "out 0x10, r16"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x0D}),
    Case("sbi_high", "SBI", 160, "sbi 0x10, 7", 1, setup=("ldi r16, 0x05", "out 0x10, r16"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x85}),
    Case("cbi_low", "CBI", 160, "cbi 0x10, 0", 1, setup=("ldi r16, 0x05", "out 0x10, r16"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x04}),
    Case("cbi_high", "CBI", 160, "cbi 0x10, 7", 1, setup=("ldi r16, 0x85", "out 0x10, r16"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x05}),
    Case("bst_set", "BST", 160, "bst r16, 3", 1, setup=("ldi r16, 0x08",), regs={16: 0x08}, sreg=0x40),
    Case("bst_clear", "BST", 160, "bst r16, 3", 1, setup=("ldi r16, 0xF7",), sreg0=0x40, regs={16: 0xF7}, sreg=0x00),
    Case("bld_set", "BLD", 160, "bld r17, 5", 1, setup=("ldi r17, 0x00",), sreg0=0x40, regs={17: 0x20}, sreg=0x40),
    Case("bld_clear", "BLD", 160, "bld r17, 5", 1, setup=("ldi r17, 0xFF",), regs={17: 0xDF}, sreg=0x00),
    Case("sec", "SEC", 160, "sec", 1, sreg0=0xFE, sreg=0xFF),
    Case("clc", "CLC", 160, "clc", 1, sreg0=0xFF, sreg=0xFE),
    Case("sen", "SEN", 160, "sen", 1, sreg0=0xFB, sreg=0xFF),
    Case("cln", "CLN", 160, "cln", 1, sreg0=0xFF, sreg=0xFB),
    Case("sez", "SEZ", 160, "sez", 1, sreg0=0xFD, sreg=0xFF),
    Case("clz", "CLZ", 160, "clz", 1, sreg0=0xFF, sreg=0xFD),
    Case("sei", "SEI", 160, "sei", 1, sreg0=0x7F, sreg=0xFF),
    Case("cli", "CLI", 160, "cli", 1, sreg0=0xFF, sreg=0x7F),
    Case("ses", "SES", 160, "ses", 1, sreg0=0xEF, sreg=0xFF),
    Case("cls", "CLS", 160, "cls", 1, sreg0=0xFF, sreg=0xEF),
    Case("sev", "SEV", 160, "sev", 1, sreg0=0xF7, sreg=0xFF),
    Case("clv", "CLV", 160, "clv", 1, sreg0=0xFF, sreg=0xF7),
    Case("set", "SET", 160, "set", 1, sreg0=0xBF, sreg=0xFF),
    Case("clt", "CLT", 160, "clt", 1, sreg0=0xFF, sreg=0xBF),
    Case("seh", "SEH", 160, "seh", 1, sreg0=0xDF, sreg=0xFF),
    Case("clh", "CLH", 160, "clh", 1, sreg0=0xFF, sreg=0xDF),
    Case("rjmp_forward", "RJMP", 159, "rjmp k", 2, regs={23: 0x00}, sreg=0x00, flow="branch", taken=True),
    Case("ijmp_z", "IJMP", 159, "ijmp", 2, regs={23: 0x00}, sreg=0x00, flow="branch", taken=True),
    Case("rcall_sub", "RCALL", 159, "rcall s", 3, regs={19: 0x5F, 23: 0x5A}, sreg=0x00, after=("in r19, 0x3d",), flow="call", note="3 of '3/4': two-byte program counter"),
    Case("icall_sub", "ICALL", 159, "icall", 3, regs={19: 0x5F, 23: 0x5A}, sreg=0x00, after=("in r19, 0x3d",), flow="call", note="3 of '3/4': two-byte program counter"),
    Case("ret_stack", "RET", 159, "ret", 4, regs={19: 0x5F, 23: 0x00}, sreg=0x00, after=("in r19, 0x3d",), flow="return", note="4 of '4/5': two-byte program counter"),
    Case("reti_sets_i", "RETI", 159, "reti", 4, sreg0=0x5A, regs={19: 0x5F, 23: 0x00}, sreg=0xDA, after=("in r19, 0x3d",), flow="return", note="4 of '4/5': two-byte program counter; the I bit is set on the return (p.21)"),
    Case("cpse_skip", "CPSE", 159, "cpse r16, r17", 2, setup=("ldi r16, 0x05", "ldi r17, 0x05"), regs={16: 0x05, 17: 0x05, 23: 0x00}, sreg=0x00, flow="branch", taken=True, note="2 of '1/2/3': skips a one-word instruction; 3 cannot arise because every instruction of this core is one word"),
    Case("cpse_no_skip", "CPSE", 159, "cpse r16, r17", 1, setup=("ldi r16, 0x05", "ldi r17, 0x06"), regs={16: 0x05, 17: 0x06, 23: 0x5A}, sreg=0x00, flow="branch", note="1 of '1/2/3': no skip"),
    Case("sbrc_set", "SBRC", 159, "sbrc r16, 3", 1, setup=("ldi r16, 0x08",), regs={16: 0x08, 23: 0x5A}, sreg=0x00, flow="branch", note="1 of '1/2/3': no skip"),
    Case("sbrc_clear", "SBRC", 159, "sbrc r16, 3", 2, setup=("ldi r16, 0xF7",), regs={16: 0xF7, 23: 0x00}, sreg=0x00, flow="branch", taken=True, note="2 of '1/2/3': skips a one-word instruction; 3 cannot arise because every instruction of this core is one word"),
    Case("sbrs_set", "SBRS", 159, "sbrs r16, 3", 2, setup=("ldi r16, 0x08",), regs={16: 0x08, 23: 0x00}, sreg=0x00, flow="branch", taken=True, note="2 of '1/2/3': skips a one-word instruction; 3 cannot arise because every instruction of this core is one word"),
    Case("sbrs_clear", "SBRS", 159, "sbrs r16, 3", 1, setup=("ldi r16, 0xF7",), regs={16: 0xF7, 23: 0x5A}, sreg=0x00, flow="branch", note="1 of '1/2/3': no skip"),
    Case("sbic_set", "SBIC", 159, "sbic 0x10, 3", 1, setup=("ldi r16, 0x08", "out 0x10, r16"), regs={23: 0x5A}, sreg=0x00, mem={0x10: 0x08}, flow="branch", note="1 of '1/2/3': no skip"),
    Case("sbic_clear", "SBIC", 159, "sbic 0x10, 3", 2, setup=("ldi r16, 0xF7", "out 0x10, r16"), regs={23: 0x00}, sreg=0x00, mem={0x10: 0xF7}, flow="branch", taken=True, note="2 of '1/2/3': skips a one-word instruction; 3 cannot arise because every instruction of this core is one word"),
    Case("sbis_set", "SBIS", 159, "sbis 0x10, 3", 2, setup=("ldi r16, 0x08", "out 0x10, r16"), regs={23: 0x00}, sreg=0x00, mem={0x10: 0x08}, flow="branch", taken=True, note="2 of '1/2/3': skips a one-word instruction; 3 cannot arise because every instruction of this core is one word"),
    Case("sbis_clear", "SBIS", 159, "sbis 0x10, 3", 1, setup=("ldi r16, 0xF7", "out 0x10, r16"), regs={23: 0x5A}, sreg=0x00, mem={0x10: 0xF7}, flow="branch", note="1 of '1/2/3': no skip"),
    Case("brbs_t_taken", "BRBS", 159, "brbs 6, k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brbs_t_not_taken", "BRBS", 159, "brbs 6, k", 1, sreg0=0x15, regs={23: 0x5A}, sreg=0x15, flow="branch", note="1 of '1/2': not taken"),
    Case("brbc_t_taken", "BRBC", 159, "brbc 6, k", 2, sreg0=0x15, regs={23: 0x00}, sreg=0x15, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brbc_t_not_taken", "BRBC", 159, "brbc 6, k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("breq_taken", "BREQ", 159, "breq k", 2, sreg0=0x57, regs={23: 0x00}, sreg=0x57, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("breq_not_taken", "BREQ", 159, "breq k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brne_taken", "BRNE", 159, "brne k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brne_not_taken", "BRNE", 159, "brne k", 1, sreg0=0x57, regs={23: 0x5A}, sreg=0x57, flow="branch", note="1 of '1/2': not taken"),
    Case("brcs_taken", "BRCS", 159, "brcs k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brcs_not_taken", "BRCS", 159, "brcs k", 1, sreg0=0x54, regs={23: 0x5A}, sreg=0x54, flow="branch", note="1 of '1/2': not taken"),
    Case("brcc_taken", "BRCC", 159, "brcc k", 2, sreg0=0x54, regs={23: 0x00}, sreg=0x54, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brcc_not_taken", "BRCC", 159, "brcc k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brsh_taken", "BRSH", 159, "brsh k", 2, sreg0=0x54, regs={23: 0x00}, sreg=0x54, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brsh_not_taken", "BRSH", 159, "brsh k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brlo_taken", "BRLO", 159, "brlo k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brlo_not_taken", "BRLO", 159, "brlo k", 1, sreg0=0x54, regs={23: 0x5A}, sreg=0x54, flow="branch", note="1 of '1/2': not taken"),
    Case("brmi_taken", "BRMI", 159, "brmi k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brmi_not_taken", "BRMI", 159, "brmi k", 1, sreg0=0x41, regs={23: 0x5A}, sreg=0x41, flow="branch", note="1 of '1/2': not taken"),
    Case("brpl_taken", "BRPL", 159, "brpl k", 2, sreg0=0x41, regs={23: 0x00}, sreg=0x41, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brpl_not_taken", "BRPL", 159, "brpl k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brge_taken", "BRGE", 159, "brge k", 2, sreg0=0x41, regs={23: 0x00}, sreg=0x41, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brge_not_taken", "BRGE", 159, "brge k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brlt_taken", "BRLT", 159, "brlt k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brlt_not_taken", "BRLT", 159, "brlt k", 1, sreg0=0x41, regs={23: 0x5A}, sreg=0x41, flow="branch", note="1 of '1/2': not taken"),
    Case("brhs_taken", "BRHS", 159, "brhs k", 2, sreg0=0x75, regs={23: 0x00}, sreg=0x75, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brhs_not_taken", "BRHS", 159, "brhs k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brhc_taken", "BRHC", 159, "brhc k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brhc_not_taken", "BRHC", 159, "brhc k", 1, sreg0=0x75, regs={23: 0x5A}, sreg=0x75, flow="branch", note="1 of '1/2': not taken"),
    Case("brts_taken", "BRTS", 159, "brts k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brts_not_taken", "BRTS", 159, "brts k", 1, sreg0=0x15, regs={23: 0x5A}, sreg=0x15, flow="branch", note="1 of '1/2': not taken"),
    Case("brtc_taken", "BRTC", 159, "brtc k", 2, sreg0=0x15, regs={23: 0x00}, sreg=0x15, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brtc_not_taken", "BRTC", 159, "brtc k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brvs_taken", "BRVS", 159, "brvs k", 2, sreg0=0x4D, regs={23: 0x00}, sreg=0x4D, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brvs_not_taken", "BRVS", 159, "brvs k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brvc_taken", "BRVC", 159, "brvc k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brvc_not_taken", "BRVC", 159, "brvc k", 1, sreg0=0x4D, regs={23: 0x5A}, sreg=0x4D, flow="branch", note="1 of '1/2': not taken"),
    Case("brie_taken", "BRIE", 159, "brie k", 2, sreg0=0xD5, regs={23: 0x00}, sreg=0xD5, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brie_not_taken", "BRIE", 159, "brie k", 1, sreg0=0x55, regs={23: 0x5A}, sreg=0x55, flow="branch", note="1 of '1/2': not taken"),
    Case("brid_taken", "BRID", 159, "brid k", 2, sreg0=0x55, regs={23: 0x00}, sreg=0x55, flow="branch", taken=True, note="2 of '1/2': taken"),
    Case("brid_not_taken", "BRID", 159, "brid k", 1, sreg0=0xD5, regs={23: 0x5A}, sreg=0xD5, flow="branch", note="1 of '1/2': not taken"),
    Case("mov_plain", "MOV", 160, "mov r17, r16", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A, 17: 0x5A}, sreg=0x5A),
    Case("ldi_plain", "LDI", 160, "ldi r16, 0xA5", 1, sreg0=0x5A, regs={16: 0xA5}, sreg=0x5A),
    Case("ld_x_sram", "LD Rd, X", 160, "ld r17, x", 1, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r26, 0x48", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x5A}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_x_post_sram", "LD Rd, X+", 160, "ld r17, x+", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r26, 0x48", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x5A, 26: 0x49, 27: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_x_pre_sram", "LD Rd, -X", 160, "ld r17, -x", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r26, 0x49", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x5A, 26: 0x48, 27: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_x_flash", "LD Rd, X", 160, "ld r17, x", 2, setup=("ldi r26, 0xF0", "ldi r27, 0x43"), sreg0=0x5A, regs={17: 0xD5}, sreg=0x5A, note="2 of '1/2': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_x_post_flash", "LD Rd, X+", 160, "ld r17, x+", 2, setup=("ldi r26, 0xF0", "ldi r27, 0x43"), sreg0=0x5A, regs={17: 0xD5, 26: 0xF1, 27: 0x43}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_x_pre_flash", "LD Rd, -X", 160, "ld r17, -x", 3, setup=("ldi r26, 0xF1", "ldi r27, 0x43"), sreg0=0x5A, regs={17: 0xD5, 26: 0xF0, 27: 0x43}, sreg=0x5A, note="3 of '2/3': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_x_io", "LD Rd, X", 160, "ld r17, x", 1, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r26, 0x10", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x3C}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_x_post_io", "LD Rd, X+", 160, "ld r17, x+", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r26, 0x10", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x3C, 26: 0x11, 27: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_x_pre_io", "LD Rd, -X", 160, "ld r17, -x", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r26, 0x11", "ldi r27, 0x00"), sreg0=0x5A, regs={17: 0x3C, 26: 0x10, 27: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("st_x_sram", "ST X, Rr", 160, "st x, r16", 1, setup=("ldi r16, 0x5A", "ldi r26, 0x48", "ldi r27, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_x_post_sram", "ST X+, Rr", 160, "st x+, r16", 1, setup=("ldi r16, 0x5A", "ldi r26, 0x48", "ldi r27, 0x00"), sreg0=0x5A, regs={26: 0x49, 27: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_x_pre_sram", "ST -X, Rr", 160, "st -x, r16", 2, setup=("ldi r16, 0x5A", "ldi r26, 0x49", "ldi r27, 0x00"), sreg0=0x5A, regs={26: 0x48, 27: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_x_io", "ST X, Rr", 160, "st x, r16", 1, setup=("ldi r16, 0x5A", "ldi r26, 0x10", "ldi r27, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_x_post_io", "ST X+, Rr", 160, "st x+, r16", 1, setup=("ldi r16, 0x5A", "ldi r26, 0x10", "ldi r27, 0x00"), sreg0=0x5A, regs={26: 0x11, 27: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_x_pre_io", "ST -X, Rr", 160, "st -x, r16", 2, setup=("ldi r16, 0x5A", "ldi r26, 0x11", "ldi r27, 0x00"), sreg0=0x5A, regs={26: 0x10, 27: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("ld_y_sram", "LD Rd, Y", 160, "ld r17, y", 1, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r28, 0x48", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x5A}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_y_post_sram", "LD Rd, Y+", 160, "ld r17, y+", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r28, 0x48", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x5A, 28: 0x49, 29: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_y_pre_sram", "LD Rd, -Y", 160, "ld r17, -y", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r28, 0x49", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x5A, 28: 0x48, 29: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_y_flash", "LD Rd, Y", 160, "ld r17, y", 2, setup=("ldi r28, 0xF0", "ldi r29, 0x43"), sreg0=0x5A, regs={17: 0xD5}, sreg=0x5A, note="2 of '1/2': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_y_post_flash", "LD Rd, Y+", 160, "ld r17, y+", 2, setup=("ldi r28, 0xF0", "ldi r29, 0x43"), sreg0=0x5A, regs={17: 0xD5, 28: 0xF1, 29: 0x43}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_y_pre_flash", "LD Rd, -Y", 160, "ld r17, -y", 3, setup=("ldi r28, 0xF1", "ldi r29, 0x43"), sreg0=0x5A, regs={17: 0xD5, 28: 0xF0, 29: 0x43}, sreg=0x5A, note="3 of '2/3': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_y_io", "LD Rd, Y", 160, "ld r17, y", 1, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r28, 0x10", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x3C}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_y_post_io", "LD Rd, Y+", 160, "ld r17, y+", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r28, 0x10", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x3C, 28: 0x11, 29: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_y_pre_io", "LD Rd, -Y", 160, "ld r17, -y", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r28, 0x11", "ldi r29, 0x00"), sreg0=0x5A, regs={17: 0x3C, 28: 0x10, 29: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("st_y_sram", "ST Y, Rr", 160, "st y, r16", 1, setup=("ldi r16, 0x5A", "ldi r28, 0x48", "ldi r29, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_y_post_sram", "ST Y+, Rr", 160, "st y+, r16", 1, setup=("ldi r16, 0x5A", "ldi r28, 0x48", "ldi r29, 0x00"), sreg0=0x5A, regs={28: 0x49, 29: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_y_pre_sram", "ST -Y, Rr", 160, "st -y, r16", 2, setup=("ldi r16, 0x5A", "ldi r28, 0x49", "ldi r29, 0x00"), sreg0=0x5A, regs={28: 0x48, 29: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_y_io", "ST Y, Rr", 160, "st y, r16", 1, setup=("ldi r16, 0x5A", "ldi r28, 0x10", "ldi r29, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_y_post_io", "ST Y+, Rr", 160, "st y+, r16", 1, setup=("ldi r16, 0x5A", "ldi r28, 0x10", "ldi r29, 0x00"), sreg0=0x5A, regs={28: 0x11, 29: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_y_pre_io", "ST -Y, Rr", 160, "st -y, r16", 2, setup=("ldi r16, 0x5A", "ldi r28, 0x11", "ldi r29, 0x00"), sreg0=0x5A, regs={28: 0x10, 29: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("ld_z_sram", "LD Rd, Z", 160, "ld r17, z", 1, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r30, 0x48", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x5A}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_z_post_sram", "LD Rd, Z+", 160, "ld r17, z+", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r30, 0x48", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x5A, 30: 0x49, 31: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_z_pre_sram", "LD Rd, -Z", 160, "ld r17, -z", 2, setup=("ldi r16, 0x5A", "sts 0x48, r16", "ldi r30, 0x49", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x5A, 30: 0x48, 31: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_z_flash", "LD Rd, Z", 160, "ld r17, z", 2, setup=("ldi r30, 0xF0", "ldi r31, 0x43"), sreg0=0x5A, regs={17: 0xD5}, sreg=0x5A, note="2 of '1/2': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_z_post_flash", "LD Rd, Z+", 160, "ld r17, z+", 2, setup=("ldi r30, 0xF0", "ldi r31, 0x43"), sreg0=0x5A, regs={17: 0xD5, 30: 0xF1, 31: 0x43}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_z_pre_flash", "LD Rd, -Z", 160, "ld r17, -z", 3, setup=("ldi r30, 0xF1", "ldi r31, 0x43"), sreg0=0x5A, regs={17: 0xD5, 30: 0xF0, 31: 0x43}, sreg=0x5A, note="3 of '2/3': the address is in the mapped program memory (0x4000 and up, p.24)"),
    Case("ld_z_io", "LD Rd, Z", 160, "ld r17, z", 1, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r30, 0x10", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x3C}, sreg=0x5A, note="1 of '1/2': data space (I/O or SRAM), not the mapped program memory"),
    Case("ld_z_post_io", "LD Rd, Z+", 160, "ld r17, z+", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r30, 0x10", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x3C, 30: 0x11, 31: 0x00}, sreg=0x5A, note="2 (no range on this row)"),
    Case("ld_z_pre_io", "LD Rd, -Z", 160, "ld r17, -z", 2, setup=("ldi r16, 0x3C", "out 0x10, r16", "ldi r30, 0x11", "ldi r31, 0x00"), sreg0=0x5A, regs={17: 0x3C, 30: 0x10, 31: 0x00}, sreg=0x5A, note="2 of '2/3': data space (I/O or SRAM), not the mapped program memory"),
    Case("st_z_sram", "ST Z, Rr", 160, "st z, r16", 1, setup=("ldi r16, 0x5A", "ldi r30, 0x48", "ldi r31, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_z_post_sram", "ST Z+, Rr", 160, "st z+, r16", 1, setup=("ldi r16, 0x5A", "ldi r30, 0x48", "ldi r31, 0x00"), sreg0=0x5A, regs={30: 0x49, 31: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_z_pre_sram", "ST -Z, Rr", 160, "st -z, r16", 2, setup=("ldi r16, 0x5A", "ldi r30, 0x49", "ldi r31, 0x00"), sreg0=0x5A, regs={30: 0x48, 31: 0x00}, sreg=0x5A, mem={0x48: 0x5A}),
    Case("st_z_io", "ST Z, Rr", 160, "st z, r16", 1, setup=("ldi r16, 0x5A", "ldi r30, 0x10", "ldi r31, 0x00"), sreg0=0x5A, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_z_post_io", "ST Z+, Rr", 160, "st z+, r16", 1, setup=("ldi r16, 0x5A", "ldi r30, 0x10", "ldi r31, 0x00"), sreg0=0x5A, regs={30: 0x11, 31: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("st_z_pre_io", "ST -Z, Rr", 160, "st -z, r16", 2, setup=("ldi r16, 0x5A", "ldi r30, 0x11", "ldi r31, 0x00"), sreg0=0x5A, regs={30: 0x10, 31: 0x00}, sreg=0x5A, mem={0x10: 0x5A}),
    Case("lds_sram", "LDS", 160, "lds r17, 0x48", 1, setup=("ldi r16, 0x5A", "sts 0x48, r16"), sreg0=0x5A, regs={17: 0x5A}, sreg=0x5A),
    Case("sts_sram", "STS", 160, "sts 0x48, r16", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, sreg=0x5A, mem={0x48: 0x5A}),
    Case("in_io", "IN", 160, "in r17, 0x10", 1, setup=("ldi r16, 0x3C", "out 0x10, r16"), sreg0=0x5A, regs={17: 0x3C}, sreg=0x5A),
    Case("out_io", "OUT", 160, "out 0x11, r16", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, sreg=0x5A, mem={0x11: 0x5A}),
    Case("push_r16", "PUSH", 160, "push r16", 2, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A, 19: 0x5E}, sreg=0x5A, after=("in r19, 0x3d",), stack=True, note="2; SPL goes down by one (p.19); whether the byte lands at the old or the new SPL is not stated, pop_r18 shows the round trip"),
    Case("pop_r18", "POP", 160, "pop r18", 2, setup=("ldi r17, 0x77", "push r17"), sreg0=0x5A, regs={17: 0x77, 18: 0x77, 19: 0x5F}, sreg=0x5A, after=("in r19, 0x3d",), stack=True),
    Case("nop", "NOP", 160, "nop", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A}, sreg=0x5A, note="1; no register or flag effect"),
    Case("sleep", "SLEEP", 160, "sleep", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A}, sreg=0x5A, note="1; no register or flag effect"),
    Case("wdr", "WDR", 160, "wdr", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A}, sreg=0x5A, note="1; no register or flag effect"),
    Case("break", "BREAK", 160, "break", 1, setup=("ldi r16, 0x5A",), sreg0=0x5A, regs={16: 0x5A}, sreg=0x5A, note="1; no register or flag effect"),
)
# fmt: on
