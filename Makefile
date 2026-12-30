IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
RTL := rtl/tick_gen.v rtl/seconds_counter.v rtl/minutes_counter.v rtl/hours_counter.v rtl/display_ctrl.v rtl/digital_clock_top.v
.PHONY: test wave synth clean
test:
	mkdir -p build
	$(IVERILOG) -g2012 -Wall -s tb_digital_clock_top -o build/tb_digital_clock_top $(RTL) tb/tb_digital_clock_top.v
	$(VVP) build/tb_digital_clock_top
wave: test
	$(VVP) build/tb_digital_clock_top +wave
synth:
	mkdir -p build
	$(YOSYS) -l build/yosys.log -s scripts/synth.ys
clean:
	rm -rf build obj_dir
