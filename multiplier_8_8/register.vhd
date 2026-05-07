library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg is
  generic (
    data_length : natural
  );
  port (
    clk     : in std_logic;
    clear_n : in std_logic;
    enable  : in std_logic;
    data    : in unsigned(DATA_LENGTH downto 0);
    output  : out unsigned(DATA_LENGTH downto 0)
  );
end reg;

architecture reg_behavior of reg is
begin
  process (clk, clear_n) is
  begin
    if not clear_n then
      output <= (others => '0');
    elsif rising_edge(clk) then
      if enable then
        output <= data;
      end if;
    end if; 
  end process;
end reg_behavior;