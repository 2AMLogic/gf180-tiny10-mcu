"""Negative controls for the store check of run_compat.py.

    make -C verification controls

Two cases of one chunk expect the same byte at the same address, as the store
cases of programs/instructions/cases.py do. The second must not pass on the
byte the first one left. The traces are written by hand in the format of the
reference's instruction log, so this needs neither avr-gcc nor the reference.
"""

import unittest

from run_compat import Replay, check_case, judge, trace_addresses

STORE = "ST      (R16)->5a (48)<-5a"
NAMES = {
    label + name: base + offset
    for name, base in (("first", 0x10), ("second", 0x20))
    for label, offset in (("c_", 0), ("t_", 2), ("k_", 4), ("v_", 4))
}


class OneCycle:
    """Stands in for the reference: every instruction costs one cycle."""

    sees_ram = True  # its trace has the stores into RAM

    def cost(self, elf, position):
        return 1


def differences(first, second, setup="LDI     (R16)<-5a", skip=False):
    """What check_case reports for each of the two cases."""
    trace = []
    for name, before, test in (
        ("first", "LDI     (R16)<-5a", first),
        ("second", setup, second),
    ):
        at = NAMES["c_" + name]
        trace += [
            f"{at:04x}: {before}",
            f"{at + 2:04x}: {test}",
            f"{at + 4:04x}: IN      (R24)<-00 (SREG)->'-'",
            f"{at + 6:04x}: OUT     (R24)->00 (20)<-00",
        ]
    addresses, replay, found = trace_addresses(trace), Replay(trace), []
    for name in ("first", "second"):
        case = {
            "name": name,
            "chunk": "control",
            "page": 160,
            "test": "t_" + name,
            "next": "k_" + name if skip and name == "second" else None,
            "n_save": 2,
            "sreg_slot": 0x20,
            "mem": {"72": 0x5A},
            "regs": {},
            "sreg": 0x00,
            "cycles": 1,
            "known": {},
        }
        result, _ = check_case(case, addresses, NAMES, replay, OneCycle())
        found.append((result, judge(case, result)[1]))
    return found


AGREES = ([], False)
NOT_STORED = ([("data 0x48", 0x5A, None)], True)


class StoreCheck(unittest.TestCase):
    def test_both_stores_happen(self):
        self.assertEqual(differences(STORE, STORE), [AGREES, AGREES])

    def test_missing_store_fails(self):
        self.assertEqual(differences(STORE, "NOP"), [AGREES, NOT_STORED])

    def test_store_to_another_address_fails(self):
        self.assertEqual(
            differences(STORE, "ST      (R16)->5a (4a)<-5a"), [AGREES, NOT_STORED]
        )

    def test_byte_from_the_setup_is_not_the_store(self):
        self.assertEqual(
            differences(STORE, "NOP", setup="STS     (R16)->5a (48)<-5a"),
            [AGREES, NOT_STORED],
        )

    def test_skip_case_reads_its_own_setup_only(self):
        skip = "SBIC    (48)->5a"
        own = differences(STORE, skip, setup="OUT     (R16)->5a (48)<-5a", skip=True)
        self.assertEqual(own, [AGREES, AGREES])
        self.assertEqual(differences(STORE, skip, skip=True), [AGREES, NOT_STORED])


if __name__ == "__main__":
    unittest.main()
