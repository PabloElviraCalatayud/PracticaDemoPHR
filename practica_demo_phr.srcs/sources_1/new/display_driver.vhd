----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:43:16 AM
-- Design Name: 
-- Module Name: display_driver - Behavioral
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

entity display_driver is
  port(
    clk   : in std_logic;
    rst   : in std_logic;
    data0 : in std_logic_vector(7 downto 0);
    data1 : in std_logic_vector(7 downto 0);
    data2 : in std_logic_vector(7 downto 0);
    data3 : in std_logic_vector(7 downto 0);
    seg   : out std_logic_vector(6 downto 0);
    an    : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of display_driver is

  signal cnt : unsigned(15 downto 0) := (others => '0');
  signal sel : unsigned(1 downto 0);
  signal digit : std_logic_vector(3 downto 0);

begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cnt <= (others => '0');
      else
        cnt <= cnt + 1;
      end if;
    end if;
  end process;

  sel <= cnt(15 downto 14);

  process(sel, data0, data1, data2, data3)
  begin
    case sel is
      when "00" => digit <= data0(3 downto 0);
      when "01" => digit <= data1(3 downto 0);
      when "10" => digit <= data2(3 downto 0);
      when others => digit <= data3(3 downto 0);
    end case;
  end process;

  process(digit)
  begin
    case digit is
      when "0000" => seg <= "1000000";
      when "0001" => seg <= "1111001";
      when "0010" => seg <= "0100100";
      when "0011" => seg <= "0110000";
      when "0100" => seg <= "0011001";
      when "0101" => seg <= "0010010";
      when "0110" => seg <= "0000010";
      when "0111" => seg <= "1111000";
      when "1000" => seg <= "0000000";
      when "1001" => seg <= "0010000";
      when others => seg <= "1111111";
    end case;
  end process;

  process(sel)
  begin
    case sel is
      when "00" => an <= "1110";
      when "01" => an <= "1101";
      when "10" => an <= "1011";
      when others => an <= "0111";
    end case;
  end process;

end architecture;