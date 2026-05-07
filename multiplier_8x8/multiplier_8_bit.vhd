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
    PRODUCT_STEP_PARTIAL_MULTIPLY,
    PRODUCT_STEP_ACCUMULATE,
    PRODUCT_STEP_DONE
  );

  signal product_step : product_step_t;

  /* Input register data A signals */
  signal input_data_a_register_enable : std_logic;
  signal input_data_a_register_output : unsigned(7 downto 0);

  /* Input register data B signals */
  signal input_data_b_register_enable : std_logic;
  signal input_data_b_register_output : unsigned(7 downto 0);

  /* Multiplier (4 bit) signals */
  signal multiplier_4_bit_data_a  : unsigned(3 downto 0);
  signal multiplier_4_bit_data_b  : unsigned(3 downto 0);
  signal multiplier_4_bit_product : unsigned(7 downto 0);

  /* Shifter signals */
  signal shifter_n      : unsigned(1 downto 0);
  signal shifter_output : unsigned(15 downto 0);

  /* Partial multiply and shift register signals */
  signal partial_multiplier_register_enable : std_logic;
  signal partial_multiplier_register_result : unsigned(15 downto 0);

  /* Accumulator register signals */
  signal accumulator_register_clear_n : std_logic;
  signal accumulator_register_enable  : std_logic;
  signal accumulator_register_output  : unsigned(15 downto 0);

  /* Term counter signals */
  signal term_counter_clk     : std_logic;
  signal term_counter_clear_n : std_logic;
  signal term_counter_out     : unsigned(1 downto 0);

begin

  input_data_a_register_inst : entity work.reg
    generic map(
      data_length => 7
    )
    port map(
      clk     => clk,
      clear_n => reset_n,
      enable  => input_data_a_register_enable,
      data    => data_a,
      output  => input_data_a_register_output
    );

  input_data_b_register_inst : entity work.reg
    generic map(
      data_length => 7
    )
    port map(
      clk     => clk,
      clear_n => reset_n,
      enable  => input_data_b_register_enable,
      data    => data_b,
      output  => input_data_b_register_output
    );

  /* 
   * Select between the high and low part of data_a
   * based on the term_counter most significant bit 
   */
  partial_multiplier_data_a_mux_inst : entity work.mux_select
    generic map(
      port_size => 3
    )
    port map(
      in_a   => input_data_a_register_output(3 downto 0),
      in_b   => input_data_a_register_output(7 downto 4),
      sel    => term_counter_out(1),
      output => multiplier_4_bit_data_a
    );

    /* 
     * Select between the high and low part of data_a
     * based on the term_counter less significant bit 
     */
    partial_multiplier_data_b_mux_inst : entity work.mux_select
    generic map(
      port_size => 3
    )
    port map(
      in_a   => input_data_b_register_output(3 downto 0),
      in_b   => input_data_b_register_output(7 downto 4),
      sel    => term_counter_out(0),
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

    /* Shift the 4 bit multiplier result depending on the term term_counter */
    shifter_inst : entity work.shifter
    port map(
      input   => multiplier_4_bit_product,
      n_shift => shifter_n,
      output  => shifter_output
    );

  /* Register to save partial multiplier result */
  partial_multiplier_register_result_inst : entity work.reg
    generic map(
      data_length => 15
    )
    port map(
      clk     => clk,
      clear_n => reset_n,
      enable  => partial_multiplier_register_enable,
      data    => shifter_output,
      output  => partial_multiplier_register_result
    );

  term_counter_inst : entity work.counter
    generic map(
      data_length => 1
    )
    port map(
      clk          => term_counter_clk,
      clear_n      => term_counter_clear_n,
      output_count => term_counter_out
    );

  accumulator_register_inst : entity work.reg
    generic map(
      data_length => 15
    )
    port map(
      clk     => clk,
      clear_n => accumulator_register_clear_n,
      enable  => accumulator_register_enable,
      data    => accumulator_register_output + partial_multiplier_register_result,
      output  => accumulator_register_output
    );


  process(accumulator_register_output, done) is
  begin
    if done then
    product <= accumulator_register_output;
    else 
      product <= (others => '0');
    end if;
  end process;
  
  process (clk, reset_n) is
  begin
    if not reset_n then
      product_step <= PRODUCT_STEP_START;
    elsif rising_edge(clk) then
      case product_step is
      when PRODUCT_STEP_START =>
        product_step <= PRODUCT_STEP_PARTIAL_MULTIPLY;
      when PRODUCT_STEP_PARTIAL_MULTIPLY =>
        product_step <= PRODUCT_STEP_ACCUMULATE;
      when PRODUCT_STEP_ACCUMULATE =>
        if term_counter_out = "00" then
          /* Finalize the job when the 4 terms where calculated */
          product_step <= PRODUCT_STEP_DONE;
        else
          product_step <= PRODUCT_STEP_PARTIAL_MULTIPLY;
        end if;
      when PRODUCT_STEP_DONE =>
        if start then
          product_step <= PRODUCT_STEP_START;
        end if;
      end case;
    end if;
  end process;

  /* Decide how to shift depending on the term term_counter */
  process (term_counter_out) is
  begin
    case term_counter_out is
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
    accumulator_register_clear_n <= '1';
    
    input_data_a_register_enable <= '0';
    input_data_b_register_enable <= '0';
    partial_multiplier_register_enable <= '0';
    accumulator_register_enable <= '0';

    term_counter_clk <= '0';
    term_counter_clear_n <= '1';

    case product_step is
    when PRODUCT_STEP_START =>
      /* Clear the result register */
      accumulator_register_clear_n <= '0';
      /* Clear the count term_counter */
      term_counter_clear_n <= '0';
      /* Load the data in the input registers */
      input_data_a_register_enable <= '1';
      input_data_b_register_enable <= '1';
    when PRODUCT_STEP_PARTIAL_MULTIPLY =>
      /* Perform the partial multiplication */
      partial_multiplier_register_enable <= '1';
    when PRODUCT_STEP_ACCUMULATE =>
      accumulator_register_enable <= '1';
      /* Increment the term term_counter */
      term_counter_clk <= '1';
    when PRODUCT_STEP_DONE =>
      done <= '1';
    end case;
  end process;

end multiplier_8_bit_behavior;
