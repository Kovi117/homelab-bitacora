# ADR · IA local en Windows: se elimina la VM 103 y la RAM pasa a Windows

**Estado:** Aceptada el 2026-12-12

## Contexto
El plan anterior alternaba la RTX entre la VM Windows y la VM Ubuntu de Ollama ([ADR-008](ADR-008-rediseno-windows-y-ollama.md), [ADR-010](ADR-010-ia-local-open-webui-caddy-docker.md)). En la práctica, cambiar de VM y reconfigurar el passthrough de la GPU era tedioso, y Windows necesitaba la GPU la mayor parte del tiempo.

## Decisión
- Ollama corre directamente en Windows, en la máquina local, no en una VM.
- La VM 103 `vm-ia` se elimina y su RAM se entrega a la VM Windows (32 GB, `balloon: 0`).
- La RTX queda dedicada a la VM Windows mientras no se retome otra cosa.

## Alternativas consideradas
Mantener el cambio de GPU entre VMs con un script (`gpu-switch`); dejar Ollama en la VM y apagarla cada vez que se juegue.

## Consecuencias
+ Se acaba el ciclo `stop` + `start` con el riesgo del reset bug y la reconfiguración del passthrough.
+ La IA local está disponible sin apagar Windows.
− Windows debe estar encendido para usar la IA; el stack de la fase anterior (Open WebUI, Caddy) queda sin servicio.
− La memoria del host queda más ajustada: 40 GiB en uso de 46 con todo encendido (verificado el 2026-12-12).

## Notas
- Ollama en Windows (0.40.19) escucha solo en `127.0.0.1:11434`: no está expuesto a la LAN.
- Si se retoma una interfaz web (Open WebUI u otra), reaparecen los temas de [ADR-010](ADR-010-ia-local-open-webui-caddy-docker.md) y [INC-08](../incidentes/INC-08-docker-ufw-open-webui-ollama.md).
