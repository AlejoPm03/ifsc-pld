library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder is
	generic (
		port_size : natural
	);
	port (
		data_a : in  unsigned(port_size downto 0);
		data_b : in  unsigned(port_size downto 0);
		sum    : out unsigned(port_size downto 0)
	);
end adder;

architecture adder_behavior of adder is
begin
	sum <= data_a + data_b;
end adder_behavior;