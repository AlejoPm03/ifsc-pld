library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux_select is
	generic (
		port_size : natural
	);
	port (
		in_a   : in  unsigned(port_size downto 0);
		in_b   : in  unsigned(port_size downto 0);
		sel    : in  std_logic;
		output : out unsigned(port_size downto 0)
	);
end mux_select;

architecture mux_select_behavior of mux_select is
begin
	with sel select
		output <=
			in_a when '0',
			in_b when others;
end mux_select_behavior;