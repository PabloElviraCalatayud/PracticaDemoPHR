----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 11:57:06 AM
-- Design Name: 
-- Module Name: bubble_system - Behavioral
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

entity bubble_system is
  port(
    clk      : in  std_logic;
    rst      : in  std_logic;
    btnL     : in  std_logic;
    btnS     : in  std_logic;
    switches : in  std_logic_vector(7 downto 0);
    seg      : out std_logic_vector(6 downto 0);
    an       : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of bubble_system is

  signal q_reg  : array_t := (others => (others => '0'));
  signal q_next : array_t;

  signal we      : std_logic;
  signal idx     : integer range 0 to 3;
  signal data_ld : std_logic_vector(7 downto 0);

  signal s0, s1, prev : std_logic := '0';
  signal pulse        : std_logic := '0';

begin

  load_ctrl: entity work.load_controller
    port map(
      clk      => clk,
      rst      => rst,
      load_btn => btnL,
      switches => switches,
      we       => we,
      idx      => idx,
      data     => data_ld
    );

  bubble: entity work.bubble_step
    port map(
      d_in  => q_reg,
      d_out => q_next
    );

  display: entity work.display_driver
    port map(
      clk   => clk,
      rst   => rst,
      data0 => q_reg(0),
      data1 => q_reg(1),
      data2 => q_reg(2),
      data3 => q_reg(3),
      seg   => seg,
      an    => an
    );

  -- Edge detector para STEP (btnS)
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        s0 <= '0';
        s1 <= '0';
        prev <= '0';
        pulse <= '0';
      else
        s0 <= btnS;
        s1 <= s0;
        prev <= s1;
        pulse <= s1 and not prev;
      end if;
    end if;
  end process;

  -- Registro principal
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q_reg <= (others => (others => '0'));
      else
        if we = '1' then
          q_reg(idx) <= data_ld;
        elsif pulse = '1' then
          q_reg <= q_next;
        end if;
      end if;
    end if;
  end process;

end architecture;