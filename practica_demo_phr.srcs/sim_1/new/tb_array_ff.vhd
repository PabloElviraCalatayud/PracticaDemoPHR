----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/16/2026 02:15:26 PM
-- Design Name: 
-- Module Name: tb_array_ff - Behavioral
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
use work.my_types.all;

entity tb_array_ff is
end entity;

architecture tb of tb_array_ff is

  signal clk   : std_logic := '0';
  signal rst   : std_logic := '0';
  signal d_in  : array_t := (others => (others => '0'));
  signal q_out : array_t;

begin

  uut: entity work.array_ff
    port map(
      clk   => clk,
      rst   => rst,
      d_in  => d_in,
      q_out => q_out
    );

  clk_process: process
  begin
    while true loop
      clk <= '0';
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
    end loop;
  end process;

  stim_proc: process
  begin

    -- 🔹 Reset síncrono correcto
    rst <= '1';
    wait until rising_edge(clk);
    rst <= '0';
    wait until rising_edge(clk);

    -- 🔹 Comprobar reset
    for i in 0 to 3 loop
      assert q_out(i) = (q_out(i)'range => '0')
        report "Error: reset no limpio posicion " & integer'image(i)
        severity error;
    end loop;

    -- 🔹 Primera carga
    d_in(0) <= "00000001";
    d_in(1) <= "00000010";
    d_in(2) <= "00000011";
    d_in(3) <= "00000100";

    wait until rising_edge(clk);
    wait until rising_edge(clk);

    -- 🔹 Verificar
    for i in 0 to 3 loop
      assert q_out(i) = d_in(i)
        report "Error: mismatch en posicion " & integer'image(i)
        severity error;
    end loop;

    -- 🔹 Segunda carga
    d_in(0) <= "11110000";
    d_in(1) <= "10101010";
    d_in(2) <= "01010101";
    d_in(3) <= "00001111";

    wait until rising_edge(clk);
    wait until rising_edge(clk);

    -- 🔹 Verificar otra vez
    for i in 0 to 3 loop
      assert q_out(i) = d_in(i)
        report "Error: segunda carga incorrecta en posicion " & integer'image(i)
        severity error;
    end loop;

    assert false
      report "Simulacion completada correctamente"
      severity note;

    wait;
  end process;

end architecture;