library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pong_pkg.all;
entity paddle is
generic (
    SPEED : positive := PADDLE_SPEED;
    TOP_LIMIT : natural := PADDLE_TOP;
    BOTTOM_LIMIT : natural := PADDLE_BOT;
    START_Y : natural := 200 --starting position of the paddle
);
port (
    clk, rst, tick : in std_logic;
    up, down : in std_logic;
    y : out std_logic_vector(9 downto 0) --fixed at x
);
end entity paddle;
architecture rtl of paddle is
    signal pos : natural range 0 to SCREEN_H - 1 := START_Y;
begin
process(clk)
begin
    if rising_edge(clk) then
        if rst = '1' then
            pos <= START_Y;
        elsif tick = '1' then
            if up = '1' and down = '0' then
                if pos <= TOP_LIMIT + SPEED then
                    pos <= TOP_LIMIT;
                else
                    pos <= pos - SPEED;
                end if;
            elsif down = '1' and up = '0' then
                if pos + SPEED >= BOTTOM_LIMIT then
                    pos <= BOTTOM_LIMIT;
                else
                    pos <= pos + SPEED;
                end if;
            else
                pos <= pos;
            end if;
        end if;
    end if;
end process;
y <= std_logic_vector(to_unsigned(pos, 10));
end architecture rtl;