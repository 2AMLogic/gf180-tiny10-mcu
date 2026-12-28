# The compatibility programs on the reference, and the cocotb tests of rtl/ on
# Icarus Verilog. See README.md for the setup.
#
#   make -C verification             compat, compat-core, then every cocotb test
#   make -C verification programs    build every program into build/
#   make -C verification compat      controls, programs, then the reference runs and the comparison
#   make -C verification compat-core the same programs on rtl/, the comparison, and its controls
#   make -C verification gates [NETLIST=path]
#                                    S1–S5 on a gate netlist (needs the PDK; not in CI)
#   make -C verification gates-control [NETLIST=path]
#                                    that run has to fail with one cell of the ALU swapped
#   make -C verification controls    negative controls that need only Python
#   make -C verification cocotb      every cocotb test:
#   make -C verification prog_sram     the program store model
#   make -C verification fetch         reset, instruction fetch and byte reads
#   make -C verification carry_add     the adder of the target, the pointer and the ALU
#   make -C verification core          instructions on the core
#   make -C verification ret_clocks_N     RET with N = 4, 5 or 6 clocks: the same stack and address
#   make -C verification ports          port B and the pin interrupts of rtl/port_b.v
#   make -C verification timer          the 16-bit timer of rtl/timer.v
#   make -C verification sysctrl        clock control, reset, sleep, the watchdog and the monitor of rtl/sysctrl.v, alone
#   make -C verification sleep          the same with the core: SLEEP, WDR and the wake-up
#   make -C verification switch        the handover of the memory clock, rtl/sram_port.v alone
#   make -C verification tpi            the programming port, the memory switch and a load through the pins
#   make -C verification coverage    every row of the instruction summary has a test that ran in core
#   make -C verification clean       remove build/ and sim_build/
#
# The tool pins are in ../scripts/setup-env.sh; ../scripts/check.sh calls these
# targets, and CI calls check.sh. A missing tool fails the build, it is never
# skipped.

HERE := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
RET_TESTS := ret_clocks_4 ret_clocks_5 ret_clocks_6
TESTS := prog_sram fetch carry_add core $(RET_TESTS) ports timer switch tpi sysctrl sleep

.PHONY: all programs compat compat-core core_programs mcu_programs sysctrl_programs gate_programs gate_mcu_programs gates gates-control controls cocotb coverage clean $(TESTS)
all: compat compat-core cocotb

# ---- compatibility programs ----
# Built with avr-gcc -mmcu=attiny10 and run on the reference
# (../scripts/fetch-reference.sh) by run_compat.py. One C program is one file
# programs/<name>.c; the instruction program is generated from
# programs/instructions/cases.py, in chunks that each fit the 1 KiB flash.
# These paths are relative to this directory, so use make -C verification.
PYTHON_BIN ?= python3
AVR_GCC ?= avr-gcc
MCU := -mmcu=attiny10
CFLAGS := $(MCU) -Os -Wall -Wextra -Iprograms
ASFLAGS := $(MCU) -nostdlib -nostartfiles -x assembler-with-cpp
BUILD := build

MCU_PROGRAMS := blink constants interrupts pwm
SYSCTRL_PROGRAMS := sleep_int0 sleep_pcint clock_prescaler watchdog_reset
INSTRUCTION_CHUNKS := $(shell $(PYTHON_BIN) programs/instructions/gen.py --list)
ELFS := $(addprefix $(BUILD)/,$(addsuffix .elf,$(MCU_PROGRAMS) $(SYSCTRL_PROGRAMS) $(INSTRUCTION_CHUNKS)))

define CHECK_AVR_GCC
@command -v $(AVR_GCC) >/dev/null 2>&1 || { echo "avr-gcc is not on PATH: see scripts/setup-env.sh --check" >&2; exit 1; }
endef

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

compat: controls
	$(PYTHON_BIN) run_compat.py

compat-core:
	$(PYTHON_BIN) run_compat.py --core
	$(PYTHON_BIN) -m unittest test_core_compat

controls:
	$(PYTHON_BIN) -m unittest test_run_compat test_check_coverage

