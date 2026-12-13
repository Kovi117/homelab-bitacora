# Etapa 1 · BIOS e instalación de Proxmox

## Objetivo
Dejar el hardware listo para virtualizar y para el passthrough de la GPU, e instalar Proxmox VE sobre el NVMe.

## Ajustes de BIOS (B450 Aorus Elite V1, F63)

| Opción | Dónde | Valor |
|---|---|---|
| SVM (virtualización AMD) | M.I.T. → Advanced CPU Core Settings | Activado |
| IOMMU | Chipset → AMD CBS → NBIO | Activado |
| Initial Display Output | Peripherals | IGD (iGPU) |
| CSM | Boot | Desactivado |
| Secure Boot | Boot | Desactivado |
| Above 4G Decoding | Peripherals | Desactivado al inicio; **activado después** durante el diagnóstico de la GPU (no era la causa) |
| Re-Size BAR | Peripherals | Desactivado |
| Velocidad PCIe | Peripherals | Gen 3 |
| UMA Frame Buffer | | Auto (no editable en la F63) |

## Instalación
- Proxmox VE instalado en bare-metal; el `dpkg.log` ubica la instalación el **9 de mayo de 2026**.
- Interfaz web en el puerto 8006 del host.
- GRUB con timeout reducido a 1 segundo.
- Verificación del IOMMU con `dmesg`: aparecen los grupos IOMMU, la RTX queda aislada en su propio grupo (GPU y audio juntos en el grupo 10) y la iGPU en el grupo 13.

## Side-notes
- **IOMMU y grupos:** el IOMMU permite asignar un dispositivo PCI a una VM con aislamiento de memoria. Un dispositivo solo se puede pasar con seguridad si su grupo IOMMU no contiene otros dispositivos que el host necesite. Ver [notas técnicas](../notas-tecnicas.md#iommu-y-vfio).
- **Initial Display Output en IGD:** la placa arranca mostrando en la iGPU, así la RTX queda libre para la VM.

## Capturas
- , 
- 
