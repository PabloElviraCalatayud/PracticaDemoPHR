----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:35:25 AM
-- Design Name: 
-- Module Name: clk_div - Behavioral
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

entity clk_div is
  generic(
    DIV : integer := 50000
  );
  port(
    clk_in  : in  std_logic;
    rst     : in  std_logic;
    clk_out : out std_logic
  );
end entity;

architecture rtl of clk_div is
  signal cnt : integer := 0;
  signal clk_reg : std_logic := '0';
begin
  process(clk_in)
  begin
    if rising_edge(clk_in) then
      if rst = '1' then
        cnt <= 0;
        clk_reg <= '0';
      else
        if cnt = DIV then
          cnt <= 0;
          clk_reg <= not clk_reg;
        else
          cnt <= cnt + 1;
        end if;
      end if;
    end if;
  end process;

  clk_out <= clk_reg;
end architecture;