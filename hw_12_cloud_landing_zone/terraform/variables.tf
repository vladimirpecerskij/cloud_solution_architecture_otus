variable "cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "default_folder_id" {
  description = "Базовый каталог по умолчанию"
  type        = string
}

variable "default_zone" {
  description = "Зона доступности по умолчанию"
  type        = string
  default     = "ru-central1-a"
}

variable "project_prefix" {
  description = "Префикс ресурсов для нового проекта"
  type        = string
  default     = "otus-clz"
}

variable "environments" {
  description = "Каталоги сред и адресные пространства CIDR"
  type = map(object({
    description = string
    cidrs = object({
      zone_a = string
      zone_d = string
    })
  }))
  default = {
    shared = {
      description = "Shared Services: CI/CD, Container Registry, Audit Trails"
      cidrs = { zone_a = "10.10.1.0/24", zone_d = "10.10.2.0/24" }
    }
    stage = {
      description = "Staging / Pre-production environment"
      cidrs = { zone_a = "10.20.1.0/24", zone_d = "10.20.2.0/24" }
    }
    prod = {
      description = "Production environment"
      cidrs = { zone_a = "10.30.1.0/24", zone_d = "10.30.2.0/24" }
    }
  }
}
