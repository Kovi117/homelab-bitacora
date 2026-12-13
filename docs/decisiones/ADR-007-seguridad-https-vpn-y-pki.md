# ADR · Seguridad: HTTPS, solo VPN y PKI propia (mkcert primero, step-ca después)

**Estado:** Aceptada (ejecución pausada)

## Contexto
La prioridad es la seguridad de los datos; los servicios podrían publicarse por VPN.

## Decisión
HTTPS obligatorio, acceso por VPN, MFA, reverse proxy con renovación automática y PKI interna. **mkcert** para empezar (CA local sencilla) y **step-ca** para una PKI completa más adelante.

## Alternativas consideradas
Certificados autofirmados sin CA; Let's Encrypt desde el inicio; exponer directamente con port forwarding.

## Consecuencias
+ Cifrado de extremo a extremo en la LAN. − Hay que instalar la CA en cada dispositivo; − hasta entonces el navegador avisa.
