library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder_testbench is
end adder_testbench;

architecture adder_testbench_behavior of adder_testbench is
  constant PORT_SIZE : integer := 15;

  signal a   : unsigned(PORT_SIZE downto 0);
  signal b   : unsigned(PORT_SIZE downto 0);
  signal sum : unsigned(PORT_SIZE downto 0);
begin
  adder_inst : entity work.adder
    generic map(
    	port_size => PORT_SIZE
    )
    port map(
      data_a => a,
      data_b => b,
      sum    => sum
    );

  process
  begin
    for i in 0 to 3 loop
      a <= to_unsigned(i, a'length);
      wait for 10 ns;
    end loop;
  end process;

  process
  begin
    for i in 0 to 3 loop
      b <= to_unsigned(i, b'length);
      wait for 3 * 10 ns;
    end loop;
  end process;
end architecture adder_testbench_behavior;