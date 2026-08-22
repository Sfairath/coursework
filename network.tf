#Сеть для web-серверов
resource "yandex_vpc_network" "web_network" {
  name = "web"
}

#Подсеть в зоне ru-central-d
resource "yandex_vpc_subnet" "web_d" {
  name = "subnet-d"
  v4_cidr_blocks = ["10.0.1.0/24"]
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.web_network.id
  route_table_id = yandex_vpc_route_table.nat_route.id
}

#Подсеть в зоне ru-central-e
resource "yandex_vpc_subnet" "web_e" {
  name = "subnet-e"
  v4_cidr_blocks = ["10.0.2.0/24"]
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.web_network.id
  route_table_id = yandex_vpc_route_table.nat_route.id
}

#Настройки для bastion
resource "yandex_vpc_security_group" "bastion_sg" {
  name        = "bastion-sg"
  description = "Разрешает SSH доступ к Bastion-хосту из интернета"
  network_id  = yandex_vpc_network.web_network.id

  ingress {
    description    = "SSH from Internet"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "Разрешаем любой исходящий трафик"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

#Группа безопасности для приватных ВМ
resource "yandex_vpc_security_group" "private_vm_sg" {
  name        = "private-vm-sg"
  description = "Разрешает SSH только с Bastion-хоста и HTTP от ALB"
  network_id  = yandex_vpc_network.web_network.id

  # SSH только с Bastion-хоста
  ingress {
    description    = "SSH from Bastion"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["10.0.1.0/24"]  # Разрешаем SSH из всей подсети, где находится Bastion
  }

  # HTTP от Application Load Balancer
  ingress {
    description    = "HTTP from ALB"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["10.0.0.0/16"]
  }

  # Разрешаем ICMP (ping) для отладки
  ingress {
    description    = "ICMP from VPC"
    protocol       = "ICMP"
    v4_cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    description    = "Разрешаем любой исходящий трафик"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# NAT-шлюз для доступа в интернет
resource "yandex_vpc_gateway" "nat_gateway" {
  name = "nat-gateway"
  shared_egress_gateway {}
}

# Маршрут через NAT-шлюз для всех приватных подсетей
resource "yandex_vpc_route_table" "nat_route" {
  name       = "nat-route"
  network_id = yandex_vpc_network.web_network.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id = yandex_vpc_gateway.nat_gateway.id
  }
}