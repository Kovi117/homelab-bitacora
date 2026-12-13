# INC-06 · Episodio 3: el dongle USB en loop de reset

**Etapa:** [5](../etapas/etapa-05-crisis-de-la-gpu.md) · **Fechas:** 17-18 de julio de 2026 (y una variante el 24 de octubre) · **Estado:** resuelto

## Hallazgo
Al analizar el journal **del host** (no del guest) apareció esta línea, repetida una y otra vez:
```
usb 1-3: reset full-speed USB device number 3 using xhci_hcd
```
- **776 veces** entre el **17-jul 19:46** y el **18-jul 15:19** (unas 20 horas, a través de varios reinicios).
- Un reset cada 1-3 segundos, sin pausa.
- En el mismo journal, miles de errores `kvm: libusb_release_interface: -99 [OTHER]` ([log 03](../../evidence/03-host-usb-reset-loop.txt)).

El dispositivo era el receptor de un teclado/ratón inalámbrico, **pasado a la VM por puerto físico** (`usb1: host=1-3`).

## Por qué importa
Un dispositivo que se resetea cada pocos segundos genera interrupciones y trabajo constante, y se manifiesta como los congelamientos de 1-2 s que parecían del GPU. Es probable que el loop **contaminara las pruebas anteriores**, incluida la sesión que se dio por buena tras el `rombar=0`.

## Solución
Cambiar el passthrough USB de **puerto físico** a **vendor:product ID** (como ya estaba otro de los dispositivos: `host=vvvv:pppp`). Así un dongle defectuoso o un puerto distinto no arrastra al resto.

## Resultado
Con los tres cambios acumulados ([INC-04](INC-04-gpu-episodio-1-nouveau-novacore.md), [INC-05](INC-05-gpu-episodio-2-reset-y-xid79.md) y este), el sistema se mantuvo estable durante días.

## Variante del 24 de octubre: USB duplicado
**Síntoma.** La VM se quedó en el POST con el logo de Proxmox y la CPU y RAM disparadas, sin llegar a arrancar ().
**Causa.** Al agregar otro dispositivo de la misma marca se **duplicó por error** una entrada USB en la configuración de la VM.
**Solución.** Eliminar la entrada duplicada en *Hardware*.
**Observación a posteriori.** La configuración de julio ya tenía dos entradas idénticas (`host=1-4` dos veces). No se puede afirmar que contribuyera al episodio de julio, pero queda como pista.

## Lecciones
- Mapear USB por **vendor:product ID**, no por puerto.
- Mirar siempre el journal del **host** y del **guest**.
- Un patrón de log repetido con frecuencia sospechosa (un reset cada pocos segundos) merece atención aunque parezca ajeno al problema.
- Con síntomas superpuestos no asumir una sola causa: aquí fueron **tres apiladas**.

## Side-notes
[libusb -99](../notas-tecnicas.md#usb-passthrough)
