# INC-08 · Open WebUI no alcanza a Ollama (Docker, bridges y UFW)

**Etapa:** [9 · IA local](../etapas/etapa-09-ia-local-ollama-openwebui.md) · **Fecha:** 27 de octubre de 2026 · **Estado:** resuelto

## Objetivo del diseño
Que **solo Open WebUI** pudiera hablar con Ollama, sin abrir el puerto 11434 a la LAN.

## Cronología de la depuración

| # | Acción | Resultado |
|---|---|---|
| 1 | Ollama en `0.0.0.0:11434` con una regla de UFW para `10.0.0.0/24`. Open WebUI con `host.docker.internal:11434` | Funciona, pero deja la API abierta a la LAN |
| 2 | Cerrar la regla de la LAN y mover Ollama a `127.0.0.1` | El contenedor ya no llega (el loopback del host no es visible desde otra red) |
| 3 | Enlazar Ollama a `172.17.0.1` (la IP de `docker0`) | `curl` funciona **desde el host** pero no desde el contenedor |
| 4 | Probar con Python y con `curl` dentro del contenedor | Cuelga; suposición errónea de que la imagen no traía `curl` (sí lo traía) |
| 5 | `ufw allow in on docker0 to any port 11434` | Sin efecto |
| 6 | `iptables -L INPUT` y `ufw-user-input` | La regla de `docker0` muestra **0 paquetes**; los 49 paquetes rechazados están en `ufw-reject-input` |
| 7 | `ip -br addr` | **`docker0` está DOWN**; el contenedor usa otro bridge `br-xxxx` con `172.19.0.1` |
| 8 | `getent hosts host.docker.internal` dentro del contenedor | Resuelve a `172.17.0.1`, no al gateway de su red |
| 9 | Fijar la red en el compose: subred `172.19.0.0/16`, gateway `172.19.0.1`, bridge `br-aistack` | La regla de UFW pasa a depender de un nombre estable |
| 10 | Ollama en `0.0.0.0:11434` y UFW `allow in on br-aistack ... port 11434` | **Funciona**: `curl` desde el contenedor devuelve la versión |

## Causas
1. **Docker Compose crea su propio bridge**; `docker0` solo lo usan los contenedores lanzados sin red propia. Una regla para `docker0` no veía el tráfico.
2. **`host.docker.internal` con `host-gateway`** resuelve a la IP de `docker0`, aunque la red del stack sea otra.
3. **La política de entrada era `DROP`** y UFW solo la abre para lo que se le diga.
4. **Un cambio de `override.conf` no basta:** hizo falta `daemon-reload` + `restart`.

## Solución final (resumen)
```
networks:
  frontend:
    ipam: {config: [{subnet: 172.19.0.0/16, gateway: 172.19.0.1}]}
    driver_opts: {com.docker.network.bridge.name: br-aistack}
# Ollama
OLLAMA_HOST=0.0.0.0:11434
# UFW
ufw allow in on br-aistack from 172.19.0.0/16 to any port 11434 proto tcp
```
Detalles en [configs/](../../configs/).

## Un detalle de seguridad descubierto de paso
Docker publica los puertos por **iptables antes que UFW**: la regla `deny incoming` no protege los puertos publicados por un contenedor. Para Caddy se publicó en la IP de la VM (`10.0.0.12:80` y `:443`) en vez de en todas las interfaces.

## Evidencia
 ·  ·  ·  ·  ·  · 

## Lecciones
- Antes de escribir una regla, confirmar la **interfaz real** (`ip -br addr`, `docker network inspect`).
- Los **contadores** de `iptables` dicen si el tráfico llega a la regla.
- Fijar subredes y nombres de bridge en el compose cuando una regla del host depende de ellos.
- Un firewall del host no filtra los puertos publicados por Docker.

## Side-notes
[Docker, bridges y UFW](../notas-tecnicas.md#docker-bridges-y-ufw)
