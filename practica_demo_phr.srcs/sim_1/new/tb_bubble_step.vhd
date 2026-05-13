----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 07:52:24 AM
-- Design Name: 
-- Module Name: tb_bubble_step - Behavioral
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
use work.my_types.all;

entity tb_bubble_step is
end entity;

architecture tb of tb_bubble_step is

  signal d_in  : array_t;
  signal q_out : array_t;

begin

  uut: entity work.bubble_step
    port map(
      d_in  => d_in,
      q_out => q_out
    );

  process
  begin

    -- [3,1,4,2] → [1,3,2,4]
    d_in(0) <= x"03";
    d_in(1) <= x"01";
    d_in(2) <= x"04";
    d_in(3) <= x"02";

    wait for 1 ns;

    assert q_out(0) = x"01" severity error;
    assert q_out(1) = x"03" severity error;
    assert q_out(2) = x"02" severity error;
    assert q_out(3) = x"04" severity error;

    assert false report "OK bubble_step" severity note;
    wait;

  end process;

end architecture;