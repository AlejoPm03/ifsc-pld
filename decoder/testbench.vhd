library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder_testbench is
end decoder_testbench;

architecture decoder_testbench_behavior of decoder_testbench is

  signal input     : unsigned(3 downto 0);
  signal segments  : std_logic_vector(7 downto 0);
  
begin
  decoder_inst : entity work.decoder
    port map(
      input    => input,
      segments => segments
    );

  process
  begin
    for i in 0 to 16 loop
      input <= to_unsigned(i, input'length);
      wait for 10 ns;
    end loop;
  end process;

end architecture decoder_testbench_behavior;
