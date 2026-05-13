----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/18/2026 07:51:32 AM
-- Design Name: 
-- Module Name: bubble_step - Behavioral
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

entity bubble_step is
  port(
    d_in  : in  array_t;
    d_out : out array_t
  );
end entity;

architecture rtl of bubble_step is

  signal t0, t1, t2, t3 : std_logic_vector(7 downto 0);
  signal u0, u1, u2, u3 : std_logic_vector(7 downto 0);

begin

  -- Paso 1: (0,1)
  process(d_in)
  begin
    if unsigned(d_in(0)) < unsigned(d_in(1)) then
      t0 <= d_in(1);
      t1 <= d_in(0);
    else
      t0 <= d_in(0);
      t1 <= d_in(1);
    end if;

    t2 <= d_in(2);
    t3 <= d_in(3);
  end process;

  -- Paso 2: (1,2)
  process(t0, t1, t2, t3)
  begin
    u0 <= t0;

    if unsigned(t1) < unsigned(t2) then
      u1 <= t2;
      u2 <= t1;
    else
      u1 <= t1;
      u2 <= t2;
    end if;

    u3 <= t3;
  end process;

  -- Paso 3: (2,3)
  process(u0, u1, u2, u3)
  begin
    d_out(0) <= u0;
    d_out(1) <= u1;

    if unsigned(u2) < unsigned(u3) then
      d_out(2) <= u3;
      d_out(3) <= u2;
    else
      d_out(2) <= u2;
      d_out(3) <= u3;
    end if;
  end process;

end architecture;