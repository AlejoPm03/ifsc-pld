library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity password is
  port (
    clk     : in std_logic;
    digit   : in unsigned(4 downto 0);
    reset_n : in std_logic;
    enter   : in std_logic;

    error          : out std_logic;
    access_granted : out std_logic;
    tries_left     : out unsigned(2 downto 0)
  );
end password;

architecture password_behavior of password is

  subtype digit_t is unsigned(4 downto 0);
  type digits_t is array (0 to 3) of digit_t;

  constant PASSWORD_KEY : digits_t := (
    to_unsigned(1, digit_t'length),
    to_unsigned(2, digit_t'length),
    to_unsigned(3, digit_t'length),
    to_unsigned(4, digit_t'length)
  );
  
  type password_state_t is (
    PASSWORD_STATE_WAIT_DIGIT_1,
    PASSWORD_STATE_WAIT_DIGIT_2,
    PASSWORD_STATE_WAIT_DIGIT_3,
    PASSWORD_STATE_WAIT_DIGIT_4,
    PASSWORD_STATE_CHECK_PASSWORD,
    PASSWORD_STATE_ACCESS_OK,
    PASSWORD_STATE_ACCESS_DENIED
  );

  signal password_value: digits_t;
  signal password_state: password_state_t;
  signal password_tries: unsigned(2 downto 0);
begin

  process (password_tries) is
  begin
    tries_left <= password_tries;
  end process;

  process (clk, reset_n) is
    variable enter_prev: std_logic;
  begin
    if not reset_n then
      password_state <= PASSWORD_STATE_WAIT_DIGIT_1;
      password_tries <= to_unsigned(3, tries_left'length);
      error <= '0';
      access_granted <= '0';
    elsif rising_edge(clk) then
      case password_state is
        when PASSWORD_STATE_WAIT_DIGIT_1 =>
          password_value(0) <= digit;
          if not enter then
            enter_prev := '1';
          end if;
          if enter and enter_prev then
            password_state <= PASSWORD_STATE_WAIT_DIGIT_2;
            enter_prev := '0';
          end if;
        when PASSWORD_STATE_WAIT_DIGIT_2 =>
          password_value(1) <= digit;
          if not enter then
            enter_prev := '1';
          end if;
          if enter and enter_prev then
            password_state <= PASSWORD_STATE_WAIT_DIGIT_3;
            enter_prev := '0';
          end if;
        when PASSWORD_STATE_WAIT_DIGIT_3 =>
          password_value(2) <= digit;
          if not enter then
            enter_prev := '1';
          end if;
          if enter and enter_prev then
            password_state <= PASSWORD_STATE_WAIT_DIGIT_4;
            enter_prev := '0';
          end if;
        when PASSWORD_STATE_WAIT_DIGIT_4 =>
          password_value(3) <= digit;
          if not enter then
            enter_prev := '1';
          end if;
          if enter and enter_prev then
            password_state <= PASSWORD_STATE_CHECK_PASSWORD;
            enter_prev := '0';
          end if;
        when PASSWORD_STATE_CHECK_PASSWORD =>
          if password_value = PASSWORD_KEY then 
            password_state <= PASSWORD_STATE_ACCESS_OK;
            password_tries <= (others => '0');
          else
            if password_tries <= 1 then
              password_state <= PASSWORD_STATE_ACCESS_DENIED;
            else 
              password_state <= PASSWORD_STATE_WAIT_DIGIT_1;
            end if;
            password_tries <= password_tries - 1;
          end if;
        when PASSWORD_STATE_ACCESS_OK =>
          access_granted <= '1';
        when PASSWORD_STATE_ACCESS_DENIED =>
          error <= '1';
          null;
      end case;
    end if;
  end process;

end password_behavior;
