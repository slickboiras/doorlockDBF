library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Ring8bit_code is
    Port (
        rst, clk : in  std_logic;
        output   : out std_logic_vector (7 downto 0)
    );
end Ring8bit_code;

architecture Behavioral of Ring8bit_code is
    signal q_tmp : std_logic_vector(7 downto 0) := "11111110";
begin
    -- Satu bit '0' berputar: 11111110 -> 11111101 -> ... -> 01111111
    process(clk, rst)
    begin
        if rst = '1' then
            q_tmp <= "11111110";
        elsif rising_edge(clk) then
            q_tmp(1) <= q_tmp(0);
            q_tmp(2) <= q_tmp(1);
            q_tmp(3) <= q_tmp(2);
            q_tmp(4) <= q_tmp(3);
            q_tmp(5) <= q_tmp(4);
            q_tmp(6) <= q_tmp(5);
            q_tmp(7) <= q_tmp(6);
            q_tmp(0) <= q_tmp(7);
        end if;
    end process;

    output <= q_tmp;
end Behavioral;