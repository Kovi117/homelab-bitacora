# ADR · Rediseño: Bazzite se reemplaza por Windows 11 + Ubuntu/Ollama sobre la misma GPU

**Estado:** Aceptada · modificada en la práctica por [ADR-011](ADR-011-ollama-en-windows.md)

## Contexto
Se quería gaming en Windows y, además, un servidor de LLMs locales que corriera cuando no se juega.

## Decisión
Dos VMs con la RTX en passthrough, **nunca encendidas a la vez**: `WindowsMain` y `vm-ia` (Ubuntu Server). Bazzite se elimina.

## Alternativas consideradas
Solo Windows con WSL2 (descartado: virtualización anidada, Ollama debe correr con Windows apagado y menos aislamiento); dejar Bazzite.

## Consecuencias
+ Aislamiento y Ollama independiente de Windows. − Cada cambio de VM es un `stop` + `start` con el riesgo del reset bug; mitigación: apagados limpios, `rombar=0` y un script de cambio.
