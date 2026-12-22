library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pong_pkg.all;
entity ball is
    generic (SPEED_X : positive := BALL_SPEED_X; SPEED_Y : positive := BALL_SPEED_Y);
port (
    clk, rst, tick : in std_logic;
    serve, serve_right : in std_logic; --serve: trigger to launch the ball; --serve right: direction
    p1_y, p2_y : in std_logic_vector(9 downto 0);
    ball_x, ball_y : out std_logic_vector(9 downto 0);
    moving : out std_logic; --check if the ball is in play
    miss_left, miss_right : out std_logic --goal sensors
);
end entity ball;
architecture rtl of ball is
    constant CENTER_X : natural := (SCREEN_W - BALL_SIZE) / 2; -- 316
    constant CENTER_Y : natural := (SCREEN_H - BALL_SIZE) / 2; -- 236
    signal bx : natural range 0 to SCREEN_W - 1 := CENTER_X;
    signal by : natural range 0 to SCREEN_H - 1 := CENTER_Y;
    signal going_right, going_down, run : boolean := false;
begin
process(clk)
    variable nx, ny : integer;
    variable p1_yi, p2_yi : integer;
begin
    if rising_edge(clk) then
        miss_left  <= '0';
        miss_right <= '0';

        if rst = '1' then
            bx  <= CENTER_X;
            by  <= CENTER_Y;
            run <= false;
        elsif serve = '1' and not run then
            run         <= true;
            going_right <= (serve_right = '1');
        elsif tick = '1' and run then
            p1_yi := to_integer(unsigned(p1_y));
            p2_yi := to_integer(unsigned(p2_y));

            if going_right then
                nx := bx + SPEED_X;
            else
                nx := bx - SPEED_X;
            end if;

            if going_down then
                ny := by + SPEED_Y;
            else
                ny := by - SPEED_Y;
            end if;

            if ny <= WALL_T then
                ny := WALL_T;
                going_down <= true;
            elsif ny >= SCREEN_H - WALL_T - BALL_SIZE then
                ny := SCREEN_H - WALL_T - BALL_SIZE;
                going_down <= false;
            end if;

            if (not going_right) and overlaps(nx, ny, BALL_SIZE, BALL_SIZE, P1_X, p1_yi, PADDLE_W, PADDLE_H) then
                going_right <= true;
                nx := P1_X + PADDLE_W;
            elsif going_right and overlaps(nx, ny, BALL_SIZE, BALL_SIZE, P2_X, p2_yi, PADDLE_W, PADDLE_H) then
                going_right <= false;
                nx := P2_X - BALL_SIZE;
            end if;

            if nx < 0 then
                miss_left <= '1';
                bx  <= CENTER_X;
                by  <= CENTER_Y;
                run <= false;
            elsif nx > SCREEN_W - BALL_SIZE then
                miss_right <= '1';
                bx  <= CENTER_X;
                by  <= CENTER_Y;
                run <= false;
            else
                bx <= nx;
                by <= ny;
            end if;
        end if;

        ball_x <= std_logic_vector(to_unsigned(bx, 10));
        ball_y <= std_logic_vector(to_unsigned(by, 10));
        moving <= '1' when run else '0';
    end if;
end process;
end architecture rtl;