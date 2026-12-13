# ADR · Servicios ligeros en LXC, instalados de forma nativa

**Estado:** Aceptada

## Contexto
Audiobookshelf y Nextcloud no necesitan una VM completa.

## Decisión
LXC sin privilegios, con los datos en NFS vía bind mount, instalación nativa (Node.js, Apache/PHP) en lugar de Docker.

## Alternativas consideradas
Docker en una VM; VMs completas.

## Consecuencias
+ Menos consumo y arranque rápido. − Los bind mounts impiden snapshots de LXC; − los CT sin privilegios exigen entender los UID desplazados.
