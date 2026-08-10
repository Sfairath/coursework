# ВМ 1
resource "yandex_compute_instance" "elasticsearch_vm" {
  name        = "elasticsearch" #Имя ВМ в облачной консоли
  hostname    = "elasticsearch" #формирует FDQN (доменное) имя хоста, без hostname будет сгенрировано случаное имя.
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
    ssh-keys = "ubuntu:${file("/home/sfairath/.ssh/id_ed25519.pub")}"
    serial-port-enable = 1
  }
}

# ВМ 2
resource "yandex_compute_instance" "kibana_vm" {
  name        = "kibana" #Имя ВМ в облачной консоли
  hostname    = "kibana" #формирует FDQN (доменное) имя хоста, без hostname будет сгенрировано случаное имя.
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
    # security_group_ids = [yandex_vpc_security_group.private_vm_sg.id]
    nat = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file("/home/sfairath/.ssh/id_ed25519.pub")}"
    serial-port-enable = 1
  }
}