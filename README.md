# Homelab: Proxmox, TrueNAS, GPU passthrough y IA local

> Bitácora técnica de un laboratorio personal construido desde cero en un solo servidor: virtualización con Proxmox, almacenamiento con ZFS, nube personal, gaming con GPU passthrough y, al final, un servidor de LLMs locales.
>
> Este repositorio **no es un tutorial**: es el registro de lo que pasó, en el orden en que pasó, con los errores incluidos.

**Estado del proyecto:** en construcción (última actualización de la bitácora: diciembre de 2026). Ver [pendientes y roadmap](docs/pendientes-y-roadmap.md).

## Qué es este laboratorio

Un único servidor doméstico que corre varias máquinas virtuales y contenedores:

| Capa | Qué hay |
|---|---|
| Hardware | Ryzen 7 5700G (8c/16t, iGPU Vega), 48 GB DDR4, NVMe 2 TB, HDD 2 TB, RTX 4070 Super, B450 Aorus Elite V1 |
| Hipervisor | Proxmox VE (bare-metal) |
| Almacenamiento | TrueNAS en VM con un HDD en passthrough, pool ZFS `HomePool`, shares NFS/SMB |
| Nube personal | Audiobookshelf y Nextcloud en contenedores LXC |
| Gaming | Primero una VM Bazzite con la RTX en passthrough; después una VM Windows 11 |
| IA local | Ollama en Windows desde diciembre de 2026; antes, VM Ubuntu con la RTX, Ollama, Open WebUI y Caddy |
| Seguridad | HTTPS, firewall por interfaz, acceso solo por LAN/VPN, PKI interna en el roadmap |

La arquitectura completa está en [docs/02-arquitectura.md](docs/02-arquitectura.md).

## Estructura del repositorio

```
docs/       La bitácora: cronología, etapas, incidentes, decisiones (ADR) y notas técnicas
configs/    Configuraciones reales aplicadas (docker-compose, Caddyfile, UFW...)
evidence/   Extractos de logs saneados que respaldan los diagnósticos
assets/     (vacío en esta versión pública: las capturas quedaron fuera por privacidad)
```

## Cómo leer este repositorio

| Si quieres... | Ve a |
|---|---|
| La historia en orden cronológico | [docs/01-timeline.md](docs/01-timeline.md) |
| Cada etapa con detalle | [docs/etapas/](docs/etapas/) |
| Los problemas, uno por uno, con su causa raíz | [docs/incidentes/](docs/incidentes/) |
| Por qué se tomó cada decisión | [docs/decisiones/](docs/decisiones/) |
| Explicaciones técnicas (IOMMU, FLR, ZFS, Docker + UFW...) | [docs/notas-tecnicas.md](docs/notas-tecnicas.md) |
| Lo que se aprendió | [docs/aprendizajes.md](docs/aprendizajes.md) |
| Configuraciones reales aplicadas | [configs/](configs/) |
| Logs que respaldan los diagnósticos | [evidence/](evidence/) |
| Capturas de pantalla (con índice) |  |

## Los tres incidentes que definieron el proyecto

1. **Los drivers del host peleaban con VFIO por la GPU.** `nouveau` y `NovaCore` intentaban inicializar la RTX antes que `vfio-pci` y la dejaban en mal estado. [Episodio 1](docs/incidentes/INC-04-gpu-episodio-1-nouveau-novacore.md).
2. **Un reset incompleto de una GeForce rompía QEMU.** Un assert de interrupciones y una degradación progresiva en cada `stop` + `start`. [Episodio 2](docs/incidentes/INC-05-gpu-episodio-2-reset-y-xid79.md).
3. **La causa final no era la GPU.** Un dongle USB pasado por puerto físico se reseteaba cada pocos segundos y simulaba el mismo síntoma. [Episodio 3](docs/incidentes/INC-06-gpu-episodio-3-usb-reset-loop.md).

## Convenciones

- Fechas absolutas (AAAA-MM-DD), nunca relativas.
- Lo que no está confirmado se marca como hipótesis o "sin verificar".
- Las IPs y hostnames que aparecen son las del laboratorio; el repositorio no contiene credenciales ni secretos.

## Aviso

Esta es una versión pública saneada de la bitácora: las capturas de pantalla no se incluyen (pueden contener IPs, usuarios, MACs o el entorno físico). En el texto, las IPs privadas y los hostnames reales fueron reemplazados por valores genéricos del laboratorio.

## Licencia

- Código, configuraciones y scripts: [MIT](LICENSE)
- Documentación y prosa: [CC BY 4.0](LICENSE-CC-BY)
