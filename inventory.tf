# inventory.tf
locals {
  bastion_ip = yandex_compute_instance.bastion.network_interface.0.nat_ip_address
  web_1_ip     = yandex_compute_instance.web_1.network_interface.0.ip_address
  web_2_ip     = yandex_compute_instance.web_2.network_interface.0.ip_address
  prometheus_ip = yandex_compute_instance.prometheus_vm.network_interface.0.ip_address
  grafana_ip   = yandex_compute_instance.grafana_vm.network_interface.0.nat_ip_address
  elasticsearch_ip = yandex_compute_instance.elasticsearch_vm.network_interface.0.ip_address
  kibana_ip    = yandex_compute_instance.kibana_vm.network_interface.0.nat_ip_address

  inventory_content = <<-EOF
    [bastion]
    bastion ansible_host=${local.bastion_ip} ansible_user=ubuntu

    [webservers]
    web-1 ansible_host=${local.web_1_ip} ansible_user=ubuntu ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q bastion"'
    web-2 ansible_host=${local.web_2_ip} ansible_user=ubuntu ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q bastion"'

    [prometheus]
    prometheus ansible_host=${local.prometheus_ip} ansible_user=ubuntu ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q bastion"'

    [elasticsearch]
    elasticsearch ansible_host=${local.elasticsearch_ip} ansible_user=ubuntu ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q bastion"'

    [grafana]
    grafana ansible_host=${local.grafana_ip} ansible_user=ubuntu

    [kibana]
    kibana ansible_host=${local.kibana_ip} ansible_user=ubuntu

    [all:vars]
    ansible_python_interpreter=/usr/bin/python3
  EOF
}

resource "local_file" "ansible_inventory" {
  depends_on = [
    yandex_compute_instance.bastion,
    yandex_compute_instance.web_1,
    yandex_compute_instance.web_2,
    yandex_compute_instance.prometheus_vm,
    yandex_compute_instance.grafana_vm,
    yandex_compute_instance.elasticsearch_vm,
    yandex_compute_instance.kibana_vm
  ]

  content  = local.inventory_content
  filename = "${path.module}/ansible/inventory.ini"
}