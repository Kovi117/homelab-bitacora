# INC-05 · Episodio 2: el reset incompleto, el assert de QEMU y el Xid 79

**Etapa:** [5](../etapas/etapa-05-crisis-de-la-gpu.md) · **Fechas:** 16-18 de julio de 2026 · **Estado:** parcialmente resuelto aquí; la causa final está en [INC-06](INC-06-gpu-episodio-3-usb-reset-loop.md)

## Contexto
Después del fix del episodio 1 todo funcionó unos diez días, con una sesión de juego pesada incluida. El 16 de julio reapareció la inestabilidad, pero con una cara distinta.

## Síntoma A · QEMU aborta al iniciar la VM
```
swtpm_setup: Not overwriting existing state file.
kvm: ../hw/pci/pci.c:1815: pci_irq_handler: Assertion `0 <= irq_num && irq_num < PCI_NUM_PINS' failed.
stopping swtpm instance due to QEMU startup error
TASK ERROR: start failed: QEMU exited with code 1
```
()

**Diagnóstico.** Es un problema documentado en foros de Proxmox y Unraid: tras un `stop` + `start` de la VM, la GPU puede quedar con el registro de *Interrupt Pin* en un valor fuera de rango; QEMU lo usa como índice y el assert falla. Hay incluso un parche en discusión en la lista del kernel (marzo de 2026) para sanear esos valores en `vfio_pci_config.c`.

**Solución.** Desactivar la relectura del Option ROM:
```
qm set 100 -hostpci0 0000:01:00,pcie=1,x-vga=1,rombar=0
```
(). El assert no volvió.

## Síntoma B · «función fantasma» 01:00.2
En un segundo intento apareció:
```
kvm: -device vfio-pci,host=0000:01:00.2 ...: error getting device from group 9: No such device
```
La RTX solo tiene dos funciones (video y audio). La configuración había quedado con una entrada inconsistente tras varias ediciones. Se resolvió **eliminando `hostpci0` y recreándolo desde cero** con *All Functions* en una sola línea (, ).

## Síntoma C · degradación progresiva
Secuencia observada:
1. Primer arranque: estable.
2. Apagado normal y nuevo arranque: login con pausas (congelado 1-2 s, responde 0.5 s).
3. Tercer y cuarto arranque: **modo de emergencia** de systemd ().
4. Un **reboot desde dentro** del guest devolvía la estabilidad.

Las gráficas de Proxmox mostraban picos anómalos de CPU y memoria ().

**Interpretación.** Un reboot interno mantiene vivo el proceso QEMU; `stop` + `start` obliga a VFIO a reclamar y resetear la GPU de nuevo. `reset_method` mostraba `flr bus`. En el log del host **todos los resets completan sin error** (`resetting` → `reset done`, [log 04](../../evidence/04-host-vfio-resets-sample.txt)), pero el estado real de la tarjeta no volvía a su línea base. Un corte de energía completo sí lo restauraba.

## El hallazgo del Xid 79
```
NVRM: Xid (PCI:0000:01:00): 79, GPU has fallen off the bus.
```
([log 02](../../evidence/02-guest-xid79-gpu-fallen-off-bus.txt)). Un Xid 79 apunta a un problema físico/eléctrico: la tarjeta desaparece del bus PCIe. Se apagó el sistema, se desconectó la fuente, se **reasentó la GPU** en su ranura (había algo de polvo) y se revisaron los conectores. El primer arranque posterior fue estable, pero **el Xid 79 volvió el 18 de julio**: el reasentamiento no era la solución.

## Cierre
El `rombar=0` solucionó el crash de QEMU. La inestabilidad persistente tenía otra causa, que se encontró mirando el journal del host: [INC-06](INC-06-gpu-episodio-3-usb-reset-loop.md).

## Lecciones
- Un error de QEMU al arrancar es una capa distinta de un congelamiento dentro del guest.
- «El reset terminó bien» en el log no significa que la GPU haya quedado limpia.
- No dar por resuelto algo con un solo arranque estable.

## Side-notes
[FLR y reset bug](../notas-tecnicas.md#iommu-y-vfio) · [Xid 79](../notas-tecnicas.md#xid-79) · [ROM BAR](../notas-tecnicas.md#rom-bar)
