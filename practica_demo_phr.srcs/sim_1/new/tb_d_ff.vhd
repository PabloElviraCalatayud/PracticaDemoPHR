----------------------------------------------------------------------------------
-- Company: UPM-ETSISI-CAMPUS SUR
-- Engineer: Pablo Elvira Calatayud
-- 
-- Create Date: 04/16/2026 01:45:18 PM
-- Design Name: 
-- Module Name: tb_d_ff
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

entity tb_d_ff is
end entity;

architecture tb of tb_d_ff is

  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal d   : std_logic := '0';
  signal q   : std_logic;

  constant clk_period : time := 10 ns;

begin

  uut: entity work.d_ff
    port map(
      clk => clk,
      rst => rst,
      d   => d,
      q   => q
    );

  clk_process: process
  begin
    while true loop
      clk <= '0';
      wait for clk_period / 2;
      clk <= '1';
      wait for clk_period / 2;
    end loop;
  end process;

  stim_proc: process
  begin
    rst <= '1';
    wait for clk_period;
    rst <= '0';

    wait for clk_period;
    assert q = '0'
      report "Error: reset no puso Q a 0"
      severity error;

    d <= '1';
    wait for clk_period;
    assert q = '1'
      report "Error: Q no siguio a D (1)"
      severity error;

    d <= '0';
    wait for clk_period;
    assert q = '0'
      report "Error: Q no siguio a D (0)"
      severity error;

    d <= '1';
    wait for clk_period;
    assert q = '1'
      report "Error: Q no siguio a D (1) segunda vez"
      severity error;

    wait for clk_period;

    assert false
      report "Simulacion finalizada correctamente"
      severity note;

    wait;
  end process;

end architecture;