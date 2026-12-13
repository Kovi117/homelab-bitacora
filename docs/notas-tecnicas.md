# Notas técnicas (para usar como recuadros laterales)

Cada sección explica un concepto que aparece en la historia. Están pensadas para leerse de forma independiente.

## IOMMU y VFIO
El **IOMMU** es la unidad de la CPU que traduce y aísla los accesos a memoria de los dispositivos PCI. Gracias a él se puede asignar una tarjeta a una VM sin que pueda leer memoria del host. **VFIO** es el framework de Linux que entrega un dispositivo a un proceso (aquí, QEMU). Para que funcione:
- El IOMMU debe estar activo en la BIOS y el kernel.
- El dispositivo se «reclama» con el driver `vfio-pci` **en vez** del driver normal.
- El **grupo IOMMU** es la unidad mínima asignable: si en el mismo grupo hay otros dispositivos que el host necesita, el aislamiento no es seguro.

**FLR y el «reset bug».** Antes de entregar un dispositivo a otra VM hay que dejarlo limpio. El estándar PCIe define un *Function-Level Reset* (FLR) para eso. Muchas GeForce de consumo no lo implementan de forma fiable: el kernel hace un reset de bus que «termina bien» pero deja estado interno sucio. Por eso un corte de energía completo arreglaba lo que un reinicio no.

## D3cold y `disable_idle_d3`
D3cold es el estado de ahorro de energía más profundo de un dispositivo PCIe. `vfio-pci disable_idle_d3=1` impide que la GPU entre en él mientras está libre. Es una recomendación frecuente, pero aquí no era la causa.

## Above 4G Decoding
Permite que los dispositivos mapeen regiones de memoria por encima de los 4 GB. Las GPU modernas con mucha VRAM a veces lo necesitan. Aquí se activó durante el diagnóstico y no cambió nada.

## ROM BAR
Es la región donde una tarjeta expone su firmware (Option ROM). Con `rombar=0` QEMU no lo presenta al guest. Evita depender de un registro que, tras un reset incompleto, puede estar corrupto (como el *Interrupt Pin*).

## nouveau, NovaCore y GSP
- `nouveau` es el driver libre para NVIDIA. `nova_core` (NovaCore) es el nuevo driver en Rust de los kernels recientes.
- Las GPU modernas (Ada) arrancan con un procesador interno, el **GSP**, que necesita un firmware. Sin él, ambos drivers fallan al hacer *probe*.
- Aunque fallen, el intento **toca** el dispositivo. Por eso hay que bloquearlos con `blacklist` para que `vfio-pci` sea el primero y el único.

## Xid 79
Los `Xid` son códigos de error del driver propietario de NVIDIA. El **79** («GPU has fallen off the bus») significa que la tarjeta dejó de responder en el bus PCIe. Suele relacionarse con problemas físicos o eléctricos (asiento, alimentación), pero también puede ser una consecuencia de un estado de GPU corrupto.

## Ballooning y passthrough
El *ballooning* permite a Proxmox reclamar memoria a un guest. Con un dispositivo en passthrough la memoria del guest queda **fijada** (el IOMMU necesita direcciones físicas estables), así que la gráfica de Proxmox puede mostrar la memoria variable aunque no se libere realmente.

## USB passthrough
- Se puede asignar por **puerto físico** (`host=1-3`) o por **vendor:product ID** (`host=25a7:fa70`). El segundo sigue al dispositivo aunque cambie de puerto y no arrastra a otros dispositivos del mismo puerto o hub.
- Una VM con una entrada USB **duplicada** puede quedarse en el POST con CPU y RAM disparadas.
- `libusb_release_interface -99` en el log de QEMU indica que QEMU no pudo devolver una interfaz USB al host.

