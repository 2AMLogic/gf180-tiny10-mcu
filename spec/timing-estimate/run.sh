#!/usr/bin/env bash
# Timing estimate behind row T1. Usage:
#   spec/timing-estimate/run.sh PDK_LIBS_REF GF180_SRAM_CHECKOUT WORK_DIR
# PDK_LIBS_REF is .../gf180mcuD/libs.ref. Needs yosys and openroad on PATH.
set -euo pipefail
period=66.7 # ns, 15 MHz
here=$(cd "$(dirname "$0")" && pwd)
ref=$1 sram=$2 work=$3
mkdir -p "$work"
cd "$work"
cp "$sram/views/sram_256x32.lef" .
echo 'module sram_256x32(input CLK, input CEN, input GWEN, input [7:0] A, input [31:0] WEN, input [31:0] D, output [31:0] Q); endmodule' > macro.v
for pair in mcu7t5v0:GF018hv5v_mcu_sc7 mcu9t5v0:GF018hv5v_green_sc9; do
  lib=gf180mcu_fd_sc_${pair%%:*} site=${pair##*:}
  cp "$ref/$lib/techlef/${lib}__nom.tlef" "$ref/$lib/lef/$lib.lef" .
  for corner in ss_125C ss_n40C; do
    run=${pair%%:*}_$corner
    cp "$ref/$lib/lib/${lib}__${corner}_3v00.lib" "$sram/views/liberty/sram_256x32__${corner}_2v97.lib" .
    yosys -q -p "read_verilog $here/datapath.v; read_verilog -lib macro.v
      synth -flatten -top datapath; dfflibmap -liberty ${lib}__${corner}_3v00.lib
      abc -liberty ${lib}__${corner}_3v00.lib -D 66700; setundef -zero
      hilomap -hicell ${lib}__tieh Z -locell ${lib}__tiel ZN; clean
      write_verilog -noattr $run.v" > "$run.synth.log" 2>&1
    cat > "$run.tcl" <<TCL
read_lef ${lib}__nom.tlef
read_lef $lib.lef
read_lef sram_256x32.lef
read_liberty ${lib}__${corner}_3v00.lib
read_liberty sram_256x32__${corner}_2v97.lib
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
detailed_placement
estimate_parasitics -placement
report_worst_slack -max
report_checks -path_delay max -digits 2
report_checks -path_delay max -digits 2 -from [get_pins program_memory/Q*]
exit
TCL
    openroad -exit -no_splash "$run.tcl" > "$run.log" 2>&1
    slack=$(sed -n 's/^worst slack max //p' "$run.log")
    awk -v r="$run" -v s="$slack" -v p="$period" 'BEGIN { printf "%s: slack %.1f ns of %.1f, limit about %.1f MHz (estimate)\n", r, s, p, 1000 / (p - s) }'
  done
done
