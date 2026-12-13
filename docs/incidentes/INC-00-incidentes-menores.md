# Incidentes menores

Pequeños tropiezos que no merecen informe propio pero que ayudan a contar la historia.

| Tema | Qué pasó | Solución | Lección |
|---|---|---|---|
| **NIC a 100 Mbps** | La VM Bazzite negociaba 100 Mbps en una red gigabit | Reinicio limpio de la VM | Comprobar la velocidad negociada tras crear una VM |
| **Hostname del CT** | El CT de Audiobookshelf aparecía como `root` en Proxmox | El campo *Hostname* está en la pestaña **DNS**, no en *Options*; requiere CT detenido | La interfaz agrupa el hostname bajo «DNS» |
| **`zfs set` sin sudo** | En TrueNAS, `zfs set` devolvió `permission denied` con el usuario administrador | Usar `sudo zfs set ...` | Los comandos de administración de ZFS requieren `sudo` con el usuario web |
| **`xattr` muestra `on`** | Tras `xattr=sa`, `zfs get` seguía mostrando `on` | Desde OpenZFS 2.3 `on` y `sa` se fusionaron: no hay nada que corregir | Leer las notas de versión antes de culpar al comando |
| **Typo en UFW** | `ufw delete allow in on docker 0 ...` dio *Wrong number of arguments* | La interfaz es `docker0`, sin espacio | |
| **`docker-compose` vs `docker compose`** | `docker-compose: command not found` | Con el plugin v2 el comando es `docker compose` | |
| **`docker compose` desde otra carpeta** | Solo funciona donde está el `yml` | `docker compose -p ai-stack ps` o `-f ruta/docker-compose.yml` | |
| **`curl` colgado** | `curl` dentro de un contenedor sin `--max-time` bloquea la terminal | Usar siempre `curl -s --max-time 5` | |
| **Número de versión de VirtIO** | La 0.1.285 es más nueva que la 0.1.271 aunque Proxmox recomiende la segunda | Ver [INC-10](INC-10-windows-iso-y-virtio.md) | |
