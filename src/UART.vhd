library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART is
    port (
        I_clk : in std_logic;
        I_reset : in std_logic;
        I_clk_baud_count : in std_logic_vector(15 downto 0);

        I_txData : in std_logic_vector(7 downto 0);
        I_txSig : in std_logic;
        O_txRdy : out std_logic;
        O_tx : out std_logic;

        I_rx : in std_logic;
        I_rxCont : in std_logic;
        O_rxData : out std_logic_vector(7 downto 0);
        O_rxSig : out std_logic;
        O_rxFrameError : out std_logic
    );
end entity UART;

architecture rtl of UART is
    component ticks_generator is
        port (
            clk : in std_logic;
            reset : in std_logic;
            rx_clk_reset : in std_logic;
            I_clk_baud_count : in std_logic_vector(15 downto 0);
            rx_clk_baud_tick : out std_logic
        );
    end component;

    signal rx_clk_reset : std_logic := '0';
    signal rx_clk_baud_tick : std_logic;
begin

    rx_tick_gen : ticks_generator
        port map (
            clk => I_clk,
            reset => I_reset,
            rx_clk_reset => rx_clk_reset,
            I_clk_baud_count => I_clk_baud_count,
            rx_clk_baud_tick => rx_clk_baud_tick
        );

end architecture rtl;
