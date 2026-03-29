library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ticks_generator is
    port (
        clk : in std_logic;
        reset : in std_logic;
        rx_clk_reset : in std_logic;
        I_clk_baud_count : in std_logic_vector(15 downto 0);
        rx_clk_baud_tick : out std_logic
    );
end entity ticks_generator;

architecture rtl of ticks_generator is
    signal rx_clk_counter : integer := 0;
begin

    process(clk, reset)
    begin
        if reset = '1' then
            rx_clk_counter <= 0;
            rx_clk_baud_tick <= '0';
        elsif rising_edge(clk) then
            if rx_clk_counter = 0 then
                -- x16 sampled, so use the upper 12 bits as the reload value.
                rx_clk_counter <= to_integer(unsigned(I_clk_baud_count(15 downto 4)));
                rx_clk_baud_tick <= '1';
            else
                if rx_clk_reset = '1' then
                    rx_clk_counter <= to_integer(unsigned(I_clk_baud_count(15 downto 4)));
                else
                    rx_clk_counter <= rx_clk_counter - 1;
                end if;
                rx_clk_baud_tick <= '0';
            end if;
        end if;
    end process;

end architecture rtl;
