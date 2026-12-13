# ADR · IA local: Ollama en el host, Open WebUI y Caddy en Docker con red fija

**Estado:** Aceptada · modificada en la práctica por [ADR-011](ADR-011-ollama-en-windows.md)

## Contexto
Se quería una interfaz web segura sin exponer la API de Ollama.

## Decisión
Ollama como servicio systemd; Open WebUI y Caddy en Docker Compose con red fija (`172.19.0.0/16`, bridge `br-aistack`); UFW abre 11434 solo en ese bridge; Caddy publica 80/443 solo sobre la IP de la VM; HTTPS interno (`tls internal`).

## Alternativas consideradas
Ollama en Docker; Open WebUI instalado con pip; exponer 11434 a la LAN.

## Consecuencias
+ La API no es accesible desde la LAN. − Depende del nombre del bridge: por eso se fijó en el compose.
