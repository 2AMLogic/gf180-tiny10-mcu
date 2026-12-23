"""Core bench stub: rtl/ has no core yet, so there is nothing to verify.

The one test here fails on purpose, with the message
tools/check_core_stub.py looks for. When rtl/ gains a core, replace this file
with the real bench over it.
"""

import cocotb


@cocotb.test()
async def no_core_yet(dut):
    raise AssertionError("no core yet")
