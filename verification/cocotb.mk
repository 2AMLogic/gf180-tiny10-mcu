# Shared cocotb and Icarus rules, called by verification/Makefile.
SIM = icarus
TOPLEVEL_LANG = verilog
COCOTB_RESULTS_FILE = $(SIM_BUILD)/results.xml
export PYTHONPATH := $(TESTDIR):$(dir $(lastword $(MAKEFILE_LIST)))tests/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
