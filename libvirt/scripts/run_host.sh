#!/bin/bash

name="local_cloud"
virt_path="/var/lib/libvirt/images"
disk="$virt_path/local_cloud.qcow2"
iso_name="debian-13.8.0-amd64-netinst.iso"
iso="$virt_path/$iso_name"
iso_url="https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/$iso_name"

# Verifica que la red NAT exista y actívala si está apagada
if ! sudo virsh -c qemu:///system net-info default >/dev/null 2>&1; then
  echo "No existe la red libvirt 'default'; hay que definirla primero." >&2
  exit 1
fi

if ! sudo virsh -c qemu:///system net-list --name | grep -Fxq default; then
  sudo virsh -c qemu:///system net-start default
fi
sudo virsh -c qemu:///system net-autostart default

# Descarga la ISO solo si falta
if [[ ! -f "$iso" ]]; then
  sudo wget -c -P "$virt_path" "$iso_url"
fi

# Crea un disco de 60 GB solo si falta
if [[ ! -f "$disk" ]]; then
  sudo qemu-img create -f qcow2 "$disk" 60G
fi

# Evita intentar redefinir un dominio ya existente
if sudo virsh -c qemu:///system dominfo "$name" >/dev/null 2>&1; then
  echo "El dominio $name ya existe. Para iniciarlo: sudo virsh -c qemu:///system start $name"
  # virsh -c qemu:///system attach-disk local_cloud $iso_url sda --type cdrom --mode readonly --live --config
  sudo virsh -c qemu:///system change-media local_cloud sda $iso --insert --live --config
  # virt-viewer --connect qemu:///system local_cloud
  exit 0
fi

sudo virt-install \
  --connect qemu:///system \
  --name "$name" \
  --memory 8192 \
  --vcpus 4 \
  --cpu host-passthrough \
  --disk "path=$disk,format=qcow2,bus=virtio" \
  --cdrom "$iso" \
  --osinfo debian13 \
  --network network=default,model=virtio \
  --graphics spice
