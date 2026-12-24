#!/usr/bin/env bash
# Timing of the core in rtl/ with the program SRAM, behind row T1. Usage:
#   spec/timing-estimate/run-core.sh PDK_LIBS_REF GF180_SRAM_CHECKOUT WORK_DIR
# PDK_LIBS_REF is .../gf180mcuD/libs.ref. Needs yosys and openroad on PATH.
# One netlist and one layout for each cell library, mapped at the slowest corner
# and timed at all five corner pairs, with a clock tree and global routing.
# Timing is repaired once more after global routing, on the parasitics of that
# route. README.md gives the delays allowed outside the core. The digests of the
# sources it read are written to WORK_DIR/sources.sha256.
set -euo pipefail
period=66.7     # ns, 15 MHz
load=0.200      # pF, assumed on every SRAM input; the views declare no pin capacitance
uncertainty=0.5 # ns, assumed clock jitter and margin
# The delays outside the core are assumed, and are requirements on peripherals that
# are not built. rd_mux and the two bus figures leave out the select tree of the
# read multiplexer (README.md, run 5).
# ns after the clock edge at which an input is valid
in_irq=4        # irq: a flag flip-flop, an enable flip-flop and one gate
in_early=0.4    # for hold: dffq_1's least clock-to-Q at ff, -40 C, 0.40 ns (9-track)
in_rst=3        # rst_n: a flip-flop of the clock
in_rdata=12     # io_rdata: a flip-flop and a read multiplexer of 64 to 1
# ns before the next clock edge by which an output is valid
out_bus=10      # io_addr, io_read: a read multiplexer of 64 to 1
out_write=4     # io_wmask, io_wdata: two gates and a flip-flop
out_ack=4       # irq_ack: a gate and the flag flip-flop
rd_mux=10.04    # io_addr to io_rdata outside: six mux2_1 levels and 0.5 ns of wire
margin=2        # ns of setup slack that the last repair keeps for detailed routing
hold_margin=0.5 # ns of hold slack that it keeps
here=$(cd "$(dirname "$0")" && pwd)
rtl=$here/../../rtl
ref=$1 sram=$(cd "$2" && pwd) work=$3
mkdir -p "$work"
cd "$work"
(cd "$here" && sha256sum core_sram.v ../../rtl/*.v) > sources.sha256
cp "$sram/views/sram_256x32.lef" .
echo 'module sram_256x32(input CLK, input CEN, input GWEN, input [7:0] A, input [31:0] WEN, input [31:0] D, output [31:0] Q); endmodule' > macro.v
# The five corner pairs of DR-0001, as cell view:SRAM view. The first is used for mapping.
pairs=(ss_125C_3v00:ss_125C_2v97 ss_n40C_3v00:ss_n40C_2v97 tt_025C_3v30:tt_025C_3v30
  ff_n40C_3v60:ff_n40C_3v63 ff_125C_3v60:ff_125C_3v63)
names=()
for p in "${pairs[@]}"; do names+=("${p%%:*}"); done
for pair in mcu7t5v0:GF018hv5v_mcu_sc7 mcu9t5v0:GF018hv5v_green_sc9; do
  short=${pair%%:*} site=${pair##*:}
  lib=gf180mcu_fd_sc_$short
  cp "$ref/$lib/techlef/${lib}__nom.tlef" "$ref/$lib/lef/$lib.lef" .
  libs="define_corners ${names[*]}"
  for p in "${pairs[@]}"; do
    cell=${p%%:*} mem=${p##*:}
    cp "$ref/$lib/lib/${lib}__${cell}.lib" .
    # Add the assumed input load, and hold Q to the largest load its table covers.
    sed -e "s/direction : input;/& capacitance : $load;/" \
      -e 's/direction : output;/& max_capacitance : 0.100;/' \
      "$sram/views/liberty/sram_256x32__${mem}.lib" > "sram_256x32__${mem}.lib"
    libs+=$'\n'"read_liberty -corner $cell ${lib}__${cell}.lib"
    libs+=$'\n'"read_liberty -corner $cell sram_256x32__${mem}.lib"
  done
  map=${lib}__${names[0]}.lib
  yosys -q -p "read_verilog $rtl/*.v $here/core_sram.v; read_verilog -lib macro.v
    synth -flatten -top core_sram; dfflibmap -liberty $map
    abc -liberty $map -D 66700; setundef -zero
    hilomap -hicell ${lib}__tieh Z -locell ${lib}__tiel ZN; clean
    write_verilog -noattr $short.v" > "$short.synth.log" 2>&1
  {
    cat <<TCL
read_lef ${lib}__nom.tlef
read_lef $lib.lef
read_lef sram_256x32.lef
$libs
read_verilog $short.v
link_design core_sram
create_clock -name clk -period $period [get_ports clk]
set_clock_uncertainty $uncertainty [get_clocks clk]
set_input_delay $in_irq   -clock clk [get_ports {irq[*]}]
set_input_delay $in_rst   -clock clk [get_ports rst_n]
set_input_delay $in_rdata -clock clk [get_ports {io_rdata[*]}]
# For hold: each input is driven by a flip-flop of this clock
set_input_delay $in_early -min -clock clk [get_ports {rst_n io_rdata[*] irq[*]}]
set_output_delay $out_bus   -clock clk [get_ports {io_addr[*] io_read}]
set_output_delay $out_write -clock clk [get_ports {io_wmask[*] io_wdata[*]}]
set_output_delay $out_ack   -clock clk [get_ports {irq_ack[*]}]
# For hold: an output is kept until the clock edge
set_output_delay 0 -min -clock clk [get_ports {io_addr[*] io_read io_wmask[*] io_wdata[*] irq_ack[*]}]
# trace_valid and trace_pc are for testbenches; the chip does not have them.
set_false_path -to [get_ports {trace_valid trace_pc[*]}]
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
detailed_placement
clock_tree_synthesis -root_buf ${lib}__clkbuf_16 -buf_list {${lib}__clkbuf_2 ${lib}__clkbuf_4 ${lib}__clkbuf_8}
set_propagated_clock [get_clocks clk]
detailed_placement
estimate_parasitics -placement
repair_timing -setup
repair_timing -hold
detailed_placement
set_routing_layers -signal Metal2-Metal5 -clock Metal2-Metal5
global_route
estimate_parasitics -global_routing
repair_timing -setup -setup_margin $margin
repair_timing -hold -hold_margin $hold_margin
# Move the cells of that repair to legal sites, then route and extract again.
detailed_placement
check_placement
global_route
estimate_parasitics -global_routing
report_check_types -max_capacitance -max_slew -violators
report_clock_skew
TCL
    for c in "${names[@]}"; do
      cat <<TCL
puts "CORNER $c setup"
report_checks -corner $c -path_delay max -digits 2
puts "CORNER $c internal"
report_checks -corner $c -path_delay max -digits 2 -from [all_registers] -to [all_registers]
puts "CORNER $c hold"
report_checks -corner $c -path_delay min -digits 2
TCL
    done
    # The read loop as one path: io_rdata follows the latest io_addr by rd_mux.
    for c in "${names[@]}"; do
      cat <<TCL
set p [lindex [find_timing_paths -corner $c -path_delay max -to [get_ports {io_addr[*]}]] 0]
set addr [sta::time_sta_ui [[\$p path] arrival]]
set_input_delay [expr {\$addr + $rd_mux}] -max -clock clk [get_ports {io_rdata[*]}]
puts "LOOP $c io_addr [format %.2f \$addr]"
report_checks -corner $c -path_delay max -digits 2 -through [get_ports {io_rdata[*]}]
TCL
    done
    echo exit
  } > "$short.tcl"
  openroad -exit -no_splash "$short.tcl" > "$short.log" 2>&1
  awk -v r="$short" -v p="$period" '
    /^CORNER/ { c = $2; k = $3; next }
    /^LOOP/ { l = $2; a = $4; next }
    l != "" && / slack / { printf "%s %s: read loop, io_addr at %.2f ns, slack %.2f ns\n", r, l, a, $1; l = "" }
    c != "" && / slack / { s[c, k] = $1; if (k == "hold") printf "%s %s: setup slack %.2f ns of %.1f, register to register %.2f ns, hold slack %.2f ns\n", r, c, s[c, "setup"], p, s[c, "internal"], $1; c = "" }
  ' "$short.log"
done
