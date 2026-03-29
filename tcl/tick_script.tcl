proc AddWaves {} {

    ;# Add top-level testbench and DUT signals
    add wave -radix bin -position end sim:/ticks_generator_tb/clk
    add wave -radix bin -position end sim:/ticks_generator_tb/reset
    add wave -radix bin -position end sim:/ticks_generator_tb/rx_clk_reset
    add wave -radix hex -position end sim:/ticks_generator_tb/I_clk_baud_count
    add wave -radix decimal -position end sim:/ticks_generator_tb/dut/rx_clk_counter
    add wave -radix bin -position end sim:/ticks_generator_tb/rx_clk_baud_tick
}

vlib work

;# Compile DUT and testbench
vcom ../src/ticks_generator.vhd
vcom ../sim/ticks_generator_tb.vhd

;# Start simulation
vsim ticks_generator_tb

;# Add the waves
AddWaves

;# Run long enough to observe reset, countdown, and rx_clk_reset behavior
run 500 ns
