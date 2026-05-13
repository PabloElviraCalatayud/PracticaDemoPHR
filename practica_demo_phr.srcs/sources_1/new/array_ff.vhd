----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/16/2026 02:00:50 PM
-- Design Name: 
-- Module Name: array_ff - Behavioral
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

entity array_ff is
  port(
    clk  : in std_logic;
    rst  : in std_logic;
    d_in : in array_t;
    q_out: out array_t
  );
end entity;

architecture rtl of array_ff is

  signal q : array_t;

begin

  gen_rows: for i in 0 to 3 generate
    gen_bits: for j in 0 to 7 generate

      ff_inst: entity work.d_ff
        port map(
          clk => clk,
          rst => rst,
          d   => d_in(i)(j),
          q   => q(i)(j)
        );

    end generate;
  end generate;

  q_out <= q;

end architecture;