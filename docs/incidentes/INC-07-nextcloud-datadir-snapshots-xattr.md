# INC-07 · Nextcloud: datadirectory local, snapshots imposibles y ZFS `xattr`

**Etapa:** [6](../etapas/etapa-06-nextcloud.md) · **Estado:** resuelto

## A. Los datos estaban en el disco del CT
**Pista.** `ls -la /mnt/nextcloud-data` mostraba un directorio casi vacío, propiedad de `nobody:nogroup` ().
**Comprobación.** `occ config:system:get datadirectory` → `/var/www/nextcloud/data` (disco de 20 GB con 13 GB libres).
**Riesgo.** Subir ~200 GB llenaría el disco del contenedor.

### Migración
1. TrueNAS: *Maproot User/Group* = `root` en el share NFS.
2. Host: `chown -R 100033:100033` y `chmod 750` sobre el punto de montaje.
3. CT: `occ maintenance:mode --on` → `sudo -u www-data rsync -av ...` → `occ config:system:set datadirectory --value="/mnt/nextcloud-data"` → modo mantenimiento apagado.

**Detalles que fallaron en el camino:**
- `rsync` como **root** del CT → `Permission denied`: el root del CT sin privilegios no es el root del host; hay que usar `www-data`.
- `ls` dentro del CT con `chmod 750` fallaba para root; con `755` funcionaba. Se volvió a `750` porque solo `www-data` necesita acceso.
- El modo mantenimiento **persiste tras un reinicio**: apagarlo antes de interrumpir.

## B. `pct snapshot` falla
```
snapshot feature is not available
```
Causa: el CT tiene un **bind mount** (`mp0`) y los bind mounts impiden los snapshots de LXC.
Alternativas: `vzdump 111 --mode snapshot` (excluye el bind mount) o quitar `mp0` temporalmente, tomar el snapshot y volver a añadirlo.

## C. `xattr=sa` muestra `on`
Desde OpenZFS 2.3 `on` y `sa` son equivalentes; el valor ya estaba bien. Además, en TrueNAS `zfs set` requiere `sudo` ().

## Lecciones
- Verificar **dónde** guarda realmente los datos una aplicación antes de usarla.
- Un CT sin privilegios cambia el significado de «root» y de los UID.

## Side-notes
[LXC sin privilegios](../notas-tecnicas.md#lxc-sin-privilegios-y-uid) · [Bind mounts y snapshots](../notas-tecnicas.md#lxc-sin-privilegios-y-uid) · [ZFS](../notas-tecnicas.md#zfs-conceptos-usados)
