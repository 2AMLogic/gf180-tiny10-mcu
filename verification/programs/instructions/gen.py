#!/usr/bin/env python3
"""Emit the instruction program from its case table.

The program is too large for the 1 KiB flash of the part, so it is split into
chunks, each built and run on its own:

    python3 programs/instructions/gen.py --list                 chunk names
    python3 programs/instructions/gen.py --emit NAME --out DIR  DIR/NAME.S and DIR/NAME.json

NAME.S is assembly for avr-gcc -mmcu=attiny10 (one word per instruction).
NAME.json is the manifest run_compat.py checks the reference's trace against:
per case the label of the instruction under test, the label where its results
are saved (on I/O addresses, so that they are
seen at the ports of the core), how many instructions that save takes, the expected state, and for
a control-flow case the label that must execute next.

Layout of one chunk:

    rjmp prog                      reset vector
    prog:
        ldi r25, 0x5F              stack pointer to the top of SRAM (RAMEND, p.25)
        out 0x3d, r25
        <cases, in table order>
    done:
        rjmp .-2                   stop: the reference reports a normal exit
        .org 0x3F0
    flash_k:  .byte 0xD5, 0x3A     two constants read through the 0x4000 mapping

Layout of one case (r24 and r25 are reserved for this protocol; no case may
name them):

    c_<name>:
        ldi r25, <SREG before>     flags before the instruction
        out 0x3f, r25
        [ldi r25, 0x5F             stack pointer reset, for a case marked stack
         out 0x3d, r25]
        <case setup>
    t_<name>:
        <the instruction under test>
    v_<name>:
        <case "after" lines>
        in  r24, 0x3f              SREG after the instruction, then
        out 0x20, r24              to I/O address 0x20, and each watched
        out 0x21, r16 ...          register to 0x21, 0x22, ...
        [lds r24, <address>        and each expected byte of RAM, read back,
         out 0x23, r24]            to the addresses after those

A case that expects a byte in RAM also writes its complement there before the
instruction under test.

A control-flow case adds a marker instruction (ldi r23, 0x5A) that executes
only when the instruction does not jump over it, so the trace shows which way
control went:

    branch (BRxx, BRBS, BRBC, CPSE, SBRC, SBRS, SBIC, SBIS, RJMP, IJMP):
        t_: <insn>   ; target k_
        f_: ldi r23, 0x5A
        k_: v_ ...
    call (RCALL, ICALL):
        t_: <insn>   ; target s_
        f_: rjmp d_
        s_: ldi r23, 0x5A ; ret
        d_: v_ ...
    return (RET, RETI): the return address is pushed first
        t_: <insn>   ; target r_
        f_: ldi r23, 0x5A
        r_: v_ ...
"""

import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from cases import CASES, KNOWN_DIFFERENCES, OPEN_DIFFERENCES, SUMMARY

FLASH_CONST = (0xD5, 0x3A)
FLASH_CONST_ADDR = 0x3F0
MAX_WORDS = 480
PROLOGUE = 3
SRAM_BASE = 0x40
# Results are saved to I/O addresses, so that a run which sees only the ports of the core
# sees them. No case uses these addresses.
SLOT_SREG = 0x20
MARKER = "ldi r23, 0x5A"
Z = (30, 31)
RESERVED = re.compile(r"\br2[45]\b")


class LayoutError(Exception):
    pass


def z_load(label):
    return [
        f"ldi r{Z[0]}, lo8(pm({label}))",
        f"ldi r{Z[1]}, hi8(pm({label}))",
    ]


AIMED = frozenset(
    [
        "RJMP",
        "BRBS",
        "BRBC",
        "BREQ",
        "BRNE",
        "BRCS",
        "BRCC",
        "BRSH",
        "BRLO",
        "BRMI",
        "BRPL",
        "BRGE",
        "BRLT",
        "BRHS",
        "BRHC",
        "BRTS",
        "BRTC",
        "BRVS",
        "BRVC",
        "BRIE",
        "BRID",
    ]
)


def instruction(c):
    """The instruction under test, with the case's own target label filled in."""
    if c.flow == "branch" and c.mnemonic in AIMED:
        head, sep, target = c.insn.rpartition(" ")
        if not sep or target != "k":
            raise LayoutError(
                f"{c.name}: a branch case aims at 'k', the placeholder target, not {c.insn!r}"
            )
        return head + " k_" + c.name
    if c.flow == "call" and c.mnemonic == "RCALL":
        if c.insn != "rcall s":
            raise LayoutError(
                f"{c.name}: an RCALL case is written 'rcall s', the placeholder target, not {c.insn!r}"
            )
        return "rcall s_" + c.name
    return c.insn


