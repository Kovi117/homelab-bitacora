# Evidencia

Extractos **recortados y saneados** de los logs originales (MAC, UUID de la GPU, hostnames y usuarios omitidos).

| Archivo | Qué demuestra | Incidente |
|---|---|---|
| [01-host-boot-nouveau-novacore-vs-vfio.txt](01-host-boot-nouveau-novacore-vs-vfio.txt) | `nouveau` y `NovaCore` intentan inicializar la RTX en el arranque del host | [INC-04](../docs/incidentes/INC-04-gpu-episodio-1-nouveau-novacore.md) |
| [02-guest-xid79-gpu-fallen-off-bus.txt](02-guest-xid79-gpu-fallen-off-bus.txt) | `Xid 79` en el journal del guest | [INC-05](../docs/incidentes/INC-05-gpu-episodio-2-reset-y-xid79.md) |
| [03-host-usb-reset-loop.txt](03-host-usb-reset-loop.txt) | 776 resets USB en ~20 horas y los errores `libusb -99` | [INC-06](../docs/incidentes/INC-06-gpu-episodio-3-usb-reset-loop.md) |
| [04-host-vfio-resets-sample.txt](04-host-vfio-resets-sample.txt) | Los resets de `vfio-pci` «completan» sin error | [INC-05](../docs/incidentes/INC-05-gpu-episodio-2-reset-y-xid79.md) |
| [05-nextcloud-log-resumen.txt](05-nextcloud-log-resumen.txt) | Resumen del log de Nextcloud (sin usuarios ni IPs) | [Etapa 6](../docs/etapas/etapa-06-nextcloud.md) |

## Notas de procedencia
- El journal del guest conservado en el entorno de trabajo es el del 18-jul. El primer Xid 79 (16-jul, ~19:28) se observó en un journal anterior que ya no está en el entorno; la bitácora lo cita a partir de esa observación.
- Los logs completos (varios MB) no se incluyen: contienen usuarios, hostnames y dispositivos USB personales.
