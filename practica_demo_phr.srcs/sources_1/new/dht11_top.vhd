library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity dht11_pro is
  Port (
    clk    : in  STD_LOGIC; -- 100 MHz
    sw     : in  STD_LOGIC_VECTOR(0 downto 0);
    dht_io : inout STD_LOGIC;
    seg    : out STD_LOGIC_VECTOR(6 downto 0);
    an     : out STD_LOGIC_VECTOR(3 downto 0)
  );
end dht11_pro;

architecture Behavioral of dht11_pro is

  type state_type is (
    IDLE, START_LOW, START_RELEASE,
    WAIT_RESP_LOW, WAIT_RESP_HIGH,
    WAIT_BIT_START, MEASURE_HIGH,
    STORE_BIT, DONE, WAIT_NEXT
  );

  signal state : state_type := IDLE;

  signal cnt : integer := 0;
  signal us_cnt : integer := 0;

  signal bit_cnt : integer := 0;
  signal data : STD_LOGIC_VECTOR(39 downto 0) := (others => '0');

  signal humidity, temperature : STD_LOGIC_VECTOR(7 downto 0);
  signal checksum_ok : STD_LOGIC := '0';

  signal dht_out : STD_LOGIC := '1';
  signal dht_dir : STD_LOGIC := '0';

  signal refresh_cnt : unsigned(15 downto 0) := (others => '0');
  signal digit_sel : unsigned(1 downto 0);

  signal digit : STD_LOGIC_VECTOR(3 downto 0);
  signal value : integer := 0;

begin

  dht_io <= dht_out when dht_dir = '1' else 'Z';

  -- FSM DHT11
  process(clk)
  begin
    if rising_edge(clk) then

      case state is

        when IDLE =>
          dht_dir <= '1';
          dht_out <= '0';
          cnt <= 0;
          state <= START_LOW;

        when START_LOW =>
          if cnt < 2_000_000 then
            cnt <= cnt + 1;
          else
            cnt <= 0;
            dht_out <= '1';
            state <= START_RELEASE;
          end if;

        when START_RELEASE =>
          if cnt < 3000 then
            cnt <= cnt + 1;
          else
            cnt <= 0;
            dht_dir <= '0';
            state <= WAIT_RESP_LOW;
          end if;

        when WAIT_RESP_LOW =>
          if dht_io = '0' then
            state <= WAIT_RESP_HIGH;
          end if;

        when WAIT_RESP_HIGH =>
          if dht_io = '1' then
            state <= WAIT_BIT_START;
            bit_cnt <= 0;
          end if;

        when WAIT_BIT_START =>
          if dht_io = '0' then
            state <= MEASURE_HIGH;
            us_cnt <= 0;
          end if;

        when MEASURE_HIGH =>
          if dht_io = '1' then
            us_cnt <= us_cnt + 1;
          else
            state <= STORE_BIT;
          end if;

        when STORE_BIT =>
          if us_cnt > 4000 then
            data(39 - bit_cnt) <= '1';
          else
            data(39 - bit_cnt) <= '0';
          end if;

          bit_cnt <= bit_cnt + 1;

          if bit_cnt = 39 then
            state <= DONE;
          else
            state <= WAIT_BIT_START;
          end if;

        when DONE =>
          humidity    <= data(39 downto 32);
          temperature <= data(23 downto 16);

          if (unsigned(data(39 downto 32)) +
              unsigned(data(31 downto 24)) +
              unsigned(data(23 downto 16)) +
              unsigned(data(15 downto 8))) = unsigned(data(7 downto 0)) then
            checksum_ok <= '1';
          else
            checksum_ok <= '0';
          end if;

          cnt <= 0;
          state <= WAIT_NEXT;

        when WAIT_NEXT =>
          if cnt < 100_000_000 then -- 1 segundo
            cnt <= cnt + 1;
          else
            state <= IDLE;
          end if;

      end case;

    end if;
  end process;

  -- Selección valor
  process(sw, humidity, temperature)
  begin
    if sw(0) = '0' then
      value <= to_integer(unsigned(temperature));
    else
      value <= to_integer(unsigned(humidity));
    end if;
  end process;

  -- Multiplexado
  process(clk)
  begin
    if rising_edge(clk) then
      refresh_cnt <= refresh_cnt + 1;
    end if;
  end process;

  digit_sel <= refresh_cnt(15 downto 14);

  process(digit_sel, value, sw)
  begin
    case digit_sel is

      when "00" =>
        digit <= std_logic_vector(to_unsigned(value mod 10, 4));
        an <= "1110";

      when "01" =>
        digit <= std_logic_vector(to_unsigned((value / 10) mod 10, 4));
        an <= "1101";

      when "10" =>
        if sw(0) = '0' then digit <= "1110"; -- t
        else digit <= "1010"; -- H
        end if;
        an <= "1011";

      when others =>
        if sw(0) = '0' then digit <= "1111"; -- E
        else digit <= "1101"; -- U
        end if;
        an <= "0111";

    end case;
  end process;

  -- Decoder 7 segmentos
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

      when "1010" => seg <= "0001001"; -- H
      when "1101" => seg <= "1000110"; -- U
      when "1110" => seg <= "0000111"; -- t
      when "1111" => seg <= "0000110"; -- E

      when others => seg <= "1111111";
    end case;
  end process;

end Behavioral;