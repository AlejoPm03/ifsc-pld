library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shifter is
  port (
    input   : in unsigned(7 downto 0);
    n_shift : in unsigned(1 downto 0);
    output : out unsigned(15 downto 0)
  );
end shifter;

architecture shifter_behavior of shifter is
begin
  process (input, n_shift) is
  begin
    output <= (others => '0');
    if n_shift = "01" then
      output(11 downto 4) <= input;
    elsif n_shift = "10" then
      output(15 downto 8) <= input;
    else 
      output(7 downto 0) <= input;
    end if;
  end process;
end shifter_behavior;