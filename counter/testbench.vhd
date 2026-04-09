library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_testbench is
end counter_testbench;

architecture counter_testbench_behavior of counter_testbench is
  constant DATA_LENGTH : natural := 15;
  
  signal clk     : std_logic;
  signal clear_n : std_logic;
  signal output_count  : unsigned(DATA_LENGTH downto 0);

begin
  counter_inst : entity work.counter
    generic map(
      data_length => DATA_LENGTH
    )
    port map(
      clk     => clk,
      clear_n => clear_n,
      output_count  => output_count
    );

  process
  begin
    clk <= '1';
    wait for 1 ns;
    clk <= '0';
    wait for 1 ns;
  end process;

  process
  begin
    clear_n <= '0';
    wait for 3 ns;
    clear_n <= '1';
    wait for 100 ms;
  end process;


end architecture counter_testbench_behavior;