def ram_bytes(c):
    """The bytes the case expects in RAM, as (address, value)."""
    return sorted((a, v) for a, v in c.mem.items() if a >= SRAM_BASE)


def case_lines(c):
    """Return (labels, instruction) lines for one case; None marks a label-only line."""
    out = [(["c_" + c.name], f"ldi r25, 0x{c.sreg0:02X}"), ([], "out 0x3f, r25")]
    if c.stack or c.flow == "call":
        out += [([], "ldi r25, 0x5F"), ([], "out 0x3d, r25")]
    if c.flow == "branch":
        out.append(([], "ldi r23, 0x00"))
    elif c.flow == "call":
        out.append(([], "ldi r23, 0x00"))
        if c.mnemonic == "ICALL":
            out += [([], s) for s in z_load("s_" + c.name)]
    elif c.flow == "return":
        out.append(([], "ldi r25, 0x5F"))
        out.append(([], "out 0x3d, r25"))
        out += [
            ([], f"ldi r26, lo8(pm(r_{c.name}))"),
            ([], f"ldi r27, hi8(pm(r_{c.name}))"),
        ]
        out += [([], "push r26"), ([], "push r27"), ([], "ldi r23, 0x00")]
    elif c.flow:
        raise LayoutError(f"{c.name}: unknown flow {c.flow!r}")
    if c.mnemonic == "IJMP":
        out += [([], s) for s in z_load("k_" + c.name)]
    out += [([], s) for s in c.setup]
    # A byte of RAM that the case expects holds something else before the instruction,
    # so that reading it back shows that this instruction stored it.
    for address, value in ram_bytes(c):
        out += [([], f"ldi r25, 0x{value ^ 0xFF:02X}"), ([], f"sts 0x{address:02X}, r25")]
    out.append((["t_" + c.name], instruction(c)))
    if c.flow == "branch":
        out += [(["f_" + c.name], MARKER), (["k_" + c.name], None)]
    elif c.flow == "call":
        out += [
            (["f_" + c.name], "rjmp d_" + c.name),
            (["s_" + c.name], MARKER),
            ([], "ret"),
            (["d_" + c.name], None),
        ]
    elif c.flow == "return":
        out += [(["f_" + c.name], MARKER), (["r_" + c.name], None)]
    verify = [([], s) for s in c.after]
    verify += [([], "in r24, 0x3f"), ([], f"out 0x{SLOT_SREG:02X}, r24")]
    for k, reg in enumerate(sorted(c.regs)):
        verify.append(([], f"out 0x{SLOT_SREG + 1 + k:02X}, r{reg}"))
    for k, (address, _) in enumerate(ram_bytes(c)):
        slot = SLOT_SREG + 1 + len(c.regs) + k
        verify += [([], f"lds r24, 0x{address:02X}"), ([], f"out 0x{slot:02X}, r24")]
    verify[0] = (["v_" + c.name], verify[0][1])
    return out + verify


def case_skipped(c):
    if c.flow == "return" or (c.flow == "branch" and c.taken):
        return 1
    return 0


def case_next(c):
    if c.flow == "branch":
        return ("k_" if c.taken else "f_") + c.name
    if c.flow == "call":
        return "s_" + c.name
    if c.flow == "return":
        return "r_" + c.name
    return None


def check_table():
    errors = []
    pages = {m: p for p, m in SUMMARY}
    names = set()
    for c in CASES:
        if c.name in names:
            errors.append(f"duplicate case name {c.name}")
        names.add(c.name)
        if pages.get(c.mnemonic) != c.page:
            errors.append(
                f"{c.name}: {c.mnemonic!r} is not on page {c.page} of the summary"
            )
        if not 0 <= c.sreg0 <= 0xFF or not 0 <= c.sreg <= 0xFF:
            errors.append(f"{c.name}: SREG byte out of range")
        if any(RESERVED.search(s) for s in (c.insn,) + tuple(c.setup) + tuple(c.after)):
            errors.append(f"{c.name}: r24 and r25 are reserved for the save protocol")
        if any(r in (24, 25) for r in c.regs):
            errors.append(f"{c.name}: r24 and r25 are reserved for the save protocol")
        if any(SLOT_SREG <= a < SLOT_SREG + 1 + len(c.regs) + len(ram_bytes(c)) for a in c.mem):
            errors.append(f"{c.name}: a save slot (0x20 up) is also an expected write")
    covered = {c.mnemonic for c in CASES}
    for page, mnemonic in SUMMARY:
        if mnemonic not in covered:
            errors.append(f"no case for {mnemonic} (p.{page})")
    for name in (*KNOWN_DIFFERENCES, *OPEN_DIFFERENCES):
        if name not in names:
            errors.append(f"a listed difference names the unknown case {name}")
    if errors:
        raise LayoutError("\n".join(errors))


