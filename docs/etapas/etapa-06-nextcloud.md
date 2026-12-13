# Etapa 6 · Nextcloud

## Objetivo
Una nube personal para **respaldar información**, con los datos en el NAS.

## Decisiones iniciales
- **Ubuntu Server 26.04 LTS** (no 24.04): soporte hasta 2031 y base más cómoda para el hardening posterior.
- **LXC sin privilegios** (CT 111 `ct-nextcloud`): 2 cores, 4 GB de RAM, 1 GB de swap, 20 GB de disco, IP fija, `startup: order=3`.
- **Instalación nativa** con **Apache2 + MySQL + PHP 8.5**, igual que Audiobookshelf. Ver [ADR-005](../decisiones/ADR-005-stack-de-nextcloud.md).
- **Alternativas evaluadas:** Seafile (más ligero pero con menos funciones) y Syncthing (P2P, sin interfaz centralizada).
- **Versión:** se planeó la 33.0.6, pero tras actualizar con el updater quedó la **34.0.4.1**; la 35.0.1 espera.

## Qué se descubrió después de instalar
1. **Los datos no estaban en el NAS.** `occ config:system:get datadirectory` devolvió `/var/www/nextcloud/data`, en el disco del CT. El montaje NFS estaba vacío. → [INC-07](../incidentes/INC-07-nextcloud-datadir-snapshots-xattr.md).
2. **El panel de avisos** mostraba 3 en rojo (HTTPS, límite de memoria de PHP, backend de Talk) y varios en amarillo (índices de base de datos, opcache, cabeceras HSTS, ventana de mantenimiento...).
3. **El log** mostraba solo 2 errores reales: límite de memoria de PHP agotado y una app de ofimática instalada sin backend.
4. **Superficie de ataque:** decenas de apps habilitadas (Talk, Mail, federación, telemetría...) para un uso de solo respaldo.

## La migración del datadirectory (18 de octubre)
1. En TrueNAS: el share NFS de `Nextcloud` con *Maproot* a `root`.
2. En el host Proxmox: `chown -R 100033:100033` y `chmod 750` sobre el punto de montaje (UID 33 del CT = 100033 en el host).
3. En el CT: modo mantenimiento, `rsync` **como www-data** (como root falla), `occ config:system:set datadirectory`, modo mantenimiento apagado.
4. Verificación en el panel de disco (): 1.67 TB disponibles.

El `rsync` movió unos 3 GB y tardó mucho (≈80 KB/s). El directorio original se conservó como `data.bak` hasta confirmar que todo funcionaba.

## Nextcloud e Immich
El caso de uso inicial incluía extraer videos pesados de una GoPro. Se concluyó que **Immich** encaja mejor para fotos y video (línea de tiempo, miniaturas, respaldo móvil). Ambos conviven sin duplicar datos: Immich indexa con *External Library* y Nextcloud puede exponer la misma carpeta con *External Storage*. Ver [ADR-006](../decisiones/ADR-006-nextcloud-para-respaldo-immich-para-gopro.md). Immich quedó **sin desplegar**.

## Subida de ~200 GB
Antes de borrar la VM Bazzite se planeó subir unos 200 GB de datos a Nextcloud arrastrándolos al navegador. Además, la carpeta personal de Bazzite se copió con `rsync` a otro equipo. **[Completar tú]** cuánto se subió finalmente y cómo se usa Nextcloud hoy.

## Capturas
- 
- 
- 
