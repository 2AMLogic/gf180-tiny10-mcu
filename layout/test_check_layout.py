"""Tests of the netlist check of check_layout.py.

    python3 -m unittest discover -s layout -p 'test_*.py'

They need neither the PDK nor `klt`, so they run in CI.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_layout

HEADER = """module top (clk, a, z, q);
  input clk;
  input [1:0] a;
  output z;
  output q;
  wire clk;
  wire [1:0] a;
  wire z;
  wire q;
"""
FOOTER = "endmodule\n"


class UndrivenTests(unittest.TestCase):
    def undriven(self, body):
        return check_layout.undriven(HEADER + body + FOOTER)

    def test_a_netlist_whose_nets_all_have_a_driver_reports_nothing(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__inv_1 u1 (.I(a[0]), .ZN(n1));
  gf180mcu_fd_sc_mcu9t5v0__dffq_1 u2 (.D(n1), .CLK(clk), .Q(q));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u3 (.I(q), .Z(z));
  gf180mcu_fd_sc_mcu9t5v0__tieh t1 (.Z(tied));
  sram_256x32 program_memory (.CLK(clk), .CEN(n1), .GWEN(tied), .A({a[1], a[0]}),
    .D({a[1], a[0]}), .WEN({tied, tied}), .Q(sq));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u4 (.I(sq), .Z(sq2));
"""), ([], []))

    def test_an_input_on_a_net_nothing_drives_is_named(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__mux2_1 u4 (.I0(a[0]), .I1(a[1]), .S(open_select), .Z(z));
"""), (["open_select"], []))

    def test_an_output_left_empty_and_a_constant_are_not_nets(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__inv_3 clkload1 (.I(clk));
  gf180mcu_fd_sc_mcu9t5v0__nand2_1 u5 (.A1(a[0]), .A2(1'b0), .ZN(z));
"""), ([], []))

    def test_two_output_pins_on_one_net_are_reported_apart(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__inv_1 u1 (.I(a[0]), .ZN(n1));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u2 (.I(a[1]), .Z(n1));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u3 (.I(n1), .Z(z));
"""), ([], ["n1"]))

    def test_s_selects_on_a_multiplexer_and_drives_on_an_adder(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__mux2_1 u4 (.I0(a[0]), .I1(a[1]), .S(s), .Z(z));
"""), (["s"], []))
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__addh_1 u5 (.A(a[0]), .B(a[1]), .CO(c), .S(s));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u6 (.I(s), .Z(z));
"""), ([], []))

    def test_an_escaped_net_and_a_bit_of_one_are_read_as_written(self):
        self.assertEqual(self.undriven("""
  gf180mcu_fd_sc_mcu9t5v0__nand2_1 \\u_core/u_fetch/_148_  (.A1(\\u_core/stall ),
    .A2(a[0]), .ZN(\\u_core/nvm_rdata [3] ));
  gf180mcu_fd_sc_mcu9t5v0__buf_2 u7 (.I(\\u_core/nvm_rdata [3] ), .Z(z));
"""), (["\\u_core/stall"], []))


if __name__ == "__main__":
    unittest.main()
