library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_vga_sync is
end entity tb_vga_sync;

architecture sim of tb_vga_sync is
    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal pix_en   : std_logic := '0';
    signal hsync    : std_logic;
    signal vsync    : std_logic;
    signal video_on : std_logic;
    signal x, y     : std_logic_vector(9 downto 0);

    signal div_cnt  : natural range 0 to 3 := 0;
begin
    -- 100 MHz Basys 3 clock
    clk <= not clk after 5 ns;

    -- 25 MHz pixel enable (1 cycle high every 4 clk cycles)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                div_cnt <= 0;
                pix_en  <= '0';
            elsif div_cnt = 3 then
                div_cnt <= 0;
                pix_en  <= '1';
            else
                div_cnt <= div_cnt + 1;
                pix_en  <= '0';
            end if;
        end if;
    end process;

    uut: entity work.vga_sync
        port map (
            clk      => clk,
            rst      => rst,
            pix_en   => pix_en,
            hsync    => hsync,
            vsync    => vsync,
            video_on => video_on,
            x        => x,
            y        => y
        );

    stim: process
    begin
        rst <= '1';
        wait for 40 ns;
        rst <= '0';

        -- Run ~2 horizontal lines (2 * 800 * 4 * 10 ns = 64 us)
        wait for 64 us;
        assert false report "Simulation finished" severity failure;
    end process;
end architecture sim;