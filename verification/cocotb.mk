# Shared cocotb and Icarus rules, called by verification/Makefile.
SIM = icarus
TOPLEVEL_LANG = verilog
COCOTB_RESULTS_FILE = $(SIM_BUILD)/results.xml
VERIFICATION := $(dir $(lastword $(MAKEFILE_LIST)))
export PYTHONPATH := $(TESTDIR):$(VERIFICATION)tests/lib:$(VERIFICATION)tests/core:$(VERIFICATION)
COMPILE_ARGS += $(PARAM_ARGS)
include $(shell cocotb-config --makefiles)/Makefile.sim
