#!/usr/bin/env bash
# SUPERSEDED: do not use for row T1. This times the stand-in datapath.v with an
# ideal clock, not the core, so its slack says nothing about rtl/. The estimate
# of record comes from run-core.sh in this directory (see README.md). Kept only
# so that run 2 can be reproduced. Usage:
#   spec/timing-estimate/run.sh PDK_LIBS_REF GF180_SRAM_CHECKOUT WORK_DIR
# PDK_LIBS_REF is .../gf180mcuD/libs.ref. Needs yosys and openroad on PATH.
set -euo pipefail
period=66.7 # ns, 15 MHz
load=0.200  # pF, assumed on every SRAM input; the views declare no pin capacitance
here=$(cd "$(dirname "$0")" && pwd)
ref=$1 sram=$2 work=$3
mkdir -p "$work"
cd "$work"
cp "$sram/views/sram_256x32.lef" .
echo 'module sram_256x32(input CLK, input CEN, input GWEN, input [7:0] A, input [31:0] WEN, input [31:0] D, output [31:0] Q); endmodule' > macro.v
for pair in mcu7t5v0:GF018hv5v_mcu_sc7 mcu9t5v0:GF018hv5v_green_sc9; do
  lib=gf180mcu_fd_sc_${pair%%:*} site=${pair##*:}
  cp "$ref/$lib/techlef/${lib}__nom.tlef" "$ref/$lib/lef/$lib.lef" .
  # The five corner pairs of DR-0001, as cell view:SRAM view.
  for corners in ss_125C_3v00:ss_125C_2v97 ss_n40C_3v00:ss_n40C_2v97 \
    tt_025C_3v30:tt_025C_3v30 ff_n40C_3v60:ff_n40C_3v63 ff_125C_3v60:ff_125C_3v63; do
    cell=${corners%%:*} mem=${corners##*:}
    run=${pair%%:*}_${cell%_*}
    cp "$ref/$lib/lib/${lib}__${cell}.lib" .
    # Add the assumed input load, and hold Q to the largest load its table covers.
    sed -e "s/direction : input;/& capacitance : $load;/" \
      -e 's/direction : output;/& max_capacitance : 0.100;/' \
      "$sram/views/liberty/sram_256x32__${mem}.lib" > "sram_256x32__${mem}.lib"
    yosys -q -p "read_verilog $here/datapath.v; read_verilog -lib macro.v
      synth -flatten -top datapath; dfflibmap -liberty ${lib}__${cell}.lib
      abc -liberty ${lib}__${cell}.lib -D 66700; setundef -zero
      hilomap -hicell ${lib}__tieh Z -locell ${lib}__tiel ZN; clean
      write_verilog -noattr $run.v" > "$run.synth.log" 2>&1
    cat > "$run.tcl" <<TCL
read_lef ${lib}__nom.tlef
read_lef $lib.lef
read_lef sram_256x32.lef
read_liberty ${lib}__${cell}.lib
read_liberty sram_256x32__${mem}.lib
read_verilog $run.v
link_design datapath
create_clock -name clk -period $period [get_ports clk]
set_input_delay 20 -clock clk [get_ports pin_in*]
initialize_floorplan -die_area "0 0 1300 1000" -core_area "10 10 1290 990" -site $site
make_tracks
place_inst -name program_memory -location "20 20" -orientation R0 -status FIRM
place_pins -hor_layers Metal3 -ver_layers Metal2
cut_rows -halo_width_x 10 -halo_width_y 10
set_wire_rc -signal -layer Metal3
set_wire_rc -clock -layer Metal4
global_placement -density 0.6 -skip_io
estimate_parasitics -placement
repair_design
repair_timing -setup
repair_timing -hold
detailed_placement
estimate_parasitics -placement
report_worst_slack -max
report_worst_slack -min
report_check_types -max_capacitance -violators
report_checks -path_delay max -digits 2
report_checks -path_delay max -digits 2 -from [get_pins program_memory/Q*]
report_checks -path_delay min -digits 2
report_checks -fields {capacitance} -digits 3 -through [get_pins program_memory/A*]
exit
TCL
    openroad -exit -no_splash "$run.tcl" > "$run.log" 2>&1
    slack=$(sed -n 's/^worst slack max //p' "$run.log")
    hold=$(sed -n 's/^worst slack min //p' "$run.log")
    awk -v r="$run" -v s="$slack" -v h="$hold" -v p="$period" 'BEGIN { printf "%s: setup slack %.1f ns of %.1f, limit about %.1f MHz, hold slack %.2f ns (estimate)\n", r, s, p, 1000 / (p - s), h }'
  done
done
