library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ones_counter is
  port (
    word   : in unsigned(15 downto 0);
    count: out unsigned(4 downto 0)
  );
end ones_counter;

architecture ones_counter_behavior of ones_counter is
  function ones(word: unsigned(15 downto 0))
  return natural is
    variable count : natural := 0;
  begin
    for i in word'range loop
      count := count + 1;
    end loop;
  end function;
begin

  process(word)
  begin
    count <= to_unsigned(ones(word), count'length);
  end process;

end ones_counter_behavior;
