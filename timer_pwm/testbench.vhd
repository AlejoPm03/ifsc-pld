library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timer_pwm_testbench is
end timer_pwm_testbench;

architecture timer_pwm_testbench_behavior of timer_pwm_testbench is
  signal clk         : std_logic := '0';
  signal reset_n     : std_logic := '0';
  signal prescaler   : std_logic := '0';
  signal auto_reload : unsigned(15 downto 0) := to_unsigned(20, 16);
  signal pwm_1_pulse : unsigned(15 downto 0) := (others => '0');
  signal pwm_2_pulse : unsigned(15 downto 0) := (others => '0');

  signal pwm_1 : std_logic;
  signal pwm_2 : std_logic;
begin
  timer_pwm_inst : entity work.timer_pwm
    port map(
      clk         => clk,
      reset_n     => reset_n,
      prescaler   => prescaler,
      auto_reload => auto_reload,
      pwm_1_pulse => pwm_1_pulse,
      pwm_2_pulse => pwm_2_pulse,
      pwm_1       => pwm_1,
      pwm_2       => pwm_2
    );

  process
  begin
    clk <= '1';
    wait for 10 ns;
    clk <= '0';
    wait for 10 ns;
  end process;

  process
  begin
    reset_n <= '0';
    wait for 30 ns;
    reset_n <= '1';
    wait;
  end process;

  process
  begin
    pwm_1_pulse <= to_unsigned(5, pwm_1_pulse'length);
    pwm_2_pulse <= to_unsigned(15, pwm_2_pulse'length);
    wait for 1300 ns;
    pwm_1_pulse <= to_unsigned(10, pwm_1_pulse'length);
    pwm_2_pulse <= to_unsigned(10, pwm_2_pulse'length);
    wait for 1300 ns;
    pwm_1_pulse <= to_unsigned(18, pwm_1_pulse'length);
    pwm_2_pulse <= to_unsigned(3, pwm_2_pulse'length);
    wait;
  end process;

end architecture timer_pwm_testbench_behavior;