# ---- cocotb tests ----
RTL := $(wildcard $(HERE)/../rtl/*.v)
STORE := $(HERE)/models/prog_sram.v
PINS := $(HERE)/models/pin_model.v

cocotb: $(TESTS) coverage

coverage: core
	$(PYTHON_BIN) check_coverage.py $(HERE)/sim_build/core/results.xml

# Each target compiles its own list of sources, so all of them can run at once. DIR is
# where its test modules are; the program runs share those of core_programs.
prog_sram: DIR := prog_sram
prog_sram: TOP := prog_sram
prog_sram: SOURCES := $(STORE)
fetch: DIR := fetch
fetch: TOP := tb_fetch
fetch: SOURCES := $(RTL) $(STORE) $(HERE)/tests/fetch/tb_fetch.v
carry_add: DIR := carry_add
carry_add: TOP := tb_carry_add
carry_add: SOURCES := $(HERE)/../rtl/carry_add.v $(HERE)/tests/carry_add/tb_carry_add.v
core: DIR := core
core: TOP := tb_core
core: SOURCES := $(RTL) $(STORE) $(HERE)/tests/core/tb_core.v
$(RET_TESTS): DIR := ret_clocks
$(RET_TESTS): TOP := tb_core
$(RET_TESTS): SOURCES := $(RTL) $(STORE) $(HERE)/tests/core/tb_core.v
$(RET_TESTS): PARAM_ARGS = -DTB_RET_CLOCKS=$(@:ret_clocks_%=%)
$(RET_TESTS): export EXPECTED_RET_CLOCKS = $(@:ret_clocks_%=%)
ports: DIR := ports
ports: TOP := tb_ports
ports: SOURCES := $(RTL) $(PINS) $(HERE)/tests/ports/tb_ports.v
timer: DIR := timer
timer: TOP := timer
timer: SOURCES := $(RTL)
switch: DIR := switch
switch: TOP := sram_port
switch: SOURCES := $(HERE)/../rtl/sram_port.v $(HERE)/../rtl/gate_latch.v
tpi: DIR := tpi
tpi: TOP := tb_tpi
tpi: SOURCES := $(RTL) $(STORE) $(PINS) $(HERE)/tests/tpi/tb_tpi.v
sysctrl: DIR := sysctrl
sysctrl: TOP := tb_sysctrl
sysctrl: SOURCES := $(RTL) $(HERE)/tests/sysctrl/tb_sysctrl.v
sleep: DIR := sleep
sysctrl_programs: DIR := sysctrl_programs
sysctrl_programs: export COMPAT_PROGRAMS := $(SYSCTRL_PROGRAMS)
sleep sysctrl_programs: TOP := tb_sleep
sleep sysctrl_programs: SOURCES := $(RTL) $(STORE) $(PINS) $(HERE)/tests/core/tb_core.v $(HERE)/tests/sleep/tb_sleep.v
# Not tests: run_compat.py --core calls these to run the programs in build/, and judges
# the records. The instruction chunks want a test register at every I/O address, which
# tb_core.v has. S2–S5 need the port and timer, and S6–S9 also need sysctrl.
core_programs: DIR := core_programs
core_programs: TOP := tb_core
core_programs: SOURCES := $(RTL) $(STORE) $(HERE)/tests/core/tb_core.v
core_programs: export COMPAT_PROGRAMS := $(INSTRUCTION_CHUNKS)
mcu_programs: DIR := core_programs
mcu_programs: TOP := tb_mcu
mcu_programs: SOURCES := $(RTL) $(STORE) $(HERE)/tests/core/tb_core.v $(PINS) \
	$(HERE)/tests/ports/tb_mcu.v
mcu_programs: export COMPAT_PROGRAMS := $(MCU_PROGRAMS)

# The same programs on a gate netlist: run_compat.py --gates NETLIST calls these, and sets
# NETLIST and CELLS, the directory of the PDK's cell models. They need the PDK, so no
# other target and no CI job uses them. Both benches join the netlist's one-bit output
# ports through `include "core_sram_ports.vh" in tests/gates: the search path and the
# recompile on that file come from VERILOG_INCLUDE_DIRS and CUSTOM_COMPILE_DEPS.
GATES = $(NETLIST) $(CELLS)/primitives.v $(CELLS)/gf180mcu_fd_sc_mcu9t5v0.v $(STORE) \
	$(HERE)/tests/core/tb_core.v $(HERE)/tests/gates/tb_gates.v
gate_programs: DIR := core_programs
gate_programs: TOP := tb_gates
gate_programs: SOURCES = $(GATES)
gate_programs: export COMPAT_PROGRAMS := $(INSTRUCTION_CHUNKS)
gate_mcu_programs: DIR := core_programs
gate_mcu_programs: TOP := tb_gates_mcu
gate_mcu_programs: SOURCES = $(GATES) $(PINS) $(HERE)/tests/gates/tb_gates_mcu.v \
	$(HERE)/../rtl/port_b.v $(HERE)/../rtl/timer.v
gate_mcu_programs: export COMPAT_PROGRAMS := $(MCU_PROGRAMS)
gate_programs gate_mcu_programs: VERILOG_INCLUDE_DIRS := $(HERE)/tests/gates
gate_programs gate_mcu_programs: CUSTOM_COMPILE_DEPS := $(HERE)/tests/gates/core_sram_ports.vh

# make -C verification gates [NETLIST=path]
NETLIST ?= $(HERE)/../layout/out/route/core_sram.v
gates:
	$(PYTHON_BIN) run_compat.py --gates $(abspath $(NETLIST))
gates-control:
	$(PYTHON_BIN) gate_control.py $(abspath $(NETLIST))

comma := ,
empty :=
modules = $(subst $(empty) $(empty),$(comma),$(basename $(notdir $(wildcard $(HERE)/tests/$(DIR)/test_*.py))))

$(TESTS) core_programs mcu_programs sysctrl_programs gate_programs gate_mcu_programs:
	@command -v cocotb-config >/dev/null || { echo "cocotb is not on PATH; see verification/README.md" >&2; exit 1; }
	$(MAKE) -f $(HERE)/cocotb.mk TESTDIR=$(HERE)/tests/$(DIR) SIM_BUILD=$(HERE)/sim_build/$@ \
	    COCOTB_TOPLEVEL=$(TOP) COCOTB_TEST_MODULES=$(modules) VERILOG_SOURCES="$(SOURCES)" \
	    VERILOG_INCLUDE_DIRS="$(VERILOG_INCLUDE_DIRS)" CUSTOM_COMPILE_DEPS="$(CUSTOM_COMPILE_DEPS)" \
	    PARAM_ARGS="$(PARAM_ARGS)"

clean:
	rm -rf $(BUILD) sim_build
