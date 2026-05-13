----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:44:07 AM
-- Design Name: 
-- Module Name: tb_display_driver - Behavioral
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

entity tb_display_driver is
end entity;

architecture tb of tb_display_driver is

  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal seg : std_logic_vector(6 downto 0);
  signal an  : std_logic_vector(3 downto 0);

  signal data0 : std_logic_vector(7 downto 0) := x"3A";
  signal data1 : std_logic_vector(7 downto 0) := x"F1";

  constant clk_period : time := 10 ns;

begin

  uut: entity work.display_driver
    port map(
      clk   => clk,
      rst   => rst,
      data0 => data0,
      data1 => data1,
      seg   => seg,
      an    => an
    );

  clk_process: process
  begin
    while true loop
      clk <= '0';
      wait for clk_period/2;
      clk <= '1';
      wait for clk_period/2;
    end loop;
  end process;

  stim_proc: process
  begin
    rst <= '1';
    wait for 50 ns;
    rst <= '0';

    wait for 5 ms;

    assert false
      report "Fin simulacion display_driver"
      severity note;

    wait;
  end process;

end architecture;