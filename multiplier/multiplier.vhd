library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity multiplier is
	generic (
		port_size : natural
	);
	port (
		data_a  : in  unsigned(port_size downto 0);
		data_b  : in  unsigned(port_size downto 0);
		product : out unsigned((port_size * 2) + 1 downto 0)
	);
end multiplier;

architecture multiplier_behavior of multiplier is
begin
	product <= data_a * data_b;
end multiplier_behavior;