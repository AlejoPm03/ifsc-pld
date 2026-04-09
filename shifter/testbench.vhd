library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shifter_testbench is
end shifter_testbench;

architecture shifter_testbench_behavior of shifter_testbench is

  signal input   : unsigned(7 downto 0);
  signal n_shift : unsigned(1 downto 0);
  signal output  : unsigned(15 downto 0);
  
begin
  shifter_inst : entity work.shifter
    port map(
      input   => input,
      n_shift => n_shift,
      output  => output
    );
  
  process
  begin
    input <= "01010101";
    wait for 10 ns;
    input <= "10101010";
    wait for 10 ns;
  end process;

  process
  begin
    for i in 0 to 3 loop
      n_shift <= to_unsigned(i, n_shift'length);
      wait for 20 ns;
    end loop;
  end process;
    
end architecture shifter_testbench_behavior;
