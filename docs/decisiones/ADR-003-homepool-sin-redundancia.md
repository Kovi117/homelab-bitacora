# ADR · HomePool sin redundancia, por ahora

**Estado:** Aceptada (revisar cuando haya un segundo disco)

## Contexto
Solo hay un HDD de 2 TB. El pool nació como proyecto de aprendizaje y no tenía datos reales cuando se discutió su estructura.

## Decisión
Mantener **un solo vdev sin redundancia**; ajustar propiedades **por dataset** (`recordsize`, `atime`, `xattr`) en vez de recrear el pool. Más adelante: un segundo Barracuda 2 TB para un mirror, y un servicio de almacenamiento en la nube como respaldo externo.

## Alternativas consideradas
Destruir y recrear el pool con otra configuración (viable porque estaba vacío); crear un «pool nuevo» (no era posible: es el mismo disco).

## Consecuencias
+ Cero riesgo y cero trabajo. − Un fallo del disco pierde los datos: por eso los respaldos externos están en el roadmap.
