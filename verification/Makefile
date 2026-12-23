# Run the cocotb tests on Icarus Verilog. See README.md for the setup.
#
#   make -C verification             every test
#   make -C verification prog_sram   the program store model
#   make -C verification fetch       reset, instruction fetch and byte reads
#   make -C verification core        instructions on the core

HERE := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
RTL := $(wildcard $(HERE)/../rtl/*.v)
STORE := $(HERE)/models/prog_sram.v

TESTS := prog_sram fetch core
.PHONY: all $(TESTS)
all: $(TESTS)

# Each target compiles its own list of sources, so all of them can run at once.
prog_sram: TOP := prog_sram
prog_sram: SOURCES := $(STORE)
fetch: TOP := tb_fetch
fetch: SOURCES := $(RTL) $(STORE) $(HERE)/tests/fetch/tb_fetch.v
core: TOP := tb_core
core: SOURCES := $(RTL) $(STORE) $(HERE)/tests/core/tb_core.v

comma := ,
empty :=
modules = $(subst $(empty) $(empty),$(comma),$(basename $(notdir $(wildcard $(HERE)/tests/$@/test_*.py))))

$(TESTS):
	@command -v cocotb-config >/dev/null || { echo "cocotb is not on PATH; see verification/README.md" >&2; exit 1; }
	$(MAKE) -f $(HERE)/cocotb.mk TESTDIR=$(HERE)/tests/$@ SIM_BUILD=$(HERE)/sim_build/$@ \
	    COCOTB_TOPLEVEL=$(TOP) COCOTB_TEST_MODULES=$(modules) VERILOG_SOURCES="$(SOURCES)"
