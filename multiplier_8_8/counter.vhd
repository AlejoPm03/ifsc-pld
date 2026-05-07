library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter is
  generic (
    data_length : natural
  );
  port (
    clk     : in std_logic;
    clear_n : in std_logic;
    output_count  : out unsigned(DATA_LENGTH downto 0)
  );
end counter;

architecture counter_behavior of counter is
begin
  process (clk, clear_n) is
    variable counter_value : unsigned(DATA_LENGTH downto 0);
  begin

    if not clear_n then
      counter_value := (others => '0');
    elsif rising_edge(clk) then
      counter_value := counter_value + 1;
    end if;
    output_count <= counter_value;
  end process;
end counter_behavior;