## ZFS: conceptos usados
- **vdev / stripe / mirror:** un pool con un solo disco es un stripe de un vdev; no hay redundancia. Un mirror guarda copias en dos discos.
- **`recordsize`:** tamaño máximo de bloque del dataset. 128K es el valor por defecto; 1M favorece archivos grandes y secuenciales. Solo afecta a los datos escritos después del cambio.
- **`atime=off`:** no escribe la fecha de último acceso en cada lectura.
- **`xattr=sa`:** guarda los atributos extendidos dentro del inodo. Desde OpenZFS 2.3 `on` equivale a `sa`.
- **`compression=lz4`:** casi gratuito; aborta rápido si el dato no se comprime.
- **Snapshots:** instantáneas de solo lectura casi instantáneas.

## Passthrough de disco y serial
Un disco pasado a una VM aparece como disco virtual. Si no se declara `serial=`, varios discos pueden mostrar el mismo serial dentro del guest y ZFS rechaza crear el pool.

## LXC sin privilegios y UID
- En un contenedor **sin privilegios** los UID se desplazan: el `root` del CT es el UID 100000 del host, y `www-data` (33) es el 100033.
- Por eso el ownership de un directorio compartido hay que aplicarlo **desde el host** con los UID desplazados.
- Un **bind mount** (carpeta del host montada en el CT) impide los snapshots de LXC; `vzdump` en modo snapshot sí funciona y lo excluye.

## NFS
`vers=3,noatime,bg,defaults`: versión 3 del protocolo, sin actualizar atime, y **`bg`**: si el servidor no responde al arrancar, el montaje se reintenta en segundo plano sin bloquear el arranque.

## Docker, bridges y UFW
- Cada red de Docker Compose crea su **propio bridge** (`br-<hash>`); `docker0` solo lo usa la red por defecto.
- **`host.docker.internal`** con `host-gateway` resuelve a la IP de `docker0`, no al gateway de la red del compose.
- **Docker publica puertos con reglas de iptables que se evalúan antes que UFW:** `ufw deny incoming` no protege un puerto publicado. Hay que publicarlo sobre una IP concreta o usar la cadena `DOCKER-USER`.
- Un contador de paquetes en `0 pkts` en una regla significa que el tráfico nunca llegó a ella.
- Se pueden fijar la subred y el nombre del bridge en el compose para que las reglas del host sean estables.

## BIOS vs UEFI en imágenes prearmadas
Las imágenes de disco ya instaladas pueden usar **BIOS/MBR** o **UEFI/GPT**. Una VM con OVMF (UEFI) no arranca una imagen MBR y cae a PXE. La tabla de particiones lo revela (`fdisk -l`): `dos` = BIOS, `gpt` + partición EFI = UEFI. El disco EFI de Proxmox con claves preinscritas también activa Secure Boot, que puede rechazar un cargador sin firmar.

## Secure Boot y los drivers de NVIDIA
Con Secure Boot activo los módulos propietarios deben estar firmados (MOK). En la VM de Ollama se dejó desactivado para evitarlo.

## HTTPS con una CA interna
- **Caddy `tls internal`:** Caddy genera su propia CA y emite certificados. Los dispositivos no confían en ella hasta que se instala el certificado raíz.
- **mkcert:** crea una CA local y certificados firmados por ella. La clave de la CA permite emitir certificados para cualquier sitio: se guarda fuera del servidor.
- **step-ca:** una autoridad completa (ACME, renovación automática, revocación); es el destino del roadmap.

## Ollama, VRAM y cuantización
- **VRAM:** es el cuello de botella real. Una RTX 4070 Super tiene 12 GB; un modelo que no cabe se reparte con la RAM del sistema y se vuelve lento.
- **Cuantización:** sufijos como `Q4_K_M` o `Q8_0` indican cuántos bits por peso usa el modelo; menos bits = menos memoria y algo menos de calidad.
- **KV cache:** memoria que crece con el contexto (`num_ctx`) además de los pesos del modelo.
- **Seguridad:** la API de Ollama **no tiene autenticación**. No debe quedar accesible fuera del bridge del stack.
