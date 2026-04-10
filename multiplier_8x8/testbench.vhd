library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity multiplier_8_bit_testbench is
end multiplier_8_bit_testbench;

architecture multiplier_8_bit_testbench_behavior of multiplier_8_bit_testbench is
  constant DATA_LENGTH : natural := 15;
  
  signal data_a  : unsigned(7 downto 0);
  signal data_b  : unsigned(7 downto 0);
  signal start   : std_logic;
  signal reset_n : std_logic;
  signal clk     : std_logic;
  signal product : unsigned(DATA_LENGTH downto 0);

begin
  multiplier_8_bit_inst : entity work.multiplier_8_bit
    port map(
      data_a  => data_a,
      data_b  => data_b,
      start   => start,
      reset_n   => reset_n,
      clk     => clk,
      product => product
    );
  
  process
  begin
    data_a <= to_unsigned(100, data_a'length);
    wait for 10 ns;
    data_a <= to_unsigned(200, data_a'length);
    wait for 1 ms;
  end process;

  process
  begin
    data_b <= to_unsigned(200, data_b'length);
    wait for 10 ns;
    data_b <= to_unsigned(10, data_b'length);
    wait for 1 ms;
  end process;

  process
  begin
    clk <= '1';
    wait for 1 ns;
    clk <= '0';
    wait for 1 ns;
  end process;

  process
  begin
    reset_n <= '0';
    wait for 3 ns;
    reset_n <= '1';
    wait for 100 ms;
  end process;

  process
  begin
    start <= '1';
    wait for 10 ns;
    start <= '0';
    wait for 40 ns;
  end process;

end architecture multiplier_8_bit_testbench_behavior;
