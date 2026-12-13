# Cronología maestra

Leyenda de certeza: **C** = confirmado por logs, capturas o configuración · **I** = inferido de una marca de tiempo · **A** = aproximado (sin evidencia directa).
Los logs se enlazan desde `evidence/`.

## Fase 1 · Construcción (mayo – junio 2026)

| Fecha | Hito | Cert. | Detalle |
|---|---|---|---|
| 2026-05-09 | Se instala Proxmox VE en bare-metal sobre el NVMe | I | El `dpkg.log` del host registra ese día la instalación de los kernels 6.17.2-1 y, horas después, la primera actualización (7.0.2-2 y 6.17.13-7). Ver [etapa 1](etapas/etapa-01-bios-y-proxmox.md) |
| 2026-05-09/10 | Se crea la VM 100 "BazziteMain" con passthrough de la RTX | C | `ctime` de la VM = 2026-05-10 01:05 UTC (9-may, 20:05 hora local) |
| mayo – junio | BIOS ajustada, VM Bazzite estable durante ~2 meses | A | [Etapa 2](etapas/etapa-02-vm-bazzite-y-passthrough-gpu.md) |
| mayo – junio | VM TrueNAS (ID 101), consola serie, pool `HomePool`, shares NFS/SMB | A | Incidentes: [INC-01](incidentes/INC-01-truenas-consola-y-serial-duplicado.md), [INC-02](incidentes/INC-02-nfs-permisos-y-montajes.md) |
| junio | Audiobookshelf (CT 110) en LXC | A | [INC-03](incidentes/INC-03-audiobookshelf-instalacion.md) |
| 2026-06-20 | El dataset `HomePool/Nextcloud` ya existe | I | Marca de tiempo del directorio en las capturas de la VM de Nextcloud |

## Fase 2 · La crisis de la GPU (julio 2026)

| Fecha | Hito | Cert. | Evidencia |
|---|---|---|---|
| fines de junio | Empiezan los congelamientos intermitentes de Bazzite tras ~2 meses estable | A | |
| 2026-07-04 | Descartes: `disable_idle_d3=1` (aplicado) y Above 4G Decoding (activado) no resuelven. Se revisan los paquetes pendientes del host | C | ,  |
| 2026-07-04 | El `dpkg.log` muestra un único cambio de kernel (9-may): se sospecha de la actualización | C | [Episodio 1](incidentes/INC-04-gpu-episodio-1-nouveau-novacore.md) |
| 2026-07-05 | Downgrade al kernel 6.17.2-1: el freeze persiste, el kernel queda descartado | C |  |
| 2026-07-05 | `dmesg -w` del arranque del **host** revela `nouveau` y `NovaCore` fallando al cargar el firmware GSP antes que `vfio-pci` | C | [log 01](../evidence/01-host-boot-nouveau-novacore-vs-vfio.txt),  |
| 2026-07-05 | Blacklist de `nouveau`, `nova_core` y `nvidiafb`: Bazzite estable; prueba de carga con un juego | C | [configs/vfio.conf](../configs/vfio.conf) |
| 2026-07-15 | CT 110 renombrado (el hostname se cambia en la pestaña DNS); CT 111 de Nextcloud con el NFS montado | C |  |
| 2026-07-16 | Reaparece el problema con otra cara: QEMU aborta al iniciar la VM (`pci_irq_handler`) | C |  |
| 2026-07-16 | Se aplica `rombar=0`; un segundo error muestra una función PCI fantasma (`01:00.2`) que se corrige recreando `hostpci0` | C |  |
| 2026-07-16 | Secuencia de arranques que se degradan: estable → freeze → modo de emergencia | C | ,  |
| 2026-07-16 | El journal del guest muestra `Xid 79: GPU has fallen off the bus`; se reasienta la GPU | C | [log 02](../evidence/02-guest-xid79-gpu-fallen-off-bus.txt) |
| 2026-07-17 19:46 | Empieza el loop de resets del dongle USB (primer registro) | C | [log 03](../evidence/03-host-usb-reset-loop.txt) |
| 2026-07-18 | El Xid 79 reaparece tras el reasentamiento. El journal del host muestra 776 resets USB en ~20 horas | C | [log 03](../evidence/03-host-usb-reset-loop.txt) |
| 2026-07-18 → | Passthrough USB por vendor:product ID en vez de por puerto: sistema estable durante días | C | [Episodio 3](incidentes/INC-06-gpu-episodio-3-usb-reset-loop.md) |

## Fase 3 · Nube personal y seguridad (agosto – octubre 2026)

| Fecha | Hito | Cert. | Detalle |
|---|---|---|---|
| 2026-08-08 | Nextcloud instalado y accesible; primer plan de seguridad (PKI interna, solo VPN) | C | [Etapa 7](etapas/etapa-07-seguridad-y-hardening.md) |
| 2026-10-04 | `HomePool/Nextcloud` afinado para video pesado: `recordsize=1M`, `atime=off`, `xattr` | C |  |
| 2026-10-04 | Se corrige un malentendido: no hay segundo disco ni "pool nuevo"; `HomePool` se mantiene | C | [ADR-003](decisiones/ADR-003-homepool-sin-redundancia.md) |
| 2026-10-04 | Panel de avisos de Nextcloud y descubrimiento de que los datos están en el disco local del CT | C |  |
| 2026-10-11 | Análisis del log: 2 errores reales (límite de memoria y app sin backend); versión 34.0.4.1; plan de hardening definido y pausado | C | [log 05](../evidence/05-nextcloud-log-resumen.txt) |
| 2026-10-12/13 | Decisión de rediseño: Bazzite desaparece; VM Windows + VM Ubuntu/Ollama sobre la misma GPU | C | [Etapa 8](etapas/etapa-08-rediseno-windows-ollama-kali.md) |
| 2026-10-18 | El datadirectory de Nextcloud se migra al NFS (rsync de ~3 GB, permisos 100033, `chmod 750`) | C |  |

## Fase 4 · Rediseño e IA local (octubre – noviembre 2026)

| Fecha | Hito | Cert. | Evidencia |
|---|---|---|---|
| fines de octubre | Descarga de ISO de Windows 11 (enlace oficial roto), VirtIO 0.1.285 con advertencia, VM 102 creada | A | [INC-10](incidentes/INC-10-windows-iso-y-virtio.md) |
| 2026-10-24 | La VM Bazzite se queda en el POST con CPU y RAM disparadas: una entrada USB duplicada | C |  |
| 2026-10-25 | Instalación de Ubuntu Server 26.04 para la VM de Ollama | C |  |
| 2026-10-27 | Driver NVIDIA 595.99.02, Ollama 0.40.12 y prueba con `llama3.2:3b` | C |  |
| 2026-10-27 | Open WebUI no alcanza a Ollama: una hora con Docker, UFW y bridges | C | [INC-08](incidentes/INC-08-docker-ufw-open-webui-ollama.md) |
| 2026-10-28 | Caddy atado a la IP de la VM con certificado interno; HTTP redirige a HTTPS (probado desde el celular) | C | ,  |
| 2026-11-01 | La VM Kali (ID 100, reutiliza el de Bazzite, ya eliminada) cae a PXE: la imagen era BIOS/MBR | C |  |
| noviembre | La validación de Open WebUI desde el navegador no llega al servidor: pendiente | C | [pendientes](pendientes-y-roadmap.md) |
| 2026-12-12 | La IA local se muda a Windows: se elimina la VM 103, Ollama corre en la máquina local y la RAM pasa a la VM Windows | C | [ADR-011](decisiones/ADR-011-ollama-en-windows.md) |
| diciembre | Exportación de esta bitácora | | |
