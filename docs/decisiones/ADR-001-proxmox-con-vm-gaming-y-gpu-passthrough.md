# ADR · Proxmox bare-metal con una VM de gaming y la GPU en passthrough

**Estado:** Aceptada (modificada por ADR-008)

## Contexto
Un PC con Windows instalado directamente sobre el hardware se usaba para todo. Se quería un servidor que además sirviera de nube personal y laboratorio, sin renunciar al gaming.

## Decisión
Instalar **Proxmox VE** en bare-metal y crear una VM de gaming (inicialmente Bazzite) con la RTX 4070 Super en **passthrough completo**.

## Alternativas consideradas
Mantener Windows bare-metal y virtualizar encima; usar un segundo equipo para servidores.

## Consecuencias
+ Un solo equipo para todo. − El passthrough de una GeForce es frágil (ver el reset bug) y costó semanas de depuración. − La GPU no la pueden usar dos VMs a la vez.
