# INC-04 · Episodio 1: `nouveau` y `NovaCore` compiten con `vfio-pci`

**Etapa:** [5 · Crisis de la GPU](../etapas/etapa-05-crisis-de-la-gpu.md) · **Fechas:** 4-5 de julio de 2026 · **Estado:** resuelto

## Síntomas
- La RTX se encendía y la VM se congelaba en el arranque; a veces el LED de VGA de la placa se quedaba encendido.
- Con la GPU fuera de la VM, el sistema arrancaba (lento, sin aceleración).
- Al forzar el apagado, los ventiladores de la GPU volvían a girar.
- En el journal del guest:
```
NVRM: GPU0 nvAssertFailedNoLog: Assertion failed: pEntries != NULL @ gmmu_walk.c:842
kgmmuInvalidateTlb_GM107: TLB invalidation failed waiting for prior invalidate
NV_ERR_GPU_IN_FULLCHIP_RESET ... video_mem.c:718
```

## Callejones sin salida (en orden)
| Prueba | Resultado |
|---|---|
| `vfio-pci disable_idle_d3=1` | Activo, el freeze persistió |
| Above 4G Decoding en la BIOS | El freeze persistió |
| Downgrade al kernel 6.17.2-1 (el anterior a la actualización del 9-may) | Idéntico: kernel descartado |
| Cambiar de SO en el guest | Descartado por análisis: el fallo ocurre antes de que el guest cargue su driver |
| Hardware dañado | Descartado: los ventiladores volvían tras el apagado forzado |

## El giro
Se capturó el `dmesg` **del arranque del host** (`dmesg -w | tee archivo`) en vez del guest. En los primeros segundos aparecía:
```
nouveau 0000:01:00.0: NVIDIA AD104
nouveau 0000:01:00.0: gsp: Failed to load required firmware for device.
nouveau 0000:01:00.0: probe with driver nouveau failed with error -2
...
NovaCore 0000:01:00.0: Direct firmware load for nvidia/ad104/gsp/gsp-570.144.bin failed with error -2
NovaCore 0000:01:00.0: probe with driver NovaCore failed with error -2
```
El kernel intentaba inicializar la RTX con sus propios drivers **antes** de que `vfio-pci` la reclamara. Ambos fallaban por falta del firmware GSP, pero el intento dejaba la tarjeta en un estado inconsistente. El reset posterior de VFIO «terminaba bien» según el log, pero heredaba ese estado.

## Causa raíz
`/etc/modprobe.d/vfio.conf` solo contenía `options vfio-pci disable_idle_d3=1`. **No había blacklist** para `nouveau`, `nova_core` ni `nvidiafb`. (: `lspci -k` listaba esos módulos como candidatos.)

## Solución
```
blacklist nouveau
blacklist nova_core
blacklist nvidiafb
options nouveau modeset=0
```
Luego `update-initramfs -u -k all` y reinicio. Verificación: `dmesg | grep -iE "nouveau|nova_core"` sin intentos de probe.

## Resultado
Bazzite arrancó estable y soportó una sesión de juego pesada. Los ventiladores de la GPU arrancaron al llegar a ~60 °C (modo *zero RPM*), lo que resultó ser normal.

## Evidencia
- [log 01](../../evidence/01-host-boot-nouveau-novacore-vs-vfio.txt)
- 

## Lección
El log del guest muestra el **síntoma final**; la causa estaba en el **host**, antes de que el guest existiera. Capturar siempre ambos lados.

## Side-notes
- [VFIO y drivers del host](../notas-tecnicas.md#iommu-y-vfio) · [GSP y nouveau/NovaCore](../notas-tecnicas.md#nouveau-novacore-y-gsp)
