library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vga_sync is
    generic (
        H_VISIBLE : positive := 640; H_FP : positive := 16;
        H_SYNC : positive := 96; H_BP : positive := 48;
        V_VISIBLE : positive := 480; V_FP : positive := 10;
        V_SYNC : positive := 2; V_BP : positive := 33
);
    port (
        clk, rst, pix_en : in std_logic;
        hsync, vsync : out std_logic;
        video_on : out std_logic;
        x, y : out std_logic_vector(9 downto 0)
);
end entity vga_sync;
    architecture rtl of vga_sync is
        constant H_TOTAL: positive := H_VISIBLE + H_FP + H_SYNC + H_BP;  --total pixels for Horizontal and Vertical 
        constant V_TOTAL: positive := V_VISIBLE + V_FP + V_SYNC + V_BP;
        constant H_SYNC_START : positive := H_VISIBLE + H_FP; --where hsync pulse turn on and off
        constant H_SYNC_END : positive := H_SYNC_START + H_SYNC;
        constant V_SYNC_START : positive := V_VISIBLE + V_FP;
        constant V_SYNC_END : positive := V_SYNC_START + V_SYNC;
        signal h_cnt: natural range 0 to H_TOTAL -1 :=0;
        signal v_cnt: natural range 0 to V_TOTAL -1 :=0;
begin
process(clk)
    begin
        if rising_edge(clk) then
        if rst = '1' then 
            h_cnt <=0;
            v_cnt <=0;
            hsync <='1';
            vsync <='1';
            video_on <='0';
            x <= (others => '0');
            y <= (others => '0');
        elsif pix_en ='1' then
            if h_cnt = H_TOTAL - 1 then 
                h_cnt <=0;
                if v_cnt = V_TOTAL -1 then
                    v_cnt <=0;
                else 
                    v_cnt <= v_cnt +1;
                end if;
            else h_cnt <= h_cnt+1;
            end if;
        if h_cnt >= H_SYNC_START and h_cnt < H_SYNC_END then 
            hsync <= '0';
        else  
            hsync <='1';
        end if;
        if v_cnt >= V_SYNC_START and v_cnt < V_SYNC_END then
        vsync <= '0';
        else 
        vsync <='1';
        end if;
        if h_cnt < H_VISIBLE and v_cnt < V_VISIBLE then 
        video_on <= '1';
        else 
        video_on <='0';
        end if;
        x <= std_logic_vector(to_unsigned(h_cnt, 10));
        y <= std_logic_vector(to_unsigned(v_cnt, 10));
end if;
end if;
end process;
end architecture rtl;