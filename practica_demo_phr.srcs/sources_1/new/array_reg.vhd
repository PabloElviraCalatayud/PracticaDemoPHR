----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:56:43 AM
-- Design Name: 
-- Module Name: array_reg - Behavioral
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
use work.my_types.all;

entity array_reg is
  port(
    clk   : in std_logic;
    rst   : in std_logic;
    load  : in std_logic;
    step  : in std_logic;
    d_in  : in array_t;
    d_alg : in array_t;
    q_out : out array_t
  );
end entity;

architecture rtl of array_reg is
  signal q : array_t;
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q <= (others => (others => '0'));
      elsif load = '1' then
        q <= d_in;
      elsif step = '1' then
        q <= d_alg;
      end if;
    end if;
  end process;

  q_out <= q;

end architecture;