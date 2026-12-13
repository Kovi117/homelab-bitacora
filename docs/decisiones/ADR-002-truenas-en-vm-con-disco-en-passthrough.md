# ADR · TrueNAS en una VM con el HDD en passthrough

**Estado:** Aceptada

## Contexto
Se necesitaba un NAS con ZFS, shares NFS/SMB y snapshots.

## Decisión
Una VM de TrueNAS con el HDD de datos pasado como **disco entero** y un disco de arranque de 32 GB en `local-lvm`.

## Alternativas consideradas
Usar ZFS directamente en el host Proxmox; usar un NAS físico aparte.

## Consecuencias
+ Interfaz de TrueNAS y gestión de shares. − Hay que declarar el `serial=` del disco; − el orden de arranque acopla los servicios al NAS.
