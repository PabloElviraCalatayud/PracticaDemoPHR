----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 12:02:05 PM
-- Design Name: 
-- Module Name: tb_bubble_system - Behavioral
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

entity tb_bubble_system is
end entity;

architecture tb of tb_bubble_system is

  signal clk      : std_logic := '0';
  signal rst      : std_logic := '1';
  signal btnL     : std_logic := '0';
  signal btnS     : std_logic := '0';
  signal switches : std_logic_vector(7 downto 0) := (others => '0');

  signal seg : std_logic_vector(6 downto 0);
  signal an  : std_logic_vector(3 downto 0);

  signal debug_out : array_t;

  constant clk_period : time := 10 ns;

begin

  clk_process: process
  begin
    while true loop
      clk <= '0';
      wait for clk_period/2;
      clk <= '1';
      wait for clk_period/2;
    end loop;
  end process;

  uut: entity work.bubble_system
    port map(
      clk       => clk,
      rst       => rst,
      btnL      => btnL,
      btnS      => btnS,
      switches  => switches,
      seg       => seg,
      an        => an,
      debug_out => debug_out
    );

  stim_proc: process
  begin
    wait for 20 ns;
    rst <= '0';

    switches <= std_logic_vector(to_unsigned(5,8));
    btnL <= '1'; wait for clk_period; btnL <= '0';
    wait for 20 ns;

    switches <= std_logic_vector(to_unsigned(2,8));
    btnL <= '1'; wait for clk_period; btnL <= '0';
    wait for 20 ns;

    switches <= std_logic_vector(to_unsigned(9,8));
    btnL <= '1'; wait for clk_period; btnL <= '0';
    wait for 20 ns;

    switches <= std_logic_vector(to_unsigned(1,8));
    btnL <= '1'; wait for clk_period; btnL <= '0';

    wait for 40 ns;

    assert debug_out(0) = std_logic_vector(to_unsigned(5,8)) severity error;
    assert debug_out(1) = std_logic_vector(to_unsigned(2,8)) severity error;
    assert debug_out(2) = std_logic_vector(to_unsigned(9,8)) severity error;
    assert debug_out(3) = std_logic_vector(to_unsigned(1,8)) severity error;

    btnS <= '1'; wait for clk_period; btnS <= '0';
    wait for 20 ns;

    assert debug_out(3) = std_logic_vector(to_unsigned(9,8)) severity error;

    btnS <= '1'; wait for clk_period; btnS <= '0';
    wait for 20 ns;

    assert unsigned(debug_out(2)) <= unsigned(debug_out(3)) severity error;

    btnS <= '1'; wait for clk_period; btnS <= '0';
    wait for 20 ns;

    assert unsigned(debug_out(0)) <= unsigned(debug_out(1)) severity error;
    assert unsigned(debug_out(1)) <= unsigned(debug_out(2)) severity error;
    assert unsigned(debug_out(2)) <= unsigned(debug_out(3)) severity error;

    report "SIM OK" severity note;

    wait;
  end process;

end architecture;