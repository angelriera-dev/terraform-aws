#!/bin/bash

sudo virsh -c qemu:///system shutdown local_cloud
sudo virsh -c qemu:///system destroy local_cloud
sleep 10

sudo virsh -c qemu:///system domstate local_cloud
sudo virsh -c qemu:///system domblklist local_cloud --details
sudo virsh -c qemu:///system undefine local_cloud --managed-save --snapshots-metadata
sudo rm -i /var/lib/libvirt/images/local_cloud.qcow2
