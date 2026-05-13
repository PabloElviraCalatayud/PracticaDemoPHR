----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:36:35 AM
-- Design Name: 
-- Module Name: tb_clk_div - Behavioral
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

entity tb_clk_div is
end entity;

architecture tb of tb_clk_div is

  signal clk_in  : std_logic := '0';
  signal rst     : std_logic := '0';
  signal clk_out : std_logic;

  constant clk_period : time := 10 ns;

begin

  uut: entity work.clk_div
    port map(
      clk_in  => clk_in,
      rst     => rst,
      clk_out => clk_out
    );

  clk_process: process
  begin
    while true loop
      clk_in <= '0';
      wait for clk_period / 2;
      clk_in <= '1';
      wait for clk_period / 2;
    end loop;
  end process;

  stim_proc: process
  begin
    rst <= '1';
    wait for 20 ns;
    rst <= '0';

    wait for 2 ms;

    assert false
      report "Fin simulacion clk_div"
      severity note;

    wait;
  end process;

end architecture;