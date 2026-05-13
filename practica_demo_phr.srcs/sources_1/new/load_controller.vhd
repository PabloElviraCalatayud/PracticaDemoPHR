----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 01:41:47 PM
-- Design Name: 
-- Module Name: load_controller - Behavioral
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

entity load_controller is
  port(
    clk      : in std_logic;
    rst      : in std_logic;
    load_btn : in std_logic;
    switches : in std_logic_vector(7 downto 0);
    we       : out std_logic;
    idx      : out integer range 0 to 3;
    data     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of load_controller is

  signal count : integer range 0 to 3 := 0;
  signal prev  : std_logic := '0';

begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count <= 0;
        prev <= '0';
        we <= '0';
      else
        prev <= load_btn;
        we <= '0';

        if load_btn = '1' and prev = '0' then
          we <= '1';
          idx <= count;
          data <= switches;

          if count = 3 then
            count <= 0;
          else
            count <= count + 1;
          end if;
        end if;
      end if;
    end if;
  end process;

end architecture;