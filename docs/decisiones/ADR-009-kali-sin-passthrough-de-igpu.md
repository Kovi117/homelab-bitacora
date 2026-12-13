# ADR · Kali sin passthrough de la iGPU

**Estado:** Aceptada

## Contexto
Se evaluó dar la iGPU Vega a una VM de Kali para tener entorno gráfico.

## Decisión
Kali **sin passthrough**, con display virtual y acceso por red.

## Alternativas consideradas
Pasar la iGPU (necesita cambios de BIOS, el host pierde su consola local y Cezanne tiene reset bug sin solución confirmada).

## Consecuencias
+ Sin riesgos ni cambios de BIOS. − Sin aceleración gráfica real en Kali; se puede reabrir tras estabilizar Windows y Ollama.
