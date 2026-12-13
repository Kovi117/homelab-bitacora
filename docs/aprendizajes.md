# Aprendizajes

## Diagnóstico
1. **Mira los dos lados.** El log del guest muestra el síntoma; la causa puede estar en el host antes de que el guest exista.
2. **Una causa no excluye a otra.** El problema de la GPU tenía tres causas apiladas; cada arreglo parcial parecía no funcionar.
3. **Un solo arranque estable no es prueba.** El patrón era «funciona un tiempo y se degrada».
4. **Los contadores cuentan la verdad.** Los `0 pkts` de una regla de firewall dijeron más que cualquier hipótesis.
5. **Desconfía de tus pruebas.** Un dongle defectuoso había estado contaminando los experimentos.
6. **Los números repetidos con frecuencia sospechosa merecen atención** (un reset cada 1-3 segundos).
7. **Una ISO distinta que arranca descarta la plataforma** y apunta al medio.

## Virtualización y GPU
- El passthrough de una GeForce funciona, pero el reset entre VMs es su talón de Aquiles. Un corte de energía completo la deja limpia; un reset por software no siempre.
- Bloquea los drivers del host (`blacklist`) en vez de confiar en que `vfio-pci` llegará primero.
- Mapea USB por vendor:product ID y evita entradas duplicadas.
- Instala Windows con display virtual antes de activar el passthrough.

## Almacenamiento
- Ajustar propiedades de ZFS por dataset es mucho más barato que recrear un pool.
- Declara el `serial=` al pasar un disco entero.
- Un bind mount impide los snapshots de LXC: planifica respaldos con `vzdump`.
- Verifica **dónde** guarda los datos una aplicación antes de usarla.

## Redes y contenedores
- Cada red de Compose crea su propio bridge. Fija subred y nombre cuando haya reglas del host que dependan de ellos.
- `host.docker.internal` no siempre apunta donde crees.
- UFW no protege los puertos que publica Docker.
- Siempre `curl --max-time`.

## Seguridad
- Ollama no tiene autenticación: el aislamiento de red es su única defensa.
- Reduce la superficie: decenas de apps de Nextcloud que no se usan son riesgo sin beneficio.
- La CA de `mkcert` es una llave maestra: guárdala fuera del servidor.
- El cifrado del lado del servidor de Nextcloud se descarta; mejor cifrado nativo de ZFS.

## Proceso
- Documentar mientras se avanza (un manual y un traspaso al día) permitió retomar el trabajo sin perder contexto.
- Un malentendido de nombres («otro disco») casi lleva a destruir un pool sin necesidad: confirmar siempre qué recurso físico es.
- Pausar con criterio: el hardening quedó en pausa para terminar primero el rediseño.
