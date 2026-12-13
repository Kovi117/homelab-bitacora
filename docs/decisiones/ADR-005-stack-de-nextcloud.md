# ADR · Stack de Nextcloud: Ubuntu 26.04, Apache2, MySQL, PHP 8.5

**Estado:** Aceptada

## Contexto
Nextcloud necesitaba una base con soporte largo y compatible con PHP reciente.

## Decisión
Ubuntu 26.04 LTS (soporte hasta 2031), **Apache2** (guía oficial), **MySQL** y el PHP 8.5 de la distribución, sin repositorios de terceros. Nextcloud 33+ soporta PHP 8.2-8.5.

## Alternativas consideradas
Ubuntu 24.04; nginx; Docker; Seafile; Syncthing.

## Consecuencias
+ Menos piezas externas y buena base para el hardening. − MySQL 8.4 o superior será requisito para Nextcloud 35.
