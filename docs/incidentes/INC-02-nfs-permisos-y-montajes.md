# INC-02 · NFS: permisos y montajes persistentes

**Etapa:** [3](../etapas/etapa-03-truenas-y-zfs.md) · **Estado:** resuelto

## Montaje persistente en el host
Línea de `/etc/fstab` del host Proxmox (IP del NAS privada):
```
10.0.0.11:/mnt/HomePool/Nextcloud  /mnt/homepool/nextcloud  nfs  vers=3,noatime,bg,defaults  0 0
```
- `bg` permite que el arranque continúe aunque TrueNAS aún no haya arrancado; el montaje se reintenta en segundo plano.
- Se combinó con el **orden de arranque**: TrueNAS (1), servicios después, y los CT con retardo (`up=5`).

## Permisos
Los contenedores sin privilegios ven los UID desplazados (el `www-data` del CT es el UID 100033 del host). El detalle se ve en [INC-07](INC-07-nextcloud-datadir-snapshots-xattr.md).

## Lección
Un NFS montado en el host y expuesto al CT con un **bind mount** acopla el arranque de los servicios al de TrueNAS: el orden de arranque y la opción `bg` son parte del diseño, no un detalle.
