#Для доступа к приватным машинам по ssh
# Bastion-хост для доступа к приватным ВМ
resource "yandex_compute_instance" "bastion" {
  name        = "bastion"
  hostname    = "bastion"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2604_lts.image_id
      type     = "network-hdd"
      size     = 20
    }
  }

  scheduling_policy { preemptible = true }

  network_interface {
    subnet_id          = yandex_vpc_subnet.web_d.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.bastion_sg.id]
  }

  metadata = {
    # user-data = file("./bastion-cloud-config.yaml") #Для предустановки ansible на bastion
    ssh-keys = "ubuntu:${file("/home/sfairath/.ssh/id_ed25519.pub")}"
    serial-port-enable = 1
  }
}