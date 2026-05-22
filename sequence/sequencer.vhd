library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sequencer is
  port (
    clk     : in std_logic;
    data    : in std_logic;
    reset_n : in std_logic;
    output  : out std_logic
  );
end sequencer;

architecture sequencer_behavior of sequencer is
  type sequence_step_t is (
    SEQUENCE_STEP_ZERO,
    SEQUENCE_STEP_ONE,
    SEQUENCE_STEP_TWO,
    SEQUENCE_STEP_THREE
  );
  signal sequence_step: sequence_step_t;
begin

  process(sequence_step) is
  begin
    if sequence_step = SEQUENCE_STEP_THREE then
      output <= '1';
    else 
      output <= '0';
    end if;
  end process;

  process(clk, data, reset_n) is
  begin
    if not reset_n then 
      sequence_step <= SEQUENCE_STEP_ZERO;
    elsif rising_edge(clk) then
      case sequence_step is
        when SEQUENCE_STEP_ZERO =>
          sequence_step <= SEQUENCE_STEP_ONE;
        when SEQUENCE_STEP_ONE =>
          sequence_step <= SEQUENCE_STEP_TWO;
        when SEQUENCE_STEP_TWO =>
          sequence_step <= SEQUENCE_STEP_THREE;
        when SEQUENCE_STEP_THREE =>
          null;
      end case;
      if not data then
        sequence_step <= SEQUENCE_STEP_ZERO;
      end if;
    end if;
  end process;

end sequencer_behavior;
