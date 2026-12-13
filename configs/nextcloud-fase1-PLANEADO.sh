#!/usr/bin/env bash
# ⚠️ PLANEADO — NO EJECUTADO (salvo serverid). Hardening de Nextcloud (CT 111).
cd /var/www/nextcloud
sudo -u www-data php occ config:system:set memcache.local --value='\OC\Memcache\APCu'
sudo -u www-data php occ config:system:set default_phone_region --value="CO"
sudo -u www-data php occ config:system:set maintenance_window_start --type=integer --value=3
sudo -u www-data php occ config:system:set serverid --type=integer --value=1      # ya aplicado
sudo -u www-data php occ db:add-missing-indices
sudo -u www-data php occ maintenance:repair --include-expensive
# /etc/php/8.5/apache2/conf.d/99-nextcloud.ini:  memory_limit = 512M ; opcache.interned_strings_buffer = 16
# Recorte de apps: ver docs/etapas/etapa-07-seguridad-y-hardening.md
