# Etapa 2 · La VM Bazzite y el passthrough de la GPU

## Objetivo
Un escritorio de gaming dentro de una VM con la RTX 4070 Super en passthrough completo.

## Configuración de la VM (ID 100, `BazziteMain`, etiqueta `GAMING`)

| Parámetro | Valor |
|---|---|
| Máquina / firmware | q35 / OVMF (UEFI) con disco EFI y TPM v2.0 |
| CPU | 8 vCPU, tipo `host` |
| RAM | 24 GB con ballooning activado |
| Disco | VirtIO Block, Write Back, IO Thread (inicialmente 600 GB; después 800 GB) |
| Red | VirtIO en `vmbr0` |
| Display | Ninguno (el monitor va a la salida de la RTX) |
| GPU | `hostpci0` con `pcie=1`, `x-vga=1` y All Functions |
| Arranque | `startup: order=2,up=5,down=60` |

## Resultado inicial
Funcionó de forma estable durante **unos dos meses**, incluidos juegos pesados. Tras eso empezó la [crisis de la GPU](etapa-05-crisis-de-la-gpu.md).

## Problemas de esta etapa
- **La NIC virtual negociaba 100 Mbps** en vez de 1 Gbps: se resolvió con un reinicio limpio ([incidentes menores](../incidentes/INC-00-incidentes-menores.md)).
- **Recuperación tras un freeze:** el host quedaba con la GPU en mal estado y solo un **corte de energía completo** (apagar y desconectar la fuente) devolvía el sistema a la normalidad. Ese detalle resultó ser una pista importante.

## Side-notes
- **Por qué ballooning con passthrough:** con una GPU asignada, la memoria de la VM se fija en el host. El ballooning de Proxmox muestra la RAM variable pero no libera memoria real. Ver [notas técnicas](../notas-tecnicas.md#ballooning-y-passthrough).
- **Display `none`:** con `x-vga=1` la RTX actúa como pantalla primaria de la VM, por eso el monitor físico va a su puerto DisplayPort.

## Capturas
- 
- 
- 
