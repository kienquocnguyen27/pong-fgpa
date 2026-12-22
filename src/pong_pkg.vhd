library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package pong_pkg is
    constant SCREEN_W : natural := 640;
    constant SCREEN_H : natural := 480;
    constant WALL_T : natural := 4;
    constant PADDLE_W : natural := 10;
    constant PADDLE_H : natural := 80;
    constant P1_X : natural := 24;
    constant P2_X : natural := 606;
    constant BALL_SIZE : natural := 8;
    constant PADDLE_TOP : natural := WALL_T; -- 4
    constant PADDLE_BOT : natural := SCREEN_H - WALL_T - PADDLE_H; -- 396
    constant BALL_SPEED_X : natural := 4;
    constant BALL_SPEED_Y : natural := 3;
    constant PADDLE_SPEED : natural := 6;
function overlaps(ax, ay, aw, ah, bx, by, bw, bh : integer) return boolean;
end package pong_pkg;
package body pong_pkg is
    function overlaps(ax, ay, aw, ah, bx, by, bw, bh : integer) return boolean is
    begin
        return (ax < bx + bw) and (bx < ax + aw) and (ay < by + bh) and (by < ay + ah); --overlap logic
end function overlaps;
end package body pong_pkg;