----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:37:10 AM
-- Design Name: 
-- Module Name: tb_hex_to_7seg - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_hex_to_7seg is
end entity;

architecture tb of tb_hex_to_7seg is

  signal hex : std_logic_vector(3 downto 0);
  signal seg : std_logic_vector(6 downto 0);

begin

  uut: entity work.hex_to_7seg
    port map(
      hex => hex,
      seg => seg
    );

  stim_proc: process
  begin

    for i in 0 to 15 loop
      hex <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
    end loop;

    assert false
      report "Fin simulacion hex_to_7seg"
      severity note;

    wait;
  end process;

end architecture;