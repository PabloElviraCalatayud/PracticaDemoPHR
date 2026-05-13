# Bubble Sort en FPGA (Basys3, Vivado 2025.2)

## Índice

- [Introducción](#introducción)
- [Fase 1: El flip-flop como unidad básica](#fase-1-el-flip-flop-como-unidad-básica)
- [Fase 3: Inferencia de registros](#fase-3-inferencia-de-registros)
- [Fase 4: Comparación e intercambio (núcleo del algoritmo)](#fase-4-comparación-e-intercambio-núcleo-del-algoritmo)
- [Fase 5: Descomposición del Bubble Sort en etapas](#fase-5-descomposición-del-bubble-sort-en-etapas)
- [Fase 6: Control del sistema](#fase-6-control-del-sistema)
- [Fase 7: Visualización](#fase-7-visualización)
- [Integración: bubble_system](#integración-bubble_system)
- [Constraints (XDC) y conexión física](#constraints-xdc-y-conexión-física)
- [Funcionamiento físico del sistema](#funcionamiento-físico-del-sistema)
- [Conclusión](#conclusión)
## Introducción

El objetivo de esta práctica es implementar el algoritmo clásico Bubble Sort directamente en hardware utilizando VHDL sobre una FPGA Basys3. Sin embargo, el verdadero valor del proyecto no está en ordenar cuatro números, sino en entender qué significa realmente “ejecutar un algoritmo” cuando no existe un procesador ejecutando instrucciones.

En software, escribir Bubble Sort implica definir una secuencia de pasos que se ejecutan uno tras otro. En hardware, no existe esa secuencia como tal. Lo que hacemos es describir un circuito que siempre está activo, donde todos los elementos operan en paralelo y únicamente cambian su estado cuando llega un flanco de reloj.

El recorrido de este proyecto está diseñado para forzar ese cambio de mentalidad. Se empieza desde el nivel más bajo posible, construyendo flip-flops individuales, y poco a poco se sube en nivel de abstracción hasta llegar a un sistema completo capaz de interactuar con botones, switches y displays.

El punto de partida conceptual en software sería algo así:

```c
for (int i = 0; i < n - 1; i++) {
  for (int j = 0; j < n - i - 1; j++) {
    if (arr[j] > arr[j + 1]) {
      swap(arr[j], arr[j + 1]);
    }
  }
}
```
Este código parece simple, pero está profundamente ligado a la ejecución secuencial. Todo el desarrollo en hardware consiste en desmontar esta idea y reconstruirla como un sistema concurrente.

## Fase 1: El flip-flop como unidad básica

El primer paso del desarrollo es abandonar completamente la idea de “variables” y pensar en almacenamiento físico. En hardware, almacenar un bit significa utilizar un flip-flop.

El módulo más básico del sistema es:

```vhdl
architecture rtl of d_ff is
  signal q_reg : std_logic;
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q_reg <= '0';
      else
        q_reg <= d;
      end if;
    end if;
  end process;

  q <= q_reg;
end architecture;
```
Esto es el equivalente hardware a una variable con asignación síncrona. La diferencia clave es que aquí no existe “asignar cuando quiero”, sino “actualizar en el siguiente flanco de reloj”.
En software, hacer:
```c
x = y;
```
es inmediato. En hardware, eso se traduce en “en el siguiente ciclo de reloj, el valor de y aparecerá en x”.

## Fase 3: Inferencia de registros

Después de construir manualmente el array con flip-flops, el siguiente paso natural es dejar que el sintetizador haga ese trabajo.

En `bubble_system` aparece esta idea:

```vhdl
signal q_reg  : array_t := (others => (others => '0'));
```

y más adelante:
```vhdl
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
```
Aquí ya no instanciamos flip-flops explícitamente, pero el resultado hardware es el mismo. El sintetizador infiere los registros automáticamente.

Este es un punto clave en el flujo de diseño. Se pasa de describir “cómo construir el hardware” a describir “qué comportamiento quiero”, delegando la implementación física en la herramienta.

## Fase 4: Comparación e intercambio (núcleo del algoritmo)

El corazón del Bubble Sort es el compare-swap. En hardware se implementa como lógica combinacional pura.
```vhdl
if unsigned(a_in) > unsigned(b_in) then
  a_out <= b_in;
  b_out <= a_in;
else
  a_out <= a_in;
  b_out <= b_in;
end if;
```
Esto no es una instrucción que se ejecuta, es un circuito que siempre está evaluando ambas entradas.

En software, este bloque ocurre en un instante concreto dentro de un bucle. En hardware, está ocurriendo constantemente en paralelo con todo lo demás.

## Fase 5: Descomposición del Bubble Sort en etapas

El módulo bubble_step es donde el algoritmo se transforma completamente.

```vhdl
-- Paso 1
if unsigned(d_in(0)) < unsigned(d_in(1)) then
  t0 <= d_in(1);
  t1 <= d_in(0);
else
  t0 <= d_in(0);
  t1 <= d_in(1);
end if;

-- Paso 2
if unsigned(t1) < unsigned(t2) then
  u1 <= t2;
  u2 <= t1;
else
  u1 <= t1;
  u2 <= t2;
end if;

-- Paso 3
if unsigned(u2) < unsigned(u3) then
  d_out(2) <= u3;
  d_out(3) <= u2;
else
  d_out(2) <= u2;
  d_out(3) <= u3;
end if;
```
Aquí ocurre algo fundamental en el proceso de creación. El doble bucle del software desaparece completamente. En su lugar, el algoritmo se convierte en una red de comparadores conectados en cascada.

Cada “paso” del Bubble Sort se implementa como una capa de lógica combinacional. Un único pulso de reloj avanza el sistema una iteración completa.

Esto es una reinterpretación total del algoritmo. No hay índices, no hay bucles, no hay contador de iteraciones. Todo eso se reemplaza por estructura.

## Fase 6: Control del sistema

El módulo load_controller introduce interacción con el mundo exterior:

```vhdl
if load_btn = '1' and prev = '0' then
  we <= '1';
  idx <= count;
  data <= switches;
end if;
```
Aquí se detecta un flanco de botón y se usa para cargar datos en el sistema.

Esto en software sería trivial, pero en hardware hay que preocuparse de sincronización, rebotes y detección de flancos.

El mismo concepto aparece en el detector de flancos dentro de bubble_system:

```vhdl
pulse <= s1 and not prev;
```
Esto convierte una señal sostenida en un pulso de un ciclo, que es lo que realmente necesitamos para avanzar el sistema paso a paso.

## Fase 7: Visualización

El display_driver introduce multiplexación temporal:

```vhdl
sel <= cnt(15 downto 14);
```
El sistema alterna rápidamente entre los cuatro displays, mostrando un dígito en cada instante. A nivel humano parece simultáneo, pero físicamente solo hay un display activo en cada momento.

Esto no tiene equivalente directo en software. Es un problema puramente hardware relacionado con limitaciones físicas.

## Integración: bubble_system

El módulo principal conecta todo:

```vhdl
bubble: entity work.bubble_step
  port map(
    d_in  => q_reg,
    d_out => q_next
  );

if we = '1' then
  q_reg(idx) <= data_ld;
elsif pulse = '1' then
  q_reg <= q_next;
end if;
```

Aquí se ve claramente el flujo de datos. El sistema tiene dos modos: carga de datos o ejecución del algoritmo.

En software, esto sería una función que primero recibe datos y luego ejecuta un bucle. En hardware, ambas capacidades coexisten siempre, y el control decide cuál se activa en cada ciclo.

## Constraints (XDC) y conexión física

El archivo XDC conecta el diseño lógico con el mundo real.

```vhdl
## =========================
## CLOCK (100 MHz)
## =========================
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 [get_ports clk]


## =========================
## RESET (BTNC)
## =========================
set_property PACKAGE_PIN U18 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]


## =========================
## BOTONES
## =========================
## LOAD -> BTNL
set_property PACKAGE_PIN W19 [get_ports btnL]
set_property IOSTANDARD LVCMOS33 [get_ports btnL]

## STEP -> BTNR
set_property PACKAGE_PIN T17 [get_ports btnS]
set_property IOSTANDARD LVCMOS33 [get_ports btnS]


## =========================
## SWITCHES (SW0-SW7)
## =========================
set_property PACKAGE_PIN V17 [get_ports {switches[0]}]
set_property PACKAGE_PIN V16 [get_ports {switches[1]}]
set_property PACKAGE_PIN W16 [get_ports {switches[2]}]
set_property PACKAGE_PIN W17 [get_ports {switches[3]}]
set_property PACKAGE_PIN W15 [get_ports {switches[4]}]
set_property PACKAGE_PIN V15 [get_ports {switches[5]}]
set_property PACKAGE_PIN W14 [get_ports {switches[6]}]
set_property PACKAGE_PIN W13 [get_ports {switches[7]}]

set_property IOSTANDARD LVCMOS33 [get_ports {switches[*]}]


## =========================
## DISPLAY 7 SEGMENTOS
## =========================

## SEGMENTOS (a-g) activos en bajo
set_property PACKAGE_PIN W7 [get_ports {seg[0]}]
set_property PACKAGE_PIN W6 [get_ports {seg[1]}]
set_property PACKAGE_PIN U8 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg[4]}]
set_property PACKAGE_PIN V5 [get_ports {seg[5]}]
set_property PACKAGE_PIN U7 [get_ports {seg[6]}]

set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]


## =========================
## ANODOS (activo en bajo)
## =========================
set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
```
## Funcionamiento físico del sistema

Una vez implementado en la Basys3, el sistema funciona como un pequeño ordenador especializado en ordenar cuatro números.

El usuario introduce valores usando los switches y los carga uno a uno pulsando el botón de carga. Cada pulsación almacena un valor en el array interno.

Después, cada pulsación del botón de step ejecuta una iteración del Bubble Sort. No hay bucles automáticos. El usuario controla el avance del algoritmo manualmente, lo que permite observar cómo evoluciona el estado interno.

Los valores se muestran continuamente en los displays, multiplexados a alta frecuencia.

Lo interesante es que, aunque conceptualmente estamos “ejecutando un algoritmo”, en realidad lo que tenemos es un circuito fijo que transforma datos en cada ciclo de reloj.

## Conclusión

El desarrollo completo muestra una transición muy clara desde el pensamiento software al pensamiento hardware. Se empieza construyendo bits individuales, se escala a estructuras, se delega en el sintetizador, y finalmente se diseña un sistema completo.

El Bubble Sort deja de ser un conjunto de instrucciones y se convierte en una red de operadores que actúan en paralelo.

Entender este cambio es probablemente el objetivo más importante de toda la práctica.
