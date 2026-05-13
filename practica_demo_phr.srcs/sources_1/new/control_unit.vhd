----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:56:06 AM
-- Design Name: 
-- Module Name: control_unit - Behavioral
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

entity control_unit is
  port(
    clk       : in  std_logic;
    rst       : in  std_logic;
    btn_step  : in  std_logic;
    btn_load  : in  std_logic;
    load      : out std_logic;
    step      : out std_logic
  );
end entity;

architecture rtl of control_unit is
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        load <= '0';
        step <= '0';
      else
        load <= btn_load;
        step <= btn_step;
      end if;
    end if;
  end process;

end architecture;