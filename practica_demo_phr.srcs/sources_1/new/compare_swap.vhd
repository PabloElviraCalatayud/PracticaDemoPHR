----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 07:46:27 AM
-- Design Name: 
-- Module Name: compare_swap - Behavioral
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

entity compare_swap is
  port(
    a_in  : in  std_logic_vector(7 downto 0);
    b_in  : in  std_logic_vector(7 downto 0);
    a_out : out std_logic_vector(7 downto 0);
    b_out : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of compare_swap is
begin
  process(a_in, b_in)
  begin
    if unsigned(a_in) > unsigned(b_in) then
      a_out <= b_in;
      b_out <= a_in;
    else
      a_out <= a_in;
      b_out <= b_in;
    end if;
  end process;
end architecture;