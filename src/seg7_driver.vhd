library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seg7_driver is
    generic (
        DIVIDE : positive := 100_000 -- 1 ms per digit at 100 MHz
    );
    port (
        clk, rst : in  std_logic;
        digit3   : in  std_logic_vector(3 downto 0); -- left score (score_l)
        digit2   : in  std_logic_vector(3 downto 0); -- blank ("1111")
        digit1   : in  std_logic_vector(3 downto 0); -- blank ("1111")
        digit0   : in  std_logic_vector(3 downto 0); -- right score (score_r)
        seg      : out std_logic_vector(6 downto 0); -- active-low segments a..g
        an       : out std_logic_vector(3 downto 0)  -- active-low digit enables
    );
end entity seg7_driver;

architecture rtl of seg7_driver is
    signal cnt     : natural range 0 to DIVIDE - 1 := 0;
    signal sel     : natural range 0 to 3 := 0;
    signal hex_val : std_logic_vector(3 downto 0) := (others => '0');
    function hex_to_seg7(h : std_logic_vector(3 downto 0)) return std_logic_vector is
    begin
        case h is
            when x"0"    => return "1000000";
            when x"1"    => return "1111001";
            when x"2"    => return "0100100";
            when x"3"    => return "0110000";
            when x"4"    => return "0011001";
            when x"5"    => return "0010010";
            when x"6"    => return "0000010";
            when x"7"    => return "1111000";
            when x"8"    => return "0000000";
            when x"9"    => return "0010000";
            when x"A"    => return "0001000";
            when x"B"    => return "0000011";
            when x"C"    => return "1000110";
            when x"D"    => return "0100001";
            when x"E"    => return "0000110";
            when others  => return "1111111"; 
        end case;
    end function;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                cnt <= 0;
                sel <= 0;
            elsif cnt = DIVIDE - 1 then
                cnt <= 0;
                if sel = 3 then
                    sel <= 0;
                else
                    sel <= sel + 1;
                end if;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;
    process(sel, digit3, digit2, digit1, digit0)
    begin
        an <= "1111";
        case sel is
            when 0 =>
                an(0)   <= '0';
                hex_val <= digit0;
            when 1 =>
                an(1)   <= '0';
                hex_val <= digit1;
            when 2 =>
                an(2)   <= '0';
                hex_val <= digit2;
            when others =>
                an(3)   <= '0';
                hex_val <= digit3;
        end case;
    end process;
    seg <= hex_to_seg7(hex_val);
end architecture rtl;