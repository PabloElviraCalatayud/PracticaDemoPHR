----------------------------------------------------------------------------------
-- Company: UPM-ETSISI-CAMPUS SUR
-- Engineer: Pablo Elvira Calatayud
-- 
-- Create Date: 04/16/2026 01:43:21 PM
-- Design Name: 
-- Module Name: d_ff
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

entity d_ff is
  port(
    clk   : in std_logic;
    rst   : in std_logic;
    d     : in std_logic;
    q     : out std_logic
  );
end entity;

architecture rtl of d_ff is
  signal q_reg : std_logic;
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q_reg <= '0';
      else
        q_reg <= d;
      end if;
    end if;
  end process;

  q <= q_reg;
end architecture;