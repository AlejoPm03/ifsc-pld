library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timer_pwm is
  port (
    clk         : in std_logic;
    reset_n     : in std_logic;
    prescaler   : in std_logic;
    auto_reload : in unsigned(7 downto 0);
    pwm_1_pulse : in unsigned(7 downto 0);
    pwm_2_pulse : in unsigned(7 downto 0);

    pwm_1 : out std_logic;
    pwm_2 : out std_logic
  );
end timer_pwm;

architecture timer_pwm_behavior of timer_pwm is
  signal count_enable : std_logic;
  signal counter : unsigned(7 downto 0);
begin

  /* Prescaler: two speed levels, generates the count enable */
  process (clk, reset_n) is
    variable prescaler_div : std_logic;
  begin
    if not reset_n then
      count_enable <= '0';
      prescaler_div := '0';
    elsif rising_edge(clk) then
      if prescaler = '0' then
        count_enable <= '1';
      else
        count_enable <= prescaler_div;
        prescaler_div := not prescaler_div;
      end if;
    end if;
  end process;

  /* Progressive counter, advances while count_enable is high up to auto_reload */
  process (clk, reset_n) is
  begin
    if not reset_n then
      counter <= (others => '0');
    elsif rising_edge(clk) then
      if count_enable = '1' then
        if counter >= auto_reload then
          counter <= (others => '0');
        else
          counter <= counter + 1;
        end if;
      end if;
    end if;
  end process;

  /* Comparison channel 1 */
  process (counter, pwm_1_pulse) is
  begin
    if counter < pwm_1_pulse then
      pwm_1 <= '1';
    else
      pwm_1 <= '0';
    end if;
  end process;

  /* Comparison channel 2 */
  process (counter, pwm_2_pulse) is
  begin
    if counter < pwm_2_pulse then
      pwm_2 <= '1';
    else
      pwm_2 <= '0';
    end if;
  end process;

end timer_pwm_behavior;
