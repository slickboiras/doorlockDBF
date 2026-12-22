library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Kunci is
    port(
        clk         : in  std_logic;
        CekTombol   : in  std_logic;
        Digit       : in  std_logic_vector(15 downto 0);
        PassBener   : out std_logic;
        PassSalah   : out std_logic;
        TombolDalam : in  std_logic;
        Simpan      : in  std_logic;                     -- nyimpen 4 digit pertamadadsadada
        -- sevseg
        rst         : in  std_logic;                     
        seg         : out std_logic_vector(7 downto 0);  -- dp g f e d c b a (active-low)
        AN          : out std_logic_vector(7 downto 0)   -- anoda (active-low)
    );
end Kunci;

architecture Behavioral of Kunci is

    component clk_gen_code
        port (
            clk_source : in  std_logic;
            clk_out    : out std_logic);
    end component;

    component Ring8bit_code
        port (
            rst, clk : in  std_logic;
            output   : out std_logic_vector (7 downto 0));
    end component;

    component sevsegdec
        port (
            data   : in  std_logic_vector (3 downto 0);
            Output : out std_logic_vector (7 downto 0));
    end component;

    --Password 8 digit (BCD): 1328 1328 
    constant PASSWORD : std_logic_vector(31 downto 0) := x"13281328";

    signal simpanan : std_logic_vector(15 downto 0) := (others => '0'); 
    signal sama  : std_logic;
    signal salah : std_logic;
    signal aktif : std_logic := '0';
    signal count : integer := 0;

    -- Sinyal display
    signal Keluaran_ClkSource : std_logic;
    signal Keluaran_Ring8bit  : std_logic_vector (7 downto 0);
    signal data_digit         : std_logic_vector (3 downto 0);
    signal seg_angka          : std_logic_vector (7 downto 0);
    signal seg_huruf          : std_logic_vector (7 downto 0);

begin
   
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' or (aktif = '1' and count = 499999999) then
                simpanan <= (others => '0');
            elsif Simpan = '1' then
                simpanan <= Digit;
            end if;
        end if;
    end process;

       -- Password: 
    sama <= '1' when (simpanan & Digit) = PASSWORD else '0';
    
    -- Timer 5 detik 
    process(clk)
    begin
        if rising_edge(clk) then
            if (CekTombol = '1' and sama = '1') or (TombolDalam = '1') then
                count <= 0;
                aktif <= '1';
            elsif aktif = '1' then
                if count = 499999999 then
                    aktif <= '0';           -- Mati setelah 5 detik
                else
                    count <= count + 1;
                end if;
            end if;
        end if;
    end process;

    -- PassSalah nyala saat CekTombol ditekan DAN password salah
    salah     <= CekTombol and (not sama);
    PassBener <= aktif;
    PassSalah <= salah;

    -- displayyyyyyy
    -- AN7..AN4 = 4 digit tersimpan, AN3..AN0 = 4 digit di switch
    comp1: clk_gen_code  port map (clk, Keluaran_ClkSource);
    comp2: Ring8bit_code port map (rst, Keluaran_ClkSource, Keluaran_Ring8bit);

    -- MUX angka: pilih 4 bit sesuai digit yang sedang aktif
    process (Keluaran_Ring8bit, Digit, simpanan)                   
    begin
        case Keluaran_Ring8bit is
            when "11111110" => data_digit <= Digit(3 downto 0);      -- AN0
            when "11111101" => data_digit <= Digit(7 downto 4);      -- AN1
            when "11111011" => data_digit <= Digit(11 downto 8);     -- AN2
            when "11110111" => data_digit <= Digit(15 downto 12);    -- AN3
            when "11101111" => data_digit <= simpanan(3 downto 0);   -- AN4 
            when "11011111" => data_digit <= simpanan(7 downto 4);   -- AN5 
            when "10111111" => data_digit <= simpanan(11 downto 8);  -- AN6 
            when "01111111" => data_digit <= simpanan(15 downto 12); -- AN7 
            when others     => data_digit <= "0000";
        end case;
    end process;

    comp3: sevsegdec port map (data_digit, seg_angka);

    -- Huruf: "bEnAr" kalau aktif, "SALAH" kalau salah 
    process (Keluaran_Ring8bit, aktif)
    begin
        case Keluaran_Ring8bit is
            when "01111111" => if aktif = '1' then seg_huruf <= "10000011";    -- b
                                              else seg_huruf <= "10010010"; end if; -- S
            when "10111111" => if aktif = '1' then seg_huruf <= "10000110";    -- E
                                              else seg_huruf <= "10001000"; end if; -- A
            when "11011111" => if aktif = '1' then seg_huruf <= "10101011";    -- n
                                              else seg_huruf <= "11000111"; end if; -- L
            when "11101111" => seg_huruf <= "10001000";                          -- A
            when "11110111" => if aktif = '1' then seg_huruf <= "10101111";    -- r
                                              else seg_huruf <= "10001001"; end if; -- H
            when others     => seg_huruf <= "11111111";                          
        end case;
    end process;

    -- Output: huruf kalau benar/salah, angka kalau normal
    seg <= seg_huruf when (aktif = '1' or salah = '1') else seg_angka;
    AN  <= Keluaran_Ring8bit;                                          -- ke-8 digit dipakai

end Behavioral;