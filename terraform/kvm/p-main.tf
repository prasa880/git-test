terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.7.6"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

# Base image
resource "libvirt_volume" "ubuntu_base" {
  name   = "ubuntu-base.qcow2"
  pool   = "default"
  source = "/home/images/ubuntu24.04-1.qcow2"
  format = "qcow2"
}

# VM disk cloned from base image
resource "libvirt_volume" "vm_disk" {
  name           = "vm1.qcow2"
  pool           = "default"
  base_volume_id = libvirt_volume.ubuntu_base.id
  format         = "qcow2"
}


# Create VM
resource "libvirt_domain" "vm" {
  name   = "vijay-vm-docker"
  memory = 3024
  vcpu   = 2

  disk {
    volume_id = libvirt_volume.vm_disk.id
  }

  network_interface {
    network_name   = "default"
    wait_for_lease = true
  }


  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }

  graphics {
    type           = "vnc"
    listen_type    = "address"
    listen_address = "0.0.0.0"
  }
}

# Output VM IP
output "vm_ip" {
  value = libvirt_domain.vm.network_interface[0].addresses
}
