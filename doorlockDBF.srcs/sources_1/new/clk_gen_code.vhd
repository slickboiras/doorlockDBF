library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clk_gen_code is
    Port (
        clk_source : in  std_logic;   -- 100 MHz dari board
        clk_out    : out std_logic    -- 1 kHz untuk ring counter
    );
end clk_gen_code;

architecture Behavioral of clk_gen_code is
    signal count : integer := 0;
    signal b     : std_logic := '0';
begin
    -- Toggle tiap 50.000 siklus -> periode 1 ms -> 1 kHz
    process(clk_source)
    begin
        if rising_edge(clk_source) then
            if count = 49999 then
                b     <= not b;
                count <= 0;
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    clk_out <= b;
end Behavioral;