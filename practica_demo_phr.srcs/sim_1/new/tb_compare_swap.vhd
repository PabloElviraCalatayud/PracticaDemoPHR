----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 08:14:31 AM
-- Design Name: 
-- Module Name: tb_compare_swap - Behavioral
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

entity tb_compare_swap is
end entity;

architecture tb of tb_compare_swap is

  signal a_in, b_in : std_logic_vector(7 downto 0);
  signal a_out, b_out : std_logic_vector(7 downto 0);

begin

  uut: entity work.compare_swap
    port map(
      a_in  => a_in,
      b_in  => b_in,
      a_out => a_out,
      b_out => b_out
    );

  process
  begin

    -- Caso 1
    a_in <= x"03";
    b_in <= x"01";
    wait for 1 ns;

    assert a_out = x"01" severity error;
    assert b_out = x"03" severity error;

    -- Caso 2
    a_in <= x"02";
    b_in <= x"05";
    wait for 1 ns;

    assert a_out = x"02" severity error;
    assert b_out = x"05" severity error;

    assert false report "OK compare_swap" severity note;
    wait;

  end process;

end architecture;