library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux_when is
  generic (
    port_size : natural
  );
  port (
    in_a   : in  unsigned(port_size downto 0);
    in_b   : in  unsigned(port_size downto 0);
    sel    : in  std_logic;
    output : out unsigned(port_size downto 0)
  );
end mux_when;

architecture mux_when_behavior of mux_when is
begin
  output <= in_a when sel = '0' else
            in_b;

end mux_when_behavior;