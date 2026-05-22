-------------------------------------------------------------------
-- Name        : de0_lite.vhd
-- Author      :
-- Version     : 0.1
-- Copyright   : Departamento de Eletrônica, Florianópolis, IFSC
-- Description : Projeto base DE10-Lite
-------------------------------------------------------------------
LIBRARY ieee;
USE IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;
library probe;

entity de10_lite is
  port (
    ---------- CLOCK ----------
    ADC_CLK_10:	in std_logic;
    MAX10_CLK1_50: in std_logic;
    MAX10_CLK2_50: in std_logic;

    ----------- SDRAM ------------
    DRAM_ADDR: out std_logic_vector (12 downto 0);
    DRAM_BA: out std_logic_vector (1 downto 0);
    DRAM_CAS_N: out std_logic;
    DRAM_CKE: out std_logic;
    DRAM_CLK: out std_logic;
    DRAM_CS_N: out std_logic;
    DRAM_DQ: inout std_logic_vector(15 downto 0);
    DRAM_LDQM: out std_logic;
    DRAM_RAS_N: out std_logic;
    DRAM_UDQM: out std_logic;
    DRAM_WE_N: out std_logic;

    ----------- SEG7 ------------
    HEX0: out std_logic_vector(7 downto 0);
    HEX1: out std_logic_vector(7 downto 0);
    HEX2: out std_logic_vector(7 downto 0);
    HEX3: out std_logic_vector(7 downto 0);
    HEX4: out std_logic_vector(7 downto 0);
    HEX5: out std_logic_vector(7 downto 0);

    ----------- KEY ------------
    KEY: in std_logic_vector(1 downto 0);

    ----------- LED ------------
    LEDR: out std_logic_vector(9 downto 0);

    ----------- SW ------------
    SW: in std_logic_vector(9 downto 0);

    ----------- VGA ------------
    VGA_B: out std_logic_vector(3 downto 0);
    VGA_G: out std_logic_vector(3 downto 0);
    VGA_HS: out std_logic;
    VGA_R: out std_logic_vector(3 downto 0);
    VGA_VS: out std_logic;

    ----------- Accelerometer ------------
    GSENSOR_CS_N: out std_logic;
    GSENSOR_INT: in std_logic_vector(2 downto 1);
    GSENSOR_SCLK: out std_logic;
    GSENSOR_SDI: inout std_logic;
    GSENSOR_SDO: inout std_logic;

    ----------- Arduino ------------
    ARDUINO_IO: inout std_logic_vector(15 downto 0);
    ARDUINO_RESET_N: inout std_logic
  );
end entity;


architecture rtl of de10_lite is
  signal internal_clk: std_logic;

  signal probe_source : std_logic_vector(31 downto 0);
  signal probe_in     : std_logic_vector(31 downto 0);
begin

  timer_pwm_inst : entity work.timer_pwm
    port map(
      clk         => internal_clk,
      reset_n     => KEY(0),
      prescaler   => probe_source(24),
      auto_reload => unsigned(probe_source(23 downto 16)),
      pwm_1_pulse => unsigned(probe_source(7 downto 0)),
      pwm_2_pulse => unsigned(probe_source(15 downto 8)),
      pwm_1       => ARDUINO_IO(0),
      pwm_2       => ARDUINO_IO(1)
    );
  

  pll_altclkctrl_0_inst : entity work.pll_altclkctrl_0
    port map(
      inclk  => ADC_CLK_10,
      outclk => internal_clk
    );
  
  probe_inst : entity probe.probe
  port map(
    source => probe_source,
    probe  => probe_in
  );

end;
