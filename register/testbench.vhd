library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg_testbench is
end reg_testbench;

architecture reg_testbench_behavior of reg_testbench is
  constant DATA_LENGTH : natural := 15;
  
  signal clk     : std_logic;
  signal clear_n : std_logic;
  signal enable  : std_logic;
  signal data    : unsigned(DATA_LENGTH downto 0);
  signal output  : unsigned(DATA_LENGTH downto 0);

begin
  reg_inst : entity work.reg
    generic map(
      data_length => DATA_LENGTH
    )
    port map(
      clk     => clk,
      clear_n => clear_n,
      enable  => enable,
      data    => data,
      output  => output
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

  process is
  begin
    enable <= '0';
    wait for 6 ns;
    enable <= '1';
    wait for 100 ms;
  end process;

  process is
  begin
    for i in 0 to 10 loop
      data <= to_unsigned(1 + 1, data'length);
      wait for 1.5 ns;
    end loop;
  end process;

end architecture reg_testbench_behavior;
