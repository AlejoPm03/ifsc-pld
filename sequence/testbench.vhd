library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sequencer_testbench is
end sequencer_testbench;

architecture sequencer_testbench_behavior of sequencer_testbench is
  signal clk     : std_logic;
  signal data    : std_logic;
  signal reset_n :std_logic;
  signal output  :std_logic;
begin
  
  sequencer_inst : entity work.sequencer
    port map(
      clk     => clk,
      data    => data,
      reset_n => reset_n,
      output  => output
    );

  process is
  begin
    clk <= '0';
    wait for 10 ns;
    clk <= '1';
    wait for 10 ns;
  end process;

  process is
  begin
    reset_n <= '0';
    wait for 1 ns;
    reset_n <= '1';
    wait for 100 ms;
  end process;

  process is
  begin
    for i in 0 to 4 loop
      data <= '1';
      case i is
        when 0 =>
          wait for 20 ns;
        when 1 =>
          wait for 40 ns;
        when 2 =>
          wait for 60 ns;
        when 3 =>
          wait for 80 ns;
        when 4 =>
          wait for 100 ns;
        end case;

      data <= '0';
      wait for 20 ns;
    end loop;
  end process;
end architecture sequencer_testbench_behavior;
