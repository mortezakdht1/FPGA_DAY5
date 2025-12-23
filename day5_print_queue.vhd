library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity day5_print_queue is
    port (
        clk      : in  std_logic;
        reset_n  : in  std_logic;
        start    : in  std_logic;
        done     : out std_logic;
        sum_out  : out unsigned(31 downto 0)
    );
end entity;

architecture rtl of day5_print_queue is

    type rule_t is record
        x : integer;
        y : integer;
    end record;

    constant NUM_RULES : integer := 21;
    type rule_arr_t is array(0 to NUM_RULES-1) of rule_t;

    constant RULES : rule_arr_t := (
        (47,53),
        (97,13),
        (97,61),
        (97,47),
        (75,29),
        (61,13),
        (75,53),
        (29,13),
        (97,29),
        (53,29),
        (61,53),
        (97,53),
        (61,29),
        (47,13),
        (75,47),
        (97,75),
        (47,61),
        (75,61),
        (47,29),
        (75,13),
        (53,13)
    );

    constant NUM_UPDATES : integer := 6;
    constant MAX_LEN     : integer := 5;

    type len_arr_t is array(0 to NUM_UPDATES-1) of integer range 0 to MAX_LEN;
    constant UPD_LEN : len_arr_t := (5,5,3,5,3,5);

    type upd_arr_t is array(0 to NUM_UPDATES-1, 0 to MAX_LEN-1) of integer;
    constant UPD_PAGES : upd_arr_t := (
        (75,47,61,53,29),
        (97,61,53,29,13),
        (75,29,13,0,0),
        (75,97,47,61,53),
        (61,13,29,0,0),
        (97,13,75,29,47)
    );

    type state_t is (IDLE, INIT_UPD, SCAN_PAGES, NEXT_RULE, FINISH_UPD, NEXT_UPD, DONE_ST);
    signal state : state_t := IDLE;

    signal upd_idx  : integer range 0 to NUM_UPDATES := 0;
    signal rule_idx : integer range 0 to NUM_RULES := 0;
    signal scan_idx : integer range 0 to MAX_LEN := 0;

    signal pos_x : integer range -1 to MAX_LEN-1 := -1;
    signal pos_y : integer range -1 to MAX_LEN-1 := -1;

    signal valid_update : std_logic := '1';
    signal acc_sum      : unsigned(31 downto 0) := (others => '0');

    function get_page(u : integer; i : integer) return integer is
    begin
        return UPD_PAGES(u,i);
    end function;

    function get_len(u : integer) return integer is
    begin
        return UPD_LEN(u);
    end function;

begin

    process(clk, reset_n)
        variable L    : integer;
        variable mid  : integer;
        variable page : integer;
        variable xval : integer;
        variable yval : integer;
    begin
        if reset_n = '0' then
            state        <= IDLE;
            done         <= '0';
            upd_idx      <= 0;
            rule_idx     <= 0;
            scan_idx     <= 0;
            pos_x        <= -1;
            pos_y        <= -1;
            valid_update <= '1';
            acc_sum      <= (others => '0');

        elsif rising_edge(clk) then
            case state is

                when IDLE =>
                    done <= '0';
                    if start = '1' then
                        upd_idx <= 0;
                        acc_sum <= (others => '0');
                        state   <= INIT_UPD;
                    end if;

                when INIT_UPD =>
                    valid_update <= '1';
                    rule_idx     <= 0;
                    pos_x        <= -1;
                    pos_y        <= -1;
                    scan_idx     <= 0;
                    state        <= SCAN_PAGES;

                when SCAN_PAGES =>
                    L := get_len(upd_idx);
                    xval := RULES(rule_idx).x;
                    yval := RULES(rule_idx).y;

                    if scan_idx < L then
                        page := get_page(upd_idx, scan_idx);
                        if (page = xval) and (pos_x = -1) then
                            pos_x <= scan_idx;
                        end if;
                        if (page = yval) and (pos_y = -1) then
                            pos_y <= scan_idx;
                        end if;
                        scan_idx <= scan_idx + 1;
                    else
                        state <= NEXT_RULE;
                    end if;

                when NEXT_RULE =>
                    if (pos_x /= -1) and (pos_y /= -1) then
                        if pos_x > pos_y then
                            valid_update <= '0';
                        end if;
                    end if;

                    if rule_idx = NUM_RULES-1 then
                        state <= FINISH_UPD;
                    else
                        rule_idx <= rule_idx + 1;
                        pos_x    <= -1;
                        pos_y    <= -1;
                        scan_idx <= 0;
                        state    <= SCAN_PAGES;
                    end if;

                when FINISH_UPD =>
                    if valid_update = '1' then
                        L := get_len(upd_idx);
                        mid := get_page(upd_idx, L/2);
                        acc_sum <= acc_sum + to_unsigned(mid, 32);
                    end if;
                    state <= NEXT_UPD;

                when NEXT_UPD =>
                    if upd_idx = NUM_UPDATES-1 then
                        state <= DONE_ST;
                    else
                        upd_idx <= upd_idx + 1;
                        state   <= INIT_UPD;
                    end if;

                when DONE_ST =>
                    done  <= '1';
                    state <= DONE_ST;

            end case;
        end if;
    end process;

    sum_out <= acc_sum;

end architecture;
