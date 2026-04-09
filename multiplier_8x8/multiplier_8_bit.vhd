library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity multiplier_8_bit is
  port (
    data_a  : in unsigned(7 downto 0);
    data_b  : in unsigned(7 downto 0);
    start   : in std_logic;
    reset_n : in std_logic;
    clk     : in std_logic;
    done    : out std_logic;
    product : out unsigned(15 downto 0)
  );
end multiplier_8_bit;

/* 
 * a * b = (a_low * b_low) + ((a_low * b_high)<<4) + ((a2_high * b1_low)<<4) + ((a2_high * b2_high)<<8)
 */

architecture multiplier_8_bit_behavior of multiplier_8_bit is
  type product_step_t is (
    PRODUCT_STEP_START,
    PRODUCT_STEP_LOAD,
    PRODUCT_STEP_MULTIPLY,
    PRODUCT_STEP_SHIFT,
    PRODUCT_STEP_ACCUMULATE,
    PRODUCT_STEP_SAVE,
    PRODUCT_STEP_DONE
  );
  signal product_step : product_step_t;

  signal multiplier_4_bit_data_a  : unsigned(3 downto 0);
  signal multiplier_4_bit_data_b  : unsigned(3 downto 0);
  signal multiplier_4_bit_product : unsigned(7 downto 0);

  signal accumulator_register_clear_n : std_logic;
  signal accumulator_register_enable  : std_logic;
  signal accumulator_register_data    : unsigned(15 downto 0);
  signal accumulator_register_output  : unsigned(15 downto 0);

  signal partial_multiplier_register_enable : std_logic;
  signal partial_multiplier_register_result : unsigned(7 downto 0);

  signal shifter_input : unsigned(7 downto 0);
  signal shifter_n     : unsigned(1 downto 0);
  signal shifter_output: unsigned(15 downto 0);

  signal shifter_result_register_enable : std_logic;
  signal shifter_result_register_output : unsigned(15 downto 0);

  signal counter_clk     : std_logic;
  signal counter_clear_n : std_logic;
  signal counter_out     : unsigned(1 downto 0);

begin

  /* 
   * Select between the high and low part of data_a
   * based on the counter most significant bit 
   */
  partial_multiplier_data_a_mux : entity work.mux_select
    generic map(
      port_size => 3
    )
    port map(
      in_a   => data_a(3 downto 0),
      in_b   => data_a(7 downto 4),
      sel    => counter_out(1),
      output => multiplier_4_bit_data_a
    );

    /* 
     * Select between the high and low part of data_a
     * based on the counter less significant bit 
     */
    partial_multiplier_data_b_mux : entity work.mux_select
    generic map(
      port_size => 3
    )
    port map(
      in_a   => data_b(3 downto 0),
      in_b   => data_b(7 downto 4),
      sel    => counter_out(0),
      output => multiplier_4_bit_data_b
    );

  multiplier_4_bit_inst : entity work.multiplier
    generic map(
      port_size => 3
    )
    port map(
      data_a  => multiplier_4_bit_data_a,
      data_b  => multiplier_4_bit_data_b,
      product => multiplier_4_bit_product
    );

  /* Register to save partial multiplier result */
  partial_multiplier_register_result_inst : entity work.reg
    generic map(
      data_length => 7
    )
    port map(
      clk     => clk,
      clear_n => reset_n,
      enable  => partial_multiplier_register_enable,
      data    => multiplier_4_bit_product,
      output  => partial_multiplier_register_result
    );

  shifter_inst : entity work.shifter
    port map(
      input   => shifter_input,
      n_shift => shifter_n,
      output  => shifter_output
    );

  shifter_result_register : entity work.reg
    generic map(
      data_length => 15
    )
    port map(
      clk     => clk,
      clear_n => reset_n,
      enable  => shifter_result_register_enable,
      data    => shifter_output,
      output  => shifter_result_register_output
    );

  counter_inst : entity work.counter
    generic map(
      data_length => 1
    )
    port map(
      clk          => counter_clk,
      clear_n      => counter_clear_n,
      output_count => counter_out
    );

  accumulator_register_inst : entity work.reg
    generic map(
      data_length => 15
    )
    port map(
      clk     => clk,
      clear_n => accumulator_register_clear_n,
      enable  => accumulator_register_enable,
      data    => accumulator_register_output + shifter_result_register_output,
      output  => accumulator_register_output
    );

  process(accumulator_register_output) is
  begin
    product <= accumulator_register_output;
  end process;
  
  process (clk, reset_n) is
  begin
    if not reset_n then
      product_step <= PRODUCT_STEP_START;
    elsif rising_edge(clk) then
      case product_step is
      when PRODUCT_STEP_START =>
        product_step <= PRODUCT_STEP_LOAD;
      when PRODUCT_STEP_LOAD =>
        product_step <= PRODUCT_STEP_MULTIPLY;
      when PRODUCT_STEP_MULTIPLY =>
        product_step <= PRODUCT_STEP_SHIFT;
      when PRODUCT_STEP_SHIFT =>
        product_step <= PRODUCT_STEP_ACCUMULATE;
      when PRODUCT_STEP_ACCUMULATE =>
        product_step <= PRODUCT_STEP_SAVE;
      when PRODUCT_STEP_SAVE =>
        if counter_out = "00" then
          /* Finalize the job when the 4 terms where calculated */
          product_step <= PRODUCT_STEP_DONE;
        else
          product_step <= PRODUCT_STEP_LOAD;
        end if;
      when PRODUCT_STEP_DONE =>
        if start then
          product_step <= PRODUCT_STEP_START;
        end if;
      end case;
    end if;
  end process;

  process (partial_multiplier_register_result, counter_out) is
  begin
    shifter_input <= partial_multiplier_register_result;
    case counter_out is
    when "00" =>
      shifter_n <= "00";
    when "01" | "10" =>
      shifter_n <= "01";
    when "11" =>
      shifter_n <= "10";
    when others =>
      shifter_n <= "00";
    end case;
  end process;

  process (product_step) is
  begin
    done <= '0';
    /* Do not clear the result register by default */
    partial_multiplier_register_enable <= '0';
    accumulator_register_clear_n <= '1';
    accumulator_register_enable <= '0';
    counter_clk <= '0';
    counter_clear_n <= '1';

    shifter_result_register_enable <= '0';

    case product_step is
    when PRODUCT_STEP_START =>
      /* Clear the result register */
      accumulator_register_clear_n <= '0';
      accumulator_register_data <= (others => '0');
      counter_clear_n <= '0';
    when PRODUCT_STEP_MULTIPLY =>
      /* Perform the partial multiplication */
      partial_multiplier_register_enable <= '1';
    when PRODUCT_STEP_SHIFT =>
      shifter_result_register_enable <= '1';
    when PRODUCT_STEP_ACCUMULATE =>
      accumulator_register_enable <= '1';
      /* Increment the term counter */
    when PRODUCT_STEP_SAVE =>
      counter_clk <= '1';
    when PRODUCT_STEP_DONE =>
      done <= '1';
    when others =>
      accumulator_register_clear_n <= '1';
    end case;

    
  end process;

end multiplier_8_bit_behavior;
