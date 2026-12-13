# Arquitectura

## Hardware

| Componente | Detalle |
|---|---|
| CPU | AMD Ryzen 7 5700G (8 núcleos / 16 hilos), con iGPU Vega 8 |
| Placa | Gigabyte B450 Aorus Elite V1, BIOS F63 (2022) |
| RAM | 48 GB DDR4 (4 módulos) |
| Disco del sistema | NVMe Samsung 970 EVO Plus 2 TB (Proxmox y discos de VM en `local-lvm`) |
| Disco de datos | HDD Seagate Barracuda 2 TB (`<SERIAL-HDD>`), en passthrough a TrueNAS |
| GPU | GeForce RTX 4070 Super (12 GB) |
| Fuente | Corsair RM850x |
| Red | Realtek GbE (una sola interfaz física) |

## Software

| Capa | Pieza | Versión observada |
|---|---|---|
| Hipervisor | Proxmox VE | 9.1.9 en julio; 9.3.1 en diciembre (verificado el 2026-12-12) |
| Kernel | `pve` | 7.0.2-2 (con 6.17.x como alternativa); 7.0.14-32-pve en diciembre |
| NAS | TrueNAS (Scale) | VM con 2 vCPU, 6 GB, consola serie |
| Nube | Nextcloud sobre Apache2 + MySQL + PHP 8.5 | 35.0.1 (verificado el 2026-12-12) |
| Audiolibros | Audiobookshelf | instalación nativa |
| IA | Ollama local en Windows desde el 2026-12-12 (antes, VM 103 con Open WebUI y Caddy) | Ollama 0.40.19 |

## Inventario de VMs y contenedores

| ID | Nombre | Tipo | Rol | Estado |
|---|---|---|---|---|
| 100 | `Kali` | VM | Laboratorio de seguridad (reusa el ID de Bazzite) | parada |
| 101 | `nas` | VM | TrueNAS | operativa |
| 102 | `WindowsMain` | VM | Gaming principal; la RTX queda dedicada a ella | operativa |
| ~~103~~ | ~~`vm-ia`~~ | VM | Ollama + Open WebUI con la RTX | eliminada el 2026-12-12: Ollama pasó a Windows |
| 110 | `HomeAudiobookshelf` | CT | Audiolibros | operativo |
| 111 | `ct-nextcloud` | CT | Nextcloud | operativo (hardening pausado) |
| ~~100~~ | ~~`BazziteMain`~~ | VM | Gaming original | eliminada |
| ~~105~~ | ~~Kali anterior~~ | VM | | ya no aparece |

## Diagrama (estado actual)

```mermaid
flowchart TB
  subgraph HW[Servidor físico]
    NVMe[(NVMe 2 TB<br/>local-lvm)]
    HDD[(HDD 2 TB<br/>HomePool)]
    GPU{{RTX 4070 Super}}
    iGPU{{iGPU Vega}}
  end
  subgraph PVE[Proxmox VE]
    NAS[VM 101 TrueNAS]
    WIN[VM 102 Windows 11]
    KALI[VM 100 Kali]
    ABS[CT 110 Audiobookshelf]
    NC[CT 111 Nextcloud]
  end
  HDD -- passthrough de disco --> NAS
  GPU -- passthrough --> WIN
  NAS -- NFS --> NC
  NAS -- NFS --> ABS
  iGPU --- PVE
```

Ollama corre en Windows (fuera de Proxmox) desde el 2026-12-12; ya no hay segunda VM compitiendo por la GPU.

## Reparto de memoria

Desde el 2026-12-12 la GPU queda en la VM Windows y Ollama corre en Windows, así que ya no hay dos VMs grandes alternándose (ver [ADR-011](decisiones/ADR-011-ollama-en-windows.md)).

| Consumidor | RAM |
|---|---|
| Windows (RAM completa, `balloon: 0`) | 32 GB |
| TrueNAS | 6 GB |
| Contenedores (2 + 2) | 4 GB |
| Host Proxmox | ~3 GB |

Valores verificados en Proxmox el 2026-12-12: 46 GiB totales y 40 en uso con todo encendido. El host ya no sobreaprovisiona, pero queda justo de memoria disponible (~5 GiB).

## Almacenamiento

Pool `HomePool`: **un solo disco, sin redundancia** (decisión consciente, ver [ADR-003](decisiones/ADR-003-homepool-sin-redundancia.md)).

| Dataset | Uso | Compartido por |
|---|---|---|
| `Photos` | Futuro destino de Immich | NFS |
| `Audiobooks` | Audiolibros | NFS |
| `Nextcloud` | Datos de Nextcloud (`recordsize=1M`, `atime=off`, `lz4`) | NFS |
| `Backups/Personal` | Respaldos personales | NFS y SMB |
| `Backups/VMs` | Respaldos de VMs (pendiente) | NFS |

## Red de la fase de IA (histórico, VM 103)

> Esta sección documenta la fase en la que la IA vivía en la VM 103. Queda como registro: la VM se eliminó el 2026-12-12 y Ollama corre ahora en Windows, escuchando solo en `127.0.0.1:11434` (verificado).

```
Cliente (LAN) ──HTTPS 443──► Caddy ──► Open WebUI :8080 ──┐
                 (IP de la VM)                           │ red Docker fija 172.19.0.0/16
                                       Ollama :11434 ◄───┘ (bridge br-aistack, UFW solo ahí)
```
