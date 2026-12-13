# INC-10 · Windows 11: ISO y drivers VirtIO

**Etapa:** [8](../etapas/etapa-08-rediseno-windows-ollama-kali.md) · **Estado:** resuelto

## La ISO
- Los enlaces directos de descarga de Microsoft expiran a las pocas horas (~24 h) y la página dio errores al generarlos.
- Opciones consideradas: **UUP Dump** (arma la ISO desde los servidores de actualización de Microsoft), espejos de terceros y la herramienta de creación de medios (un `.exe`, inútil desde Bazzite).
- Se priorizó la que viene directamente de Microsoft por criterio de seguridad.
- Finalmente la ISO quedó cargada en `local:iso`. **[Completar tú]** qué método usaste.

## Drivers VirtIO
Al agregar la ISO `virtio-win-0.1.285` Proxmox mostró:
```
WARN: ide0: version 0.1.285 of the VirtIO drivers for Windows is known to cause issues
```
El problema documentado afecta a **Windows Server 2025 con mucha carga de E/S**. Para Windows 11 de gaming no aplica y se mantuvo la 0.1.285. Proxmox recomienda la 0.1.271; es una versión **anterior** (el número menor es la más antigua).

## Detalle de diseño
- **TPM v2.0** y **UEFI**: requisitos de Windows 11.
- Instalar con display virtual, luego los drivers de NVIDIA y solo entonces el passthrough.
