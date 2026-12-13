# Pendientes y roadmap

## Inmediato
- [x] Terminar la instalación de **Windows 11** y activar el passthrough de la GPU. *(2026-12-12: la VM corre con la RTX en passthrough y Windows ya está activado, confirmado por el usuario.)*
- [ ] Verificar el arranque de **Kali** tras el cambio a SeaBIOS. *(2026-12-12: la VM está parada.)*
- [ ] Borrar `data.bak` de Nextcloud tras comprobar que todo funciona con el NFS.

## Nextcloud (pausado)
- [ ] `vzdump` del CT 111, ajustes de la fase 1, recorte de apps.
- [x] Subir a 35.0.1 (MySQL 8.4 o superior). *(Verificado el 2026-12-12: 35.0.1, sin actualización de base de datos pendiente.)*
- [ ] HTTPS con `mkcert` + HSTS, 2FA forzado, `admin_audit`, `password_policy`.

## Seguridad y red
- [ ] PKI completa con `step-ca` y reemplazar los certificados provisionales.
- [ ] VPN (Tailscale o WireGuard) para el acceso externo; **nunca** port forwarding.
- [ ] Limitar los puertos publicados por Docker con `DOCKER-USER`. *(Solo aplica si vuelve Docker al host Linux; hoy Docker corre en Windows.)*

## Almacenamiento
- [ ] Segundo Barracuda de 2 TB para un mirror de `HomePool`.
- [ ] Servicio de almacenamiento en la nube como respaldo externo.
- [ ] Decisión sobre cifrado nativo de ZFS (dataset nuevo cifrado).
- [ ] Respaldos de VMs (`vzdump` o Proxmox Backup Server).

## Servicios
- [ ] Immich (Docker en un LXC dedicado, External Library para el video de GoPro).
- [ ] Kavita (ePub), prioridad baja.

## IA local
- [ ] Fases 1 a 5 del plan de aprendizaje. *(Continúa, ahora contra Ollama en Windows.)*
- [ ] Explorar **MCP** desde opencode. *(2026-12-12: Open WebUI ya no está desplegado.)*

## En pausa o no aplican (revisado el 2026-12-12)
- [ ] Validar Open WebUI desde el navegador (HTTPS, usuario admin, registro cerrado). *(No aplica por ahora: el stack vivía en la VM 103, eliminada. Open WebUI podría reinstalarse en Windows si se quiere una interfaz web de chat, pero opencode + Ollama ya cubren el uso.)*
- [ ] Restringir la regla de UFW de 11434 al origen `172.19.0.0/16`. *(No aplica: Ollama en Windows escucha solo en `127.0.0.1`.)*
- [ ] ~~Script de cambio de GPU entre Windows y Ollama (`gpu-switch`) y prueba de 10-15 ciclos.~~ *(Descartado: la GPU queda en Windows y Ollama corre en la misma máquina. Ver ADR-011.)*
