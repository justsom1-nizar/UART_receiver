library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ticks_generator_tb is
end entity ticks_generator_tb;

architecture tb of ticks_generator_tb is
    constant CLK_PERIOD : time := 10 ns;
    constant BAUD_COUNT : std_logic_vector(15 downto 0) := x"00F0"; -- 240, gives 15 after shift
    
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal rx_clk_reset : std_logic := '0';
    signal I_clk_baud_count : std_logic_vector(15 downto 0) := BAUD_COUNT;
    signal rx_clk_baud_tick : std_logic;
    
begin
    dut : entity work.ticks_generator
        port map (
            clk => clk,
            reset => reset,
            rx_clk_reset => rx_clk_reset,
            I_clk_baud_count => I_clk_baud_count,
            rx_clk_baud_tick => rx_clk_baud_tick
        );
    
    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;
    
    -- Testbench process
    process
    begin
        -- Test 1: Reset
        reset <= '1';
        wait for CLK_PERIOD;
        reset <= '0';
        wait for CLK_PERIOD;
        
        -- Test 2: Normal countdown and tick generation
        wait for CLK_PERIOD * 20;
        
        -- Test 3: rx_clk_reset during count
        rx_clk_reset <= '1';
        wait for CLK_PERIOD;
        rx_clk_reset <= '0';
        wait for CLK_PERIOD * 20;
        
        wait;
    end process;

end architecture tb;