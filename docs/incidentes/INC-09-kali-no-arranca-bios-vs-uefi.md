# INC-09 · La VM Kali no arranca: imagen MBR en un firmware UEFI

**Etapa:** [8](../etapas/etapa-08-rediseno-windows-ollama-kali.md) · **Fecha:** 1 de noviembre de 2026 · **Estado:** resuelto

## Síntoma
Al arrancar la VM, el firmware prueba PXE (IPv4/IPv6) y HTTP boot y falla:
```
BdsDxe: failed to load Boot0004 "UEFI PXEv4"
>>Start PXE over IPv4. PXE-E16: No valid offer received.
```
()

## Pruebas
| Prueba | Resultado |
|---|---|
| Arrancar el instalador ISO de Kali | Cae a PXE |
| Arrancar una ISO de AlmaLinux en la misma VM | **Arranca bien**: la VM y el firmware están sanos |
| Importar la **imagen QEMU** de Kali como disco (`qm importdisk`) | Sigue sin arrancar |
| Menú del firmware | Solo aparece `UEFI QEMU HARDDISK` () |

## Causa
La imagen prearmada usa **arranque BIOS (tabla de particiones MBR)** y no tiene partición EFI. La VM estaba configurada con **OVMF (UEFI)**, que no puede arrancarla. Además el disco EFI traía claves de Secure Boot preinscritas.

## Solución
```
qm set 100 --bios seabios
qm set 100 --delete efidisk0
qm set 100 --boot order=scsi0
```
Para decidir entre las dos opciones se puede mirar la tabla del disco con `fdisk -l`: `dos` = BIOS/MBR, `gpt` con partición *EFI System* = UEFI.

## Lecciones
- Que una ISO distinta arranque descarta la plataforma y apunta al medio.
- Las imágenes «cloud/QEMU» pueden ser BIOS aunque la VM sea UEFI.
- Tras importar una imagen, cambiar la contraseña por defecto de inmediato.

## Side-notes
[BIOS vs UEFI e imágenes prearmadas](../notas-tecnicas.md#bios-vs-uefi-en-imágenes-prearmadas)
