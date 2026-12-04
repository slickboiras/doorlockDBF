library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sevsegdec is
    Port (
        data   : in  std_logic_vector (3 downto 0);
        Output : out std_logic_vector (7 downto 0)
    );
end sevsegdec;

architecture Behavioral of sevsegdec is
    signal temp : std_logic_vector (7 downto 0);
begin
    process (data)
    begin
        case data is                       -- dp g f e d c b a (active-low)
            when "0000" => temp <= "11000000";  -- 0
            when "0001" => temp <= "11111001";  -- 1
            when "0010" => temp <= "10100100";  -- 2
            when "0011" => temp <= "10110000";  -- 3
            when "0100" => temp <= "10011001";  -- 4
            when "0101" => temp <= "10010010";  -- 5
            when "0110" => temp <= "10000010";  -- 6
            when "0111" => temp <= "11111000";  -- 7
            when "1000" => temp <= "10000000";  -- 8
            when "1001" => temp <= "10010000";  -- 9
            when "1010" => temp <= "10001000";  -- A
            when "1011" => temp <= "10000011";  -- b
            when "1100" => temp <= "10100111";  -- c
            when "1101" => temp <= "10100001";  -- d
            when "1110" => temp <= "10000110";  -- E
            when "1111" => temp <= "10001110";  -- F
            when others => temp <= "11111111";  -- semua mati
        end case;
    end process;

    Output <= temp;
end Behavioral;