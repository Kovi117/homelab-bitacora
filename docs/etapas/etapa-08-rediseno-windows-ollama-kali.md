# Etapa 8 · El rediseño: de Bazzite a Windows, Ollama y Kali

## El giro
En octubre se decidió que **Bazzite desaparece**. La carga de gaming pasa a una **VM Windows 11** y se crea una **VM Ubuntu Server** para **Ollama**; las dos reciben la misma RTX, nunca encendidas a la vez. Ver [ADR-008](../decisiones/ADR-008-rediseno-windows-y-ollama.md).

## ¿Dos VMs o WSL?
Se evaluó dejar solo Windows y usar WSL2. Se eligieron **dos VMs** por estas razones:
- Ollama debe correr **con Windows apagado** (cuando no se juega).
- WSL2 dentro de una VM necesita **virtualización anidada**, lo que puede restar rendimiento en juegos y complicar algunos anti-cheat.
- Aislamiento: no mezclar un Windows de gaming con servicios.
- El riesgo reconocido: cada cambio de VM es un `stop` + `start` y ese patrón fue el que degradó el sistema durante la crisis. Mitigación: apagados limpios, `rombar=0` y un script de cambio. WSL quedó como plan B.

## VM Windows 11 (ID 102, `WindowsMain`)

| Parámetro | Valor |
|---|---|
| Firmware | OVMF + EFI disk + **TPM v2.0** (Windows 11 lo exige) |
| Máquina / CPU | q35 / 8 cores, tipo `host` |
| RAM | 24 GB (ballooning activo por elección) |
| Disco | VirtIO Block, 150 GB, Write Back, Discard |
| Red | VirtIO en `vmbr0` |
| Medios | ISO de Windows 11 + ISO `virtio-win` |
| GPU | Se asigna **después** de instalar Windows: `hostpci0: 0000:01:00,pcie=1,x-vga=1,rombar=0` |
| USB | Por vendor:product ID |

**Orden deliberado:** instalar Windows con display virtual, luego los drivers de NVIDIA, y solo entonces activar el passthrough.

Problemas: [INC-10](../incidentes/INC-10-windows-iso-y-virtio.md) (enlace de la ISO roto; advertencia de VirtIO).

## ¿Y la iGPU para otra VM?
Se analizó pasar la iGPU Vega a Kali. Se descartó por ahora:
- Cezanne tiene el mismo tipo de **reset bug** que las GeForce; hay reportes de que solo funciona una vez por arranque del host.
- No hay confirmación de que `vendor-reset` funcione con ese chip.
- Habría que cambiar la BIOS (salida inicial a IGFX) y el host perdería su consola local.
Ver [ADR-009](../decisiones/ADR-009-kali-sin-passthrough-de-igpu.md).

## VM Kali (ID 100)
- Planeada como ID 106 `KaliLab`; terminó en el **ID 100** que dejó Bazzite.
- Sin passthrough: 4 cores `host`, 8 GB con ballooning (mínimo 4), disco de 80 GB, display VirtIO-GPU.
- Se instaló desde la **imagen QEMU** (disco ya instalado), importada con `qm importdisk`.
- Falló el arranque: [INC-09](../incidentes/INC-09-kali-no-arranca-bios-vs-uefi.md). La imagen era **BIOS/MBR** y la VM usaba OVMF.

## RAM
Windows 24 GB, Ollama 20 GB, TrueNAS 8 GB, contenedores ~6 GB y host ~3 GB. Con una sola VM grande activa, entra en los 48 GB físicos.

## Capturas
- 
- 
