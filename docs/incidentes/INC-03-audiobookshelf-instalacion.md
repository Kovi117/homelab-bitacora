# INC-03 · Audiobookshelf: tres tropiezos de instalación

**Etapa:** [4](../etapas/etapa-04-servicios-lxc.md) · **Estado:** resuelto

| # | Problema | Causa | Solución |
|---|---|---|---|
| 1 | Permisos denegados al arrancar el servicio | Archivos con el propietario equivocado tras compilar como otro usuario | `chown` recursivo al usuario del servicio |
| 2 | La aplicación dejó de iniciar | `npm audit fix --force` actualizó dependencias a versiones incompatibles (se rompió el ORM, Sequelize) | Reinstalar las versiones originales; **no** usar `--force` en este proyecto |
| 3 | La web cargaba vacía | Faltaba compilar el cliente | `npm run client` antes de iniciar |

## Lección
Con software que se instala desde el código fuente, reproducir el **orden exacto** del README y no «arreglar» vulnerabilidades automáticamente sin necesidad.
