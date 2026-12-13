# Etapa 3 · TrueNAS, ZFS y los shares

## Objetivo
Un NAS dentro de Proxmox con un HDD en passthrough, un pool ZFS y shares NFS/SMB para el resto de servicios.

## Qué se montó
- **VM 101 `nas`:** 2 vCPU, 8 GB de RAM, q35/OVMF, disco de arranque de 32 GB en `local-lvm`.
- **Disco de datos:** el HDD Barracuda de 2 TB pasado como disco entero (`scsi1`).
- **Pool `HomePool`:** un solo vdev (stripe de un disco), sin redundancia.
- **Datasets:** `Photos`, `Audiobooks`, `Nextcloud`, `Backups/Personal`, `Backups/VMs`.
- **Shares:** NFS para los contenedores y las VMs; SMB para `Backups/Personal`.
- **Montajes en Proxmox:** líneas en `/etc/fstab` con `vers=3,noatime,bg,defaults`.
- **Orden de arranque:** TrueNAS primero (order 1), el resto después.

## Problemas
1. [Consola VNC corrupta y serie como solución](../incidentes/INC-01-truenas-consola-y-serial-duplicado.md).
2. [«Disks have duplicate serial numbers» al crear el pool](../incidentes/INC-01-truenas-consola-y-serial-duplicado.md).
3. [Permisos NFS y montajes persistentes](../incidentes/INC-02-nfs-permisos-y-montajes.md).

## Ajustes ZFS posteriores (octubre)
`HomePool/Nextcloud` se afinó pensando en archivos de video pesados (copias de una GoPro):

| Propiedad | Valor | Motivo |
|---|---|---|
| `recordsize` | `1M` | Mejor para archivos grandes y secuenciales |
| `atime` | `off` | Evita escrituras por cada lectura |
| `xattr` | `on` (equivale a `sa`) | Nextcloud usa muchos atributos extendidos |
| `compression` | `lz4` | Se deja: aborta rápido si el dato ya está comprimido |

Se aplicó con el dataset vacío porque `recordsize` solo afecta a los datos nuevos.

## Un malentendido útil
Durante una conversación sobre «usar el disco Barracuda como storage» se llegó a planear un **pool nuevo**. Era **el mismo disco** que ya formaba `HomePool`. Como el pool aún no tenía datos reales, se decidió mantenerlo y ajustar propiedades a nivel de dataset. Ver [ADR-003](../decisiones/ADR-003-homepool-sin-redundancia.md).

## Side-notes
- [ZFS: stripe, mirror y recordsize](../notas-tecnicas.md#zfs-conceptos-usados)
- [Passthrough de disco y números de serie](../notas-tecnicas.md#passthrough-de-disco-y-serial)

## Capturas
- 
- 
