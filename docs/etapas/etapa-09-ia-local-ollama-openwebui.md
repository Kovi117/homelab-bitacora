# Etapa 9 · IA local: Ollama + Open WebUI + Caddy

## Objetivo
Un servidor de LLMs locales con la RTX, con interfaz web, HTTPS y el menor número posible de puertos expuestos.

## Montaje (VM 103 `vm-ia`)
1. **Ubuntu Server 26.04** sin snaps (): Ollama no es un snap y los snaps extra solo agregan superficie.
2. **Driver:** `nouveau` en blacklist y `ubuntu-drivers install`. Resultado: **NVIDIA 595.99.02 con CUDA 13.2** y 12 GB de VRAM ().
3. **Ollama 0.40.12** con el script oficial, como servicio systemd. Prueba con `llama3.2:3b`: el proceso `llama-server` ocupa unos 2.6 GB de VRAM ().
4. **Firewall:** UFW no estaba instalado (). Se instaló con política `deny incoming`, SSH permitido y el puerto 11434 restringido.
5. **Docker + Compose** y un stack con **Open WebUI** (registro cerrado, login obligatorio) y **Caddy** como reverse proxy.

## La hora de depuración
Open WebUI no alcanzaba a Ollama. Fue una cadena de causas de red, documentada en [INC-08](../incidentes/INC-08-docker-ufw-open-webui-ollama.md). Resultado final:
- Red Docker con **subred fija** `172.19.0.0/16` y bridge `br-aistack`.
- Ollama en `0.0.0.0:11434`, protegido por UFW (solo permitido desde ese bridge).
- Caddy atado a la IP de la VM (`:80` y `:443`).

## HTTPS
- Caddy con `tls internal`: emite su propia CA local y certificados para el nombre y la IP de la VM.
- `curl` desde el celular (Termux): `http://IP` responde **308** y redirige a `https://IP/` ().
- Falta instalar la CA en los dispositivos; mientras tanto el navegador muestra un aviso, que es el comportamiento esperado.
- **Pendiente:** la validación desde el navegador no llegó al servidor (ver [pendientes](../pendientes-y-roadmap.md)).

## Seguridad de la fase
- **Ollama no tiene autenticación.** Quien llegue al puerto usa los modelos. Por eso el puerto solo se abre al bridge del stack y nunca a la LAN.
- Open WebUI sí exige login con registro cerrado.
- Acceso externo solo por VPN; nunca port forwarding de 80, 443 ni 11434.

## Plan de aprendizaje (curso de IA local)
| Fase | Contenido |
|---|---|
| 1 | Cuantización (`Q4_K_M`, `Q8_0`), comandos de Ollama, parámetros (`temperature`, `top_p`, `num_ctx`), `Modelfile` |
| 2 | Reparto VRAM/RAM, KV cache, `OLLAMA_KEEP_ALIVE`, `OLLAMA_MAX_LOADED_MODELS`, `OLLAMA_NUM_PARALLEL` |
| 3 | Interfaz web segura con HTTPS y CA propia |
| 4 | Agentes y herramientas: tool calling, un agente mínimo en Python, **MCP** |
| 5 | RAG y seguridad de agentes (inyección de prompts, permisos mínimos) |

## Evolución (2026-12-12): la IA local se muda a Windows

La VM 103 `vm-ia` se eliminó y Ollama pasó a correr en Windows, en la máquina local (0.40.19, escuchando solo en `127.0.0.1:11434`). El motivo: alternar la GPU entre VMs y reconfigurar el passthrough era tedioso, y Windows necesita la RTX casi siempre. La RAM de la VM se entregó a Windows (32 GB). Ver [ADR-011](../decisiones/ADR-011-ollama-en-windows.md).

Lo aprendido en esta etapa (subred fija, reglas de UFW por bridge, HTTPS interno) sigue vigente si se retoma Open WebUI.

## Side-notes
- [VRAM, cuantización y KV cache](../notas-tecnicas.md#ollama-vram-y-cuantización)
- [Docker, bridges y UFW](../notas-tecnicas.md#docker-bridges-y-ufw)
