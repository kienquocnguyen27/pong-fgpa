library ieee;
use ieee.std_logic_1164.all;
entity frame_tick is
port (
    clk, rst : in std_logic;
    vsync : in std_logic; -- from vga_sync
    tick : out std_logic -- one clock wide, once per frame
);
end entity frame_tick;
architecture rtl of frame_tick is
    signal vsync_prev: std_logic := '1';
begin
    process(clk,rst)
    begin
        if rst = '1' then 
            tick<='0';
            vsync_prev<='1';
        elsif rising_edge(clk) then
            tick<='0';
            if vsync_prev='1' and vsync='0' then --only when vsync from 1 to 0 that tick goes to 1
            tick<='1';
            end if;
        vsync_prev <= vsync;
        end if;
end process;
end architecture rtl;