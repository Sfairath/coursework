# Целевая группа
resource "yandex_alb_target_group" "web_tg" {
  name = "web-target-group"

  target {
    subnet_id = yandex_vpc_subnet.web_d.id
    ip_address   = yandex_compute_instance.web_1.network_interface.0.ip_address
  }

  target {
    subnet_id = yandex_vpc_subnet.web_e.id
    ip_address   = yandex_compute_instance.web_2.network_interface.0.ip_address
  }
}

# Группа бэкендов
resource "yandex_alb_backend_group" "web_bg" {
  name = "web-backend-group"

  http_backend {
    name             = "http-backend"
    port             = 80
    target_group_ids = [yandex_alb_target_group.web_tg.id]
    
    healthcheck {
      timeout  = "1s"
      interval = "2s"
      healthy_threshold   = 3
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
        host = "localhost"
      }
    }
  }
}

# HTTP роутер
resource "yandex_alb_http_router" "web_router" {
  name = "web-router"
}

# Виртуальный хост
resource "yandex_alb_virtual_host" "web_vhost" {
  name           = "web-virtual-host"
  http_router_id = yandex_alb_http_router.web_router.id

  route {
    name = "main-route"
    http_route {
      http_match {
        path {
          exact = "/"   # Только точное совпадение с "/"
        }
      }
      http_route_action {
        backend_group_id = yandex_alb_backend_group.web_bg.id
        timeout          = "60s"
      }
    }
  }
}

# Балансировщик
resource "yandex_alb_load_balancer" "web_alb" {
  name       = "web-alb"
  network_id = yandex_vpc_network.web_network.id

  allocation_policy {
    location {
      zone_id   = "ru-central1-d"
      subnet_id = yandex_vpc_subnet.web_d.id
    }
    location {
      zone_id   = "ru-central1-e"
      subnet_id = yandex_vpc_subnet.web_e.id
    }
  }

  listener {
    name = "http-listener"
    endpoint {
      address {
        external_ipv4_address {
        }
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.web_router.id
      }
    }
  }
}