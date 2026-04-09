library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder is
  port (
    input    :  in unsigned(3 downto 0);
    segments : out std_logic_vector(7 downto 0)
  );
end decoder;

architecture decoder_behavior of decoder is
begin
  process (input) is
  begin
    case input is
      when x"0" => segments <= "10000001";
      when x"1" => segments <= "11111001";
      when x"2" => segments <= "10100100";
      when x"3" => segments <= "10110000";
      when x"4" => segments <= "10011001";
      when x"5" => segments <= "10110100";
      when x"6" => segments <= "10100000";
      when x"7" => segments <= "11111000";
      when x"8" => segments <= "10000000";
      when x"9" => segments <= "10010000";
      when x"a" => segments <= "10001000";
      when x"b" => segments <= "10000011";
      when x"c" => segments <= "11000110";
      when x"d" => segments <= "10100001";
      when x"e" => segments <= "10000110";
      when x"f" => segments <= "10001110";
      when others => segments <= "11111111";
    end case;
    
  end process;
end decoder_behavior;