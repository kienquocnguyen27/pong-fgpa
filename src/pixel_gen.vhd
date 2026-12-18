library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pixel_gen is
port (
    video_on         : in  std_logic;
    x, y             : in  std_logic_vector(9 downto 0);
    p1_y, p2_y       : in  std_logic_vector(9 downto 0); -- player 1 and player 2 top-left paddle
    ball_x, ball_y   : in  std_logic_vector(9 downto 0);
    red, green, blue : out std_logic_vector(3 downto 0)
);
end entity pixel_gen;

architecture rtl of pixel_gen is
    signal xi, yi           : natural range 0 to 1023 := 0;
    signal p1_yi, p2_yi     : natural range 0 to 1023 := 0;
    signal ball_xi, ball_yi : natural range 0 to 1023 := 0;
    signal is_ball, is_p1, is_p2, is_wall, is_center : boolean := false; -- is the current pixel inside the object?
begin
    xi      <= to_integer(unsigned(x));
    yi      <= to_integer(unsigned(y));
    p1_yi   <= to_integer(unsigned(p1_y));
    p2_yi   <= to_integer(unsigned(p2_y));
    ball_xi <= to_integer(unsigned(ball_x));
    ball_yi <= to_integer(unsigned(ball_y));

    is_ball   <= (xi >= ball_xi and xi < ball_xi + 8) and (yi >= ball_yi and yi < ball_yi + 8);
    is_p1     <= (xi >= 24 and xi < 34) and (yi >= p1_yi and yi < p1_yi + 80); -- 80 = height, 34 - 24 = 10 width
    is_p2     <= (xi >= 606 and xi < 616) and (yi >= p2_yi and yi < p2_yi + 80);
    is_wall   <= (yi < 4) or (yi >= 476);
    is_center <= (xi >= 319 and xi < 321) and (y(3) = '1');

    process (all)
    begin
        if video_on = '0' then
            red   <= x"0";
            green <= x"0";
            blue  <= x"0";
        elsif is_ball then -- yellow
            red   <= x"F";
            green <= x"F";
            blue  <= x"0";
        elsif is_p1 then -- cyan
            red   <= x"0";
            green <= x"F";
            blue  <= x"F";
        elsif is_p2 then -- magenta
            red   <= x"F";
            green <= x"0";
            blue  <= x"F";
        elsif is_wall then -- white
            red   <= x"F";
            green <= x"F";
            blue  <= x"F";
        elsif is_center then -- grey
            red   <= x"8";
            green <= x"8";
            blue  <= x"8";
        else -- black
            red   <= x"0";
            green <= x"0";
            blue  <= x"0";
        end if;
    end process;
end architecture rtl;