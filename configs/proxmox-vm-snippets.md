# Fragmentos de configuración de Proxmox

## GPU en passthrough (VM de gaming / Ollama)
```
hostpci0: 0000:01:00,pcie=1,rombar=0,x-vga=1     # una sola línea con All Functions
```
Para la VM de Ollama (sin pantalla): `hostpci0: 0000:01:00,pcie=1,rombar=0`.

## Disco de datos en passthrough con serial explícito (TrueNAS)
```
scsi1: /dev/disk/by-id/ata-ST2000DM008-2FR102_<SERIAL-HDD>,serial=ST2000DM008-2FR102_<SERIAL-HDD>
```

## Consola serie para TrueNAS
```
serial0: socket
vga: serial0
```

## USB por vendor:product ID
```
usb9: host=25a7:fa70          # correcto: sigue al dispositivo
usb1: host=1-3                # evitar: por puerto físico
```

## Arranque ordenado
```
startup: order=2,up=5,down=60   # VM de gaming (después de TrueNAS)
startup: order=3,up=5,down=10   # contenedores
```

## Bind mount del NFS en un CT (impide snapshots)
```
mp0: /mnt/homepool/nextcloud,mp=/mnt/nextcloud-data
```
Respaldo alternativo: `vzdump 111 --mode snapshot --compress zstd --storage local`.

## Kali desde una imagen BIOS/MBR
```
qm set 100 --bios seabios
qm set 100 --delete efidisk0
qm set 100 --boot order=scsi0
```

## VM de Windows 11 (plan)
```
bios: ovmf   machine: q35   tpmstate0: ... version=v2.0   cpu: host   cores: 8   memory: 24576
```
La GPU se añade **después** de instalar Windows y los drivers de NVIDIA.
