# Builds the compatibility programs with avr-gcc -mmcu=attiny10 and runs them
# on the reference (../scripts/fetch-reference.sh) through run_compat.py.
#
#   make -C verification programs   build every program into build/
#   make -C verification compat     programs, then the reference runs and the comparison
#   make -C verification cocotb     the cocotb/Icarus bench: reports "no core yet" until rtl/ has a core
#   make -C verification all        compat, then cocotb
#   make -C verification clean      remove build/ and sim_build/
#
# The toolchain pins are in ../scripts/setup-env.sh; ../scripts/check.sh calls
# these targets, and CI calls check.sh. A missing tool fails the build, it is
# never skipped. One C program is one file programs/<name>.c; the
# instruction program is generated from programs/instructions/cases.py, in
# chunks that each fit the 1 KiB flash. Paths are relative to this directory,
# so run it as make -C verification.
PYTHON_BIN ?= python3
AVR_GCC ?= avr-gcc
MCU := -mmcu=attiny10
CFLAGS := $(MCU) -Os -Wall -Wextra -Iprograms
ASFLAGS := $(MCU) -nostdlib -nostartfiles -x assembler-with-cpp
BUILD := build

C_PROGRAMS := blink constants interrupts pwm
INSTRUCTION_CHUNKS := $(shell $(PYTHON_BIN) programs/instructions/gen.py --list 2>/dev/null)
ELFS := $(addprefix $(BUILD)/,$(addsuffix .elf,$(C_PROGRAMS) $(INSTRUCTION_CHUNKS)))

define CHECK_AVR_GCC
@command -v $(AVR_GCC) >/dev/null 2>&1 || { echo "avr-gcc is not on PATH: see scripts/setup-env.sh --check" >&2; exit 1; }
endef

.PHONY: all programs compat cocotb clean
all: compat cocotb

programs: $(ELFS)

$(BUILD):
	mkdir -p $@

$(BUILD)/%.elf: programs/%.c programs/regs.h | $(BUILD)
	$(CHECK_AVR_GCC)
	$(AVR_GCC) $(CFLAGS) -o $@ $<

$(BUILD)/instructions-%.elf: programs/instructions/gen.py programs/instructions/cases.py | $(BUILD)
	$(CHECK_AVR_GCC)
	$(PYTHON_BIN) programs/instructions/gen.py --emit instructions-$* --out $(BUILD)
	$(AVR_GCC) $(ASFLAGS) -o $@ $(BUILD)/instructions-$*.S

compat:
	$(PYTHON_BIN) run_compat.py

cocotb:
	@"$(PYTHON_BIN)" tools/check_core_stub.py $(CURDIR)/sim_build/core_stub/results.xml -- \
	    $(MAKE) -f cocotb.mk TESTDIR=$(CURDIR)/tests/core TOPLEVEL=core_stub COCOTB_TEST_MODULES=test_core_stub \
	    VERILOG_SOURCES=$(CURDIR)/models/core_stub.v SIM_BUILD=$(CURDIR)/sim_build/core_stub \
	    COCOTB_RESULTS_FILE=$(CURDIR)/sim_build/core_stub/results.xml

clean:
	rm -rf $(BUILD) sim_build
