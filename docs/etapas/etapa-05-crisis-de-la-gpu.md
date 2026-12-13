# Etapa 5 · La crisis de la GPU (julio 2026)

Tras unos dos meses estables, Bazzite empezó a congelarse. Esta etapa duró semanas y tuvo **tres causas independientes apiladas**. Cada una tiene su informe de incidente.

## Síntomas, tal como aparecieron
- La RTX encendía (ventiladores girando) y se detenía en algún punto del arranque de la VM.
- A veces el LED de VGA de la placa quedaba encendido.
- Llegar a la pantalla de login y que luego el sistema respondiera solo medio segundo cada minuto.
- Modo de emergencia de systemd tras apagados y encendidos repetidos de la VM.
- Al forzar el apagado de la VM, **los ventiladores de la GPU volvían a girar con normalidad**: la tarjeta física no estaba dañada.

## Mapa de hipótesis

| # | Hipótesis | Prueba | Resultado |
|---|---|---|---|
| 1 | Ahorro de energía D3cold de la GPU | `vfio-pci disable_idle_d3=1` | No era la causa |
| 2 | Direccionamiento de 64 bits | Activar Above 4G Decoding | No era la causa |
| 3 | La actualización del kernel del 9-may | Arranque con el kernel anterior (6.17.2-1) | Mismo comportamiento: descartado |
| 4 | El sistema operativo del guest | Análisis del log: el fallo ocurre antes de que cargue ningún driver del guest | Descartado por análisis |
| 5 | Drivers del host compitiendo con VFIO | `dmesg -w` del **arranque del host** | **Causa 1:** `nouveau` y `NovaCore` sin blacklist → [INC-04](../incidentes/INC-04-gpu-episodio-1-nouveau-novacore.md) |
| 6 | El registro de interrupciones de la GPU corrupto tras un reset incompleto | `rombar=0` | **Causa 2 (parcial):** el crash de QEMU desaparece → [INC-05](../incidentes/INC-05-gpu-episodio-2-reset-y-xid79.md) |
| 7 | Conexión física de la tarjeta (Xid 79) | Reasentar la GPU y revisar conectores | No resolvió |
| 8 | Un dispositivo USB en loop de reset | `journalctl` del **host** | **Causa 3 (final):** → [INC-06](../incidentes/INC-06-gpu-episodio-3-usb-reset-loop.md) |

## Por qué fue tan difícil
- Cada arreglo parcial parecía «no funcionar del todo» porque había otras causas activas.
- Los logs del guest mostraban solo el **síntoma final** (`NVRM`, `Xid`); la causa estaba en el host.
- Las pruebas anteriores quedaron **contaminadas** por el dongle USB, que probablemente ya fallaba.
- Un corte de energía completo «arreglaba» el sistema y eso confundió el diagnóstico sobre el reset.

## Resultado
Con tres cambios acumulados (blacklist de drivers, `rombar=0`, USB por vendor:product ID), el sistema se mantuvo estable durante días. Una última variante apareció el 24 de octubre ([entrada USB duplicada](../incidentes/INC-06-gpu-episodio-3-usb-reset-loop.md#variante-del-24-de-octubre-usb-duplicado)).

## Side-notes
- [VFIO, FLR y el reset bug de las GeForce](../notas-tecnicas.md#iommu-y-vfio)
- [Xid 79](../notas-tecnicas.md#xid-79)
- [ROM BAR](../notas-tecnicas.md#rom-bar)
