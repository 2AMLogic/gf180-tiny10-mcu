#!/usr/bin/env bash
# Timing of the core in rtl/ with the program SRAM, behind row T1. Usage:
#   spec/timing-estimate/run-core.sh PDK_LIBS_REF GF180_SRAM_CHECKOUT WORK_DIR
# PDK_LIBS_REF is .../gf180mcuD/libs.ref. Needs yosys, openroad and klt on PATH.
# One netlist and one layout for each cell library, mapped at the slowest corner
# and timed at all five corner pairs, with a clock tree and global routing.
# Timing is repaired once more after global routing, on the parasitics of that
# route. README.md gives the delays allowed outside the core. The digests of every
# file it reads (sources, PDK and SRAM views) and the tool versions are written to
# WORK_DIR, and the script stops if they differ from run-core.sources.sha256 and
# run-core.tools.txt. For a run with new inputs, set RECORD_INPUTS=1 and commit the
# two files it rewrites. Each layout is also timed by `klt sta`; the reports are
# WORK_DIR/<library>.<corner>.sta.json. The digests of the liberty files that each
# layout was timed with, the patched SRAM views included, are in
# WORK_DIR/<library>.liberty.sha256.
# The port delays count from the clock as it arrives at a flip-flop of the core
# (its source latency), not from the ideal edge at the clk pin.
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
in_stall=3      # stall: a flip-flop of the clock (rtl/sleep_ctrl.v)
in_rdata=12     # io_rdata: a flip-flop and a read multiplexer of 64 to 1
# ns before the next clock edge by which an output is valid
out_bus=10      # io_addr, io_read: a read multiplexer of 64 to 1
out_write=4     # io_wmask, io_wdata: two gates and a flip-flop
out_ack=4       # irq_ack: a gate and the flag flip-flop
out_sys=4       # sleep, wdr: two gates and a flip-flop (rtl/sleep_ctrl.v, rtl/watchdog.v)
rd_mux=10.04    # io_addr to io_rdata outside: six mux2_1 levels and 0.5 ns of wire
margin=2        # ns of setup slack that the last repair keeps for detailed routing
hold_margin=0.5 # ns of hold slack that it keeps
here=$(cd "$(dirname "$0")" && pwd)
rtl=$here/../../rtl
ref=$(cd "$1" && pwd) sram=$(cd "$2" && pwd) work=$3
mkdir -p "$work"
cd "$work"
corners="ss_125C_3v00 ss_n40C_3v00 tt_025C_3v30 ff_n40C_3v60 ff_125C_3v60"
mems="ss_125C_2v97 ss_n40C_2v97 tt_025C_3v30 ff_n40C_3v63 ff_125C_3v63"
{
  (cd "$here" && sha256sum core_sram.v ../../rtl/*.v)
  for short in mcu7t5v0 mcu9t5v0; do
    lib=gf180mcu_fd_sc_$short
    files=("$lib/techlef/${lib}__nom.tlef" "$lib/lef/$lib.lef")
    for c in $corners; do files+=("$lib/lib/${lib}__$c.lib"); done
    (cd "$ref" && sha256sum "${files[@]}")
  done
  files=(views/sram_256x32.lef)
  for m in $mems; do files+=("views/liberty/sram_256x32__$m.lib"); done
  (cd "$sram" && sha256sum "${files[@]}")
} > sources.sha256
{
  yosys -V
  echo "OpenROAD $(openroad -version)"
  klt --version
} | sed 's/ *$//' > tools.txt
if [ "${RECORD_INPUTS:-0}" = 1 ]; then
  cp sources.sha256 "$here/run-core.sources.sha256"
  cp tools.txt "$here/run-core.tools.txt"
else
  diff "$here/run-core.sources.sha256" sources.sha256 || { echo "run-core: inputs differ from the recorded run" >&2; exit 1; }
  diff "$here/run-core.tools.txt" tools.txt || { echo "run-core: tools differ from the recorded run" >&2; exit 1; }
fi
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
  for p in "${pairs[@]}"; do
    sha256sum "${lib}__${p%%:*}.lib" "sram_256x32__${p##*:}.lib"
  done > "$short.liberty.sha256"
  map=${lib}__${names[0]}.lib
  yosys -q -p "read_verilog $rtl/*.v $here/core_sram.v; read_verilog -lib macro.v
    synth -flatten -top core_sram; dfflibmap -liberty $map
    abc -liberty $map -D 66700; setundef -zero
    hilomap -hicell ${lib}__tieh Z -locell ${lib}__tiel ZN; clean
    write_verilog -noattr $short.v" > "$short.synth.log" 2>&1
  # The flip-flop whose clock arrival stands for the clock of the peripherals.
  ref_ff=$(awk '$1 ~ /__dff/ && $2 ~ /^_[0-9]+_$/ { print $2; exit }' "$short.v")
  [ -n "$ref_ff" ] || { echo "run-core: no flip-flop found in $short.v" >&2; exit 1; }
  at="-clock clk -reference_pin [get_pins $ref_ff/CLK]"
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
set_input_delay $in_irq   $at [get_ports {irq[*]}]
set_input_delay $in_rst   $at [get_ports rst_n]
set_input_delay $in_rdata $at [get_ports {io_rdata[*]}]
set_input_delay $in_stall $at [get_ports stall]
set_input_delay $in_rst   $at [get_ports {nv_strobe[*] nv_data[*]}]
# For hold: each input is driven by a flip-flop of this clock
set_input_delay $in_early -min $at [get_ports {rst_n stall io_rdata[*] irq[*] nv_strobe[*] nv_data[*]}]
set_output_delay $out_bus   $at [get_ports {io_addr[*] io_read}]
set_output_delay $out_write $at [get_ports {io_wmask[*] io_wdata[*]}]
set_output_delay $out_ack   $at [get_ports {irq_ack[*]}]
set_output_delay $out_sys   $at [get_ports {sleep wdr}]
# trace_valid and trace_pc are for testbenches; the chip does not have them.
# They are given the whole period.
set_output_delay 0 $at [get_ports {trace_valid trace_pc[*]}]
# For hold: an output is kept until the clock edge
set_output_delay 0 -min $at [get_ports {io_addr[*] io_read io_wmask[*] io_wdata[*] irq_ack[*] sleep wdr trace_valid trace_pc[*]}]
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
estimate_parasitics -global_routing -spef_file $short.spef
write_def $short.def
report_check_types -max_capacitance -max_slew -violators
report_clock_skew
TCL
    for c in "${names[@]}"; do
      cat <<TCL
puts "LATENCY $c"
report_checks -corner $c -path_delay max -digits 4 -from [get_pins $ref_ff/CLK]
puts "CORNER $c setup"
report_checks -corner $c -path_delay max -digits 2
puts "CORNER $c internal"
report_checks -corner $c -path_delay max -digits 2 -from [all_registers] -to [all_registers]
puts "CORNER $c hold"
report_checks -corner $c -path_delay min -digits 2
TCL
    done
    # The read loop as one path: io_rdata follows the latest io_addr by rd_mux.
    # That arrival already holds the clock latency, so no reference pin here.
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
  # With named corners, openroad writes one SPEF for each. They hold one set of
  # parasitics (the wire RC is the same at every corner); check that, keep one.
  for c in "${names[@]}"; do
    cmp "${short}_${names[0]}.spef" "${short}_$c.spef"
  done
  cp "${short}_${names[0]}.spef" "$short.spef"
  # The same layout and constraints as a `klt sta` request, so that the setup and
  # hold figures can be read from a report and re-derived from the DEF and SPEF.
  # `klt sta` has no reference pin, so there is one request for each corner, with
  # the latency at that corner (from the log) added to the input delays and taken
  # from the output delays.
  # The read loop and the register-to-register figures are only in the log.
  for p in "${pairs[@]}"; do
  c=${p%%:*} mem=${p##*:}
  latency=$(awk -v c="$c" '$1 == "LATENCY" { on = ($2 == c) } on && /clock network delay/ { print $1; exit }' "$short.log")
  [ -n "$latency" ] || { echo "run-core: no clock latency for $c" >&2; exit 1; }
  python3 -I - "$short" "$lib" "$period" "$uncertainty" "$in_irq" "$in_early" "$in_rst" \
    "$in_rdata" "$out_bus" "$out_write" "$out_ack" "$in_stall" "$out_sys" "$c" "$mem" "$latency" <<'PY'
import json, re, sys
short, lib = sys.argv[1:3]
period, unc, irq, early, rst, rdata, bus, write, ack, stall, sys_out = map(float, sys.argv[3:14])
corner, mem, lat = sys.argv[14], sys.argv[15], float(sys.argv[16])
late_in = {"irq": irq, "rst_n": rst, "io_rdata": rdata, "stall": stall,
           "nv_strobe": rst, "nv_data": rst}
late_out = {"io_addr": bus, "io_read": bus, "io_wmask": write, "io_wdata": write, "irq_ack": ack,
            "sleep": sys_out, "wdr": sys_out,
            "trace_valid": 0, "trace_pc": 0}
pattern = re.compile(r"^\s*(input|output)\s+(?:\[(\d+):(\d+)\]\s+)?(\w+)\s*;", re.M)
inputs, outputs = {}, {}
netlist = open(short + ".v").read()
top = netlist[netlist.index("module core_sram"):].split("endmodule")[0]
for way, msb, lsb, name in pattern.findall(top):
    for port in [f"{name}[{i}]" for i in range(int(lsb), int(msb) + 1)] if msb else [name]:
        if way == "input" and name in late_in:
            inputs[port] = {"min_ns": round(early + lat, 4), "max_ns": round(late_in[name] + lat, 4)}
        elif way == "output" and name in late_out:
            outputs[port] = {"min_ns": round(-lat, 4), "max_ns": round(late_out[name] - lat, 4)}
request = {
    "schema": "klt.sta.request/1", "def": short + ".def", "spef": short + ".spef",
    "hdl_toplevel": "core_sram", "pdk": {"cell_library": lib, "corners": [corner]},
    "macros": [{"lef": "sram_256x32.lef",
                "lib": {corner: f"sram_256x32__{mem}.lib"}}],
    "constraints": {"clock_port": "clk", "clock_period_ns": period,
                    "clock_uncertainty_ns": unc, "propagated_clock": True,
                    "input_delays": inputs, "output_delays": outputs},
}
with open(f"{short}.{corner}.sta.request.json", "w") as f:
    json.dump(request, f, indent=1)
    f.write("\n")
PY
  pdk_dir=$(dirname "$ref")
  klt sta "$short.$c.sta.request.json" --pdk "$(basename "$pdk_dir")" --pdk-root "$(dirname "$pdk_dir")" \
    --format json > "$short.$c.sta.json"
  # Paths in the report are relative to the work directory.
  sed -i "s|$PWD/||g" "$short.$c.sta.json"
  done
  awk -v r="$short" -v p="$period" '
    /^CORNER/ { c = $2; k = $3; next }
    /^LOOP/ { l = $2; a = $4; next }
    l != "" && / slack / { printf "%s %s: read loop, io_addr at %.2f ns, slack %.2f ns\n", r, l, a, $1; l = "" }
    c != "" && / slack / { s[c, k] = $1; if (k == "hold") printf "%s %s: setup slack %.2f ns of %.1f, register to register %.2f ns, hold slack %.2f ns\n", r, c, s[c, "setup"], p, s[c, "internal"], $1; c = "" }
  ' "$short.log"
done
