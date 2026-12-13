# ADR · Nextcloud para respaldo; Immich para el video de GoPro

**Estado:** Aceptada (Immich sin desplegar)

## Contexto
El caso de uso incluye extraer videos pesados de una GoPro.

## Decisión
Nextcloud se usa para **respaldo de archivos**. El video y las fotos van por **Immich** (línea de tiempo, miniaturas, respaldo móvil). Conviven sin duplicar datos con *External Library* (Immich) y *External Storage* (Nextcloud).

## Alternativas consideradas
Todo en Nextcloud; todo en Immich.

## Consecuencias
+ Cada herramienta en lo que hace mejor. − Dos servicios que mantener; Immich exige Docker y un LXC dedicado.
