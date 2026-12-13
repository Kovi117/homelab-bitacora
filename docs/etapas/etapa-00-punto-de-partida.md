# Etapa 0 · Punto de partida y objetivos

## Situación inicial
- Una máquina de escritorio con **Windows instalado directamente sobre el hardware**, usada más de un año con la RTX 4070 Super sin problemas.
- Un HDD de 2 TB con los datos de respaldo de Windows.
- Un NVMe de 2 TB donde viviría el sistema nuevo.

> **[Completar tú]** Motivación personal de la migración: qué querías lograr con un servidor en vez de un PC de escritorio.

## Objetivos del proyecto
1. Un **escritorio de gaming en una VM** con la GPU en passthrough completo (primero Bazzite, que después sería reemplazada).
2. Una **nube personal** (almacenamiento, audiolibros, fotos y archivos) accesible desde el celular.
3. Un **laboratorio** para aprender: ZFS, virtualización, seguridad y, más adelante, IA local.
4. Prioridad transversal: **la seguridad de los datos** en cada despliegue.

## Estilo de trabajo
- Cada cambio se hizo desde la línea de comandos cuando fue posible.
- Un método iterativo: cambiar una cosa, verificar con un comando y documentar.
- Se mantuvo un manual HTML y un documento de traspaso (handoff) actualizados para poder retomar el trabajo desde cero.

## Plan de rollback
Antes de borrar nada se documentó cómo volver a Windows. Más adelante esa sección quedó **desactualizada a propósito**: el HDD ya no conserva el respaldo intacto tras reutilizarlo para ZFS.

## Side-notes
- **Por qué un solo disco para los datos:** es un laboratorio de aprendizaje. La redundancia está en el roadmap ([ADR-003](../decisiones/ADR-003-homepool-sin-redundancia.md)).
