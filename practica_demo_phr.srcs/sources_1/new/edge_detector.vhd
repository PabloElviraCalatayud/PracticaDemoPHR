----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:55:32 AM
-- Design Name: 
-- Module Name: edge_detector - Behavioral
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

entity edge_detector is
  port(
    clk   : in  std_logic;
    rst   : in  std_logic;
    btn   : in  std_logic;
    pulse : out std_logic
  );
end entity;

architecture rtl of edge_detector is
  signal btn_sync_0, btn_sync_1 : std_logic := '0';
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        btn_sync_0 <= '0';
        btn_sync_1 <= '0';
      else
        btn_sync_0 <= btn;
        btn_sync_1 <= btn_sync_0;
      end if;
    end if;
  end process;

  pulse <= btn_sync_0 and not btn_sync_1;

end architecture;