def chunks():
    out, current, words = [], [], PROLOGUE
    for c in CASES:
        lines = case_lines(c)
        size = sum(1 for _, insn in lines if insn)
        if current and words + size > MAX_WORDS:
            out.append(current)
            current, words = [], PROLOGUE
        current.append((c, lines))
        words += size
    if current:
        out.append(current)
    return out


def chunk_name(index):
    return f"instructions-{index:02d}"


def assembly(body):
    text = ["    rjmp prog", "prog:", "    ldi r25, 0x5F", "    out 0x3d, r25"]
    for _, lines in body:
        for labels, insn in lines:
            text += [f"{label}:" for label in labels]
            if insn:
                text.append("    " + insn)
    text += [
        "done:",
        "    rjmp .-2",
        f"    .org 0x{FLASH_CONST_ADDR:03X}",
        "flash_k:",
        "    .byte " + ", ".join(f"0x{b:02X}" for b in FLASH_CONST),
    ]
    return "\n".join(text) + "\n"


def manifest(name, body):
    cases = []
    for c, lines in body:
        insns = [insn for _, insn in lines if insn]
        cases.append(
            {
                "name": c.name,
                "mnemonic": c.mnemonic,
                "page": c.page,
                "cycles": c.cycles,
                "test": "t_" + c.name,
                "verify": "v_" + c.name,
                "n_save": len(c.after) + 2 + len(c.regs) + 2 * len(ram_bytes(c)),
                "sreg_slot": SLOT_SREG,
                "readback": {
                    str(SLOT_SREG + 1 + len(c.regs) + k): v
                    for k, (_, v) in enumerate(ram_bytes(c))
                },
                "executed": len(insns) - case_skipped(c),
                "next": case_next(c),
                "sreg": c.sreg,
                "regs": {
                    str(SLOT_SREG + 1 + k): v
                    for k, (r, v) in enumerate(sorted(c.regs.items()))
                },
                "mem": {str(a): v for a, v in sorted(c.mem.items())},
                "note": c.note,
                "known": KNOWN_DIFFERENCES.get(c.name, {}),
                "open": OPEN_DIFFERENCES.get(c.name, {}),
            }
        )
    return {
        "chunk": name,
        "code_bytes": 2
        * (
            PROLOGUE
            + sum(len([insn for _, insn in lines if insn]) for _, lines in body)
            + 1
        ),
        "flash_const_addr": FLASH_CONST_ADDR + 0x4000,
        "flash_const": list(FLASH_CONST),
        "executed": PROLOGUE + sum(x["executed"] for x in cases),
        "cases": cases,
    }


def main():
    ap = argparse.ArgumentParser(
        description="emit the instruction program from its case table"
    )
    ap.add_argument("--list", action="store_true", help="print the chunk names")
    ap.add_argument("--emit", metavar="NAME", help="write NAME.S and NAME.json")
    ap.add_argument("--out", default="build", help="output directory (default build)")
    args = ap.parse_args()
    check_table()
    parts = chunks()
    if args.list:
        for index in range(len(parts)):
            print(chunk_name(index))
        return 0
    for index, body in enumerate(parts):
        if chunk_name(index) != args.emit:
            continue
        out = Path(args.out)
        out.mkdir(parents=True, exist_ok=True)
        (out / (args.emit + ".S")).write_text(assembly(body))
        (out / (args.emit + ".json")).write_text(
            json.dumps(manifest(args.emit, body), indent=1) + "\n"
        )
        return 0
    ap.error(f"there is no chunk named {args.emit!r}")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except LayoutError as exc:
        print(f"gen.py: {exc}", file=sys.stderr)
        sys.exit(2)
