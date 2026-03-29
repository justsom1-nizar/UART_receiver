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
    signal rx_state : integer := 0; -- 0: idle, 1: receiving, 2: stop bit
    signal rx_offset : integer := 0; -- Bit offset for receiving data
    signal rx_offset_counter : integer := 0; -- Counter for timing the bit sampling
    constant RX_OFFSET_START : integer := 8; -- Number of baud ticks to reach the middle of the bit
    constant RX_OFFSET_DATA : integer := 16; -- Number of baud ticks per bit
    constant RX_OFFSET_STOP : integer := 8; -- Number of baud ticks to reach the middle of the stop bit
    signal O_rxData_sig : std_logic_vector(7 downto 0) := (others => '0');
    signal parity_bit : std_logic := '0';


    signal tx_clk : std_logic := '0';
    signal tx_clk_counter : integer := 0;
    signal tx_state : integer := 0; -- 0: idle, 1: start bit, 2-9: data bits, 10: stop bit
begin

    rx_tick_gen : ticks_generator
        port map (
            clk => I_clk,
            reset => I_reset,
            rx_clk_reset => rx_clk_reset,
            I_clk_baud_count => I_clk_baud_count,
            rx_clk_baud_tick => rx_clk_baud_tick
        );

    process (I_clk, I_reset)
    begin
        if rising_edge(I_clk) then
            if tx_clk_counter = 0 then
                -- chop off LSB to get a clock
                tx_clk_counter <= to_integer(unsigned(I_clk_baud_count(15 downto 1)));
                tx_clk <= not tx_clk;
            else
                tx_clk_counter <= tx_clk_counter - 1;
            end if;
        end if;
    end process;
    process (tx_clk, I_reset)
    begin
        if rising_edge(tx_clk) then
            if I_reset = '1' then
                O_tx <= '1';
                O_txRdy <= '1';
            elsif tx_state = 0 and I_txSig = '1' then

                tx_state <= 1;
                O_txRdy <= '0';
            elsif tx_state =1  then
                O_tx <= '0';
                tx_state <= 2;
            elsif tx_state > 1 and tx_state < 10 then
                O_tx <= I_txData(7 - (tx_state - 2));
                tx_state <= tx_state + 1;
            elsif tx_state = 10 then
                O_tx <= '1';
                tx_state <= 0;
                O_txRdy <= '1';
            end if;
        end if;
    end process;

    process (I_clk, I_reset)
    begin
        if rising_edge(I_clk) then
            if rx_clk_reset = '1' then
                rx_clk_reset <= '0';
            end if;
            if I_reset = '1' then
                O_rxData_sig <= (others => '0');
                O_rxSig <= '0';
                O_rxFrameError <= '0';
                rx_clk_reset <= '0';
                rx_state <= 0;
            elsif rx_state = 0 and I_rx = '0' and I_rxCont = '1' then
                    rx_offset <= RX_OFFSET_START;
                    rx_offset_counter <= 0;
                    rx_clk_reset <= '1';
                    rx_state <= 1;
                    O_rxSig <= '0';
            end if;
        end if;
    end process;
    process (rx_clk_baud_tick)
    begin
        if rising_edge(rx_clk_baud_tick) then
            if rx_state = 1 and I_rx = '0' then
                rx_offset_counter <= rx_offset_counter + 1;
                if rx_offset_counter = RX_OFFSET_START then
                    rx_offset <= RX_OFFSET_DATA;
                    rx_state <= 2;
                    rx_offset_counter <= 0;
                end if;
            elsif rx_state >= 2 and rx_state < 10 then
                rx_offset_counter <= rx_offset_counter + 1;
                if rx_offset = RX_OFFSET_DATA then
                    O_rxData_sig(rx_state-2) <= I_rx;
                    parity_bit <= parity_bit xor I_rx;
                    rx_state <= rx_state + 1;
                    if rx_state = 9 then
                        rx_offset <= RX_OFFSET_STOP;
                        rx_offset_counter <= 0;
                    end if;
                end if;
            end if;
            elsif rx_state = 10 then
                rx_offset_counter <= rx_offset_counter + 1;
                if rx_offset_counter = RX_OFFSET_STOP then
                    rx_state <= 0;
                    O_rxData <= O_rxData_sig;
                    O_rxSig <= '1';
                    if I_rx = '1'  then
                        O_rxFrameError <= '0';
                    else
                        O_rxFrameError <= '1';
                    end if;
                end if;
                rx_state <= 0;
            end if;    
    end process;

end architecture rtl;
