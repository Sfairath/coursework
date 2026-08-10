data "yandex_compute_image" "ubuntu_2604_lts" {
  family="ubuntu-2604-lts"  
}

# ВМ 1
resource "yandex_compute_instance" "web_1" {
  name        = "vm-1" #Имя ВМ в облачной консоли
  hostname    = "vm-1" #формирует FDQN (доменное) имя хоста, без hostname будет сгенрировано случаное имя.
  platform_id = "standard-v3"
  zone        = "ru-central1-d" #зона ВМ должна совпадать с зоной subnet

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2604_lts.image_id
      type     = "network-hdd"
      size     = 10
    }
  }

  #выключаемая ВМ
  scheduling_policy { preemptible = true }

  network_interface {
    subnet_id          = yandex_vpc_subnet.web_d.id #зона ВМ должна совпадать с зоной subnet
    security_group_ids = [yandex_vpc_security_group.private_vm_sg.id]
  }

  metadata = {
    user-data          = file("./web-cloud-config.yaml")
    # ssh-keys = "ubuntu:${file("/home/sfairath/.ssh/id_ed25519.pub")}"
    serial-port-enable = 1
  }
}

# ВМ 2
resource "yandex_compute_instance" "web_2" {
  name        = "vm-2" #Имя ВМ в облачной консоли
  hostname    = "vm-2" #формирует FDQN (доменное) имя хоста, без hostname будет сгенрировано случаное имя.
  platform_id = "standard-v3"
  zone        = "ru-central1-e" #зона ВМ должна совпадать с зоной subnet

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2604_lts.image_id
      type     = "network-hdd"
      size     = 10
    }
  }

  #выключаемая ВМ
  scheduling_policy { preemptible = true }

  network_interface {
    subnet_id          = yandex_vpc_subnet.web_e.id #зона ВМ должна совпадать с зоной subnet
    security_group_ids = [yandex_vpc_security_group.private_vm_sg.id]
  }

  metadata = {
    user-data          = file("./web-cloud-config.yaml")
    # ssh-keys = "ubuntu:${file("/home/sfairath/.ssh/id_ed25519.pub")}"
    serial-port-enable = 1
  }
}