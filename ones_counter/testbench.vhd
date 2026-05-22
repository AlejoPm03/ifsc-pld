library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity password_testbench is
end password_testbench;

architecture password_testbench_behavior of password_testbench is
  type attempt_t is array (0 to 3) of natural;
  type attempts_t is array (0 to 3) of attempt_t;

  constant ATTEMPT_OK : attempt_t := (1, 2, 3, 4);

  constant ATTEMPTS_FAIL : attempts_t := (
    (1, 3, 3, 4),
    (1, 2, 4, 4),
    (1, 2, 3, 1),
    (2, 2, 3, 4)
  );
  
  
  signal clk     : std_logic := '0';
  signal digit   : unsigned(4 downto 0) := (others => '0');
  signal reset_n : std_logic := '0';
  signal enter   : std_logic := '0';

  signal error          : std_logic;
  signal access_granted : std_logic;
  signal tries_left     : unsigned(2 downto 0);
begin
  
  password_inst : entity work.password
    port map(
      clk            => clk,
      digit          => digit,
      reset_n        => reset_n,
      enter          => enter,
      error          => error,
      access_granted => access_granted,
      tries_left     => tries_left
    );
  
  process is
  begin
    clk <= '1';
    wait for 10 ns;
    clk <= '0';
    wait for 10 ns;
  end process;

  process is
  begin
    reset_n <= '0';
    wait for 1 ns;
    reset_n <= '1';
    wait for 260 ns;
    reset_n <= '0';
    wait for 25 ns;
    reset_n <= '1';
    wait;
  end process;

  process is
  begin

    enter <= '0';
    digit <= (others => '0');
    wait until reset_n = '1';

    for i in ATTEMPT_OK'range loop
      wait until falling_edge(clk);
      enter <= '0';
      digit <= to_unsigned(ATTEMPT_OK(i), digit'length);
      wait until falling_edge(clk);
      enter <= '1';
    end loop;

    wait until falling_edge(clk);
    enter <= '0';
    wait until falling_edge(clk);
    enter <= '1';
    wait until falling_edge(clk);
    enter <= '0';

    wait for 20 ns;
    wait until reset_n = '0';
    wait until reset_n = '1';
    wait until falling_edge(clk);

    for attempt_index in ATTEMPTS_FAIL'range loop
      for digit_index in ATTEMPTS_FAIL(attempt_index)'range loop
        wait until falling_edge(clk);
        enter <= '0';
        digit <= to_unsigned(ATTEMPTS_FAIL(attempt_index)(digit_index), digit'length);
        wait until falling_edge(clk);
        enter <= '1';
      end loop;
    end loop;

    wait until falling_edge(clk);
    enter <= '0';
    wait until falling_edge(clk);
    enter <= '1';
    wait until falling_edge(clk);
    enter <= '0';

    wait;
  end process;
end architecture password_testbench_behavior;
