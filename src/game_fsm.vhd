library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity game_fsm is
    generic (WIN_SCORE : positive := 7; SERVE_DELAY : positive := 60);
port (
    clk, rst, tick : in std_logic;
    start : in std_logic; -- 1-clock 'press' pulse from btnC
    miss_left, miss_right : in std_logic;
    serve, serve_right : out std_logic;
    score_l, score_r : out std_logic_vector(3 downto 0);
    game_over : out std_logic
);
end entity game_fsm;
architecture rtl of game_fsm is
    type state_t is (IDLE, SERVING, PLAYING, GAME_OVER);
    signal state : state_t := IDLE;
    signal sl, sr : natural range 0 to WIN_SCORE := 0;
    signal delay_cnt : natural range 0 to SERVE_DELAY := 0;
    signal s_right : std_logic := '1';
begin
process(clk)
begin
    if rising_edge(clk) then
    serve <= '0'; -- 1-clock pulse default
    if rst = '1' then
        state<=IDLE;
        sl<=0;
        sr<=0;
        delay_cnt<=0;
    else
        case state is
        when IDLE =>
            if start='1' then
                sl<=0;
                sr<=0;
                delay_cnt<=0;
                state<=SERVING;
            end if;
        when SERVING =>
            if tick='1' then
                if delay_cnt=SERVE_DELAY-1 then
                delay_cnt<=0;
                serve<='1';
                state<=PLAYING;
                else
                    delay_cnt<=delay_cnt+1;
                end if;
            end if;
        when PLAYING =>
            if miss_left ='1' then
                sr<=sr+1;
                s_right<='0';
                if sr +1 = WIN_SCORE then
                    state<= GAME_OVER;
                else 
                    delay_cnt<=0;
                    state<=SERVING;
                end if;
            elsif miss_right='1' then
                sl<=sl+1;
                s_right<='1';
                if sl +1 = WIN_SCORE then
                    state<= GAME_OVER;
                else 
                    delay_cnt<=0;
                    state<=SERVING;
                end if;
            end if;
        when GAME_OVER =>
                if start='1' then
                    sl<=0;
                    sr<=0;
                    delay_cnt<=0;
                    state<=SERVING;
                end if;
end case;
end if;
end if;
end process;
score_l <= std_logic_vector(to_unsigned(sl, 4));
score_r <= std_logic_vector(to_unsigned(sr, 4));
serve_right <= s_right;
game_over<='1' when state = GAME_OVER else '0';
end architecture rtl;