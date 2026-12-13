# Etapa 4 · Servicios en contenedores LXC (Audiobookshelf)

## Objetivo
Servicios ligeros en LXC sin pasar por Docker, con los datos en el NFS de TrueNAS.

## Audiobookshelf (CT 110)
- Ubuntu 24.04, sin privilegios, `nesting=1`, IP `10.0.0.13`, puerto 3333.
- Instalación nativa con Node.js, no por Docker.
- Biblioteca en `HomePool/Audiobooks`, con snapshots automáticos (2 al día, 30 días de retención).
- `startup: order=3,up=5,down=10` para arrancar después de TrueNAS.

## Problemas
Tres tropiezos en la instalación: permisos, un `npm audit fix --force` que rompió una dependencia y un paso de compilación del cliente que faltaba. Ver [INC-03](../incidentes/INC-03-audiobookshelf-instalacion.md).

## Detalle menor
En el árbol de Proxmox el contenedor aparecía como `root` en vez de su nombre. El hostname no se cambia en la pestaña *Options* sino en **DNS** ().

## Lo que siguió
Nextcloud se montó con el mismo patrón ([etapa 6](etapa-06-nextcloud.md)).
