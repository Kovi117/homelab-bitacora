# INC-01 · TrueNAS: consola corrupta y «duplicate serial numbers»

**Etapa:** [3 · TrueNAS y ZFS](../etapas/etapa-03-truenas-y-zfs.md) · **Estado:** resuelto

## Parte A · La consola VNC se ve corrupta
**Síntoma.** La consola VNC de Proxmox mostraba la salida de TrueNAS con artefactos y texto ilegible.
**Solución.** Usar una consola serie en vez de la gráfica. En QEMU: `-serial0 socket -vga none`; en Proxmox es el equivalente de `serial0: socket` y `vga: serial0`.
**Lección.** Algunas consolas de instalador no se llevan bien con la tarjeta de vídeo virtual por defecto; la serie siempre funciona.

## Parte B · «Disks have duplicate serial numbers»
**Síntoma.** Al crear el pool, TrueNAS se negó: dos discos aparecían con el mismo número de serie.
**Causa.** El HDD se pasó como disco entero a la VM sin un número de serie propio. Los discos virtuales sin serie quedan con valores idénticos dentro del guest y ZFS exige que sean únicos.
**Solución.** Declarar el serial al asignar el disco:
```
scsi1: /dev/disk/by-id/ata-ST2000DM008-2FR102_<SERIAL-HDD>,serial=ST2000DM008-2FR102_<SERIAL-HDD>,...
```
El parámetro `serial=` se propaga al guest y resuelve el conflicto.
**Lección.** Pasar un disco por `by-id` evita errores de letra de dispositivo, pero no resuelve los metadatos que ve el guest.

## Side-notes
- [Passthrough de disco y serial](../notas-tecnicas.md#passthrough-de-disco-y-serial)
