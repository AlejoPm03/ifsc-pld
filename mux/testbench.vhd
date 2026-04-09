library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux_testbench is
end mux_testbench;

architecture mux_testbench_behavior of mux_testbench is
  constant PORT_SIZE : integer := 15;

  signal in_a               : unsigned(PORT_SIZE downto 0);
  signal in_b               : unsigned(PORT_SIZE downto 0);
  signal sel                : std_logic;
  signal output_m_select    : unsigned((PORT_SIZE) downto 0);
  signal output_m_when_else : unsigned((PORT_SIZE) downto 0);
  
begin
  mux_select_inst : entity work.mux_select
    generic map(
      port_size => PORT_SIZE
    )
    port map(
      in_a   => in_a,
      in_b   => in_b,
      sel    => sel,
      output => output_m_select
    );

  mux_when_inst : entity work.mux_when
    generic map(
      port_size => PORT_SIZE
    )
    port map(
      in_a   => in_a,
      in_b   => in_b,
      sel    => sel,
      output => output_m_when_else
    );
  
  
  process
  begin
    in_a <= to_unsigned(15, in_a'length);
    wait for 5 ns;
    in_a <= to_unsigned(25, in_a'length);
    wait for 5 ns;
  end process;

  process
  begin
    in_b <= to_unsigned(5, in_b'length);
    wait for 5 ns;
    in_b <= to_unsigned(10, in_b'length);
    wait for 5 ns;
  end process;

  process
  begin
      sel <= '0';
      wait for 20 ns;
      sel <= '1';
      wait for 20 ns;
  end process;
    
end architecture mux_testbench_behavior;
