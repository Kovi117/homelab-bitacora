# Etapa 7 · Seguridad y hardening (plan definido, ejecución pausada)

## Principio
**La seguridad de los datos es la prioridad en todos los despliegues.** Todo lo que se publique fuera de la LAN debe ir detrás de una VPN y estar muy bien asegurado.

## Plan general
**Prioridades**
1. HTTPS obligatorio en todos los servicios (incluido Audiobookshelf).
2. Acceso por VPN como capa principal de exposición.
3. Autenticación fuerte y MFA.
4. Reverse proxy con renovación automática de certificados.
5. Firewall, actualizaciones, copias de seguridad y rotación de secretos.

**Fases**
1. Base y servicios.
2. TLS y certificados.
3. Acceso remoto seguro (solo VPN, headers de seguridad, cerrar el acceso directo por IP).
4. Hardening operativo (actualizaciones, permisos, respaldos, logs).

## Decisión de certificados
- Una **PKI propia** para servicios privados; los autofirmados solo para pruebas.
- Si algo se expone fuera de la VPN: certificados públicos (Let's Encrypt).
- **Ahora:** `mkcert` (Nextcloud) y `tls internal` de Caddy (IA).
- **Roadmap:** PKI completa con `step-ca`. Ver [ADR-007](../decisiones/ADR-007-seguridad-https-vpn-y-pki.md).

## Orden de trabajo acordado para Nextcloud (pausado)
1. ✅ Verificar dónde guarda los datos.
2. ⬜ Respaldo previo del CT con `vzdump` (el snapshot falla por el bind mount).
3. ⬜ Ajustes de la fase 1: `memory_limit=512M`, opcache, memcache APCu, ventana de mantenimiento, índices.
4. ⬜ Recorte de apps.
5. ⬜ Subida a 35.0.1 (requisitos verificados: PHP 8.3-8.5 y **MySQL 8.4 o superior**).
6. ⬜ HTTPS con `mkcert` + HSTS.
7. ⬜ 2FA forzado, `admin_audit` y `password_policy`.

Solo el `serverid` quedó aplicado.

## Recorte de apps (criterio)
Para «solo respaldo» se descartan: telemetría y anuncios, integraciones con terceros, Talk, Mail, ofimática, federación y apps de calendario/contactos. Se conservan: contraseñas, protección contra fuerza bruta, los tres métodos de 2FA, versiones y papelera (defensa contra borrados y ransomware), actividad y registro. El cifrado del lado del servidor se descarta a favor de **cifrado nativo de ZFS** en un dataset nuevo (decisión pendiente).

## Regla práctica que salió de la fase de IA
Docker publica puertos por iptables **antes** que UFW. Un firewall en el host no basta para los puertos que publica un contenedor: hay que publicar sobre una IP concreta. Ver [INC-08](../incidentes/INC-08-docker-ufw-open-webui-ollama.md).
