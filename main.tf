terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

#создание провайдера
provider "yandex" {
  # token = YC_TOKEN не нужны, т.к. они в переменных окружения есть
  # cloud_id = YC_CLOUD_ID
  # folder_id = YC_FOLDER_ID
  service_account_key_file = file("./authorized_key.json")
}