variable "cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID целевого каталога для развёртывания ролевой модели"
  type        = string
}

variable "prefix" {
  description = "Префикс проекта для переиспользования шаблона"
  type        = string
  default     = "otus-rbac"
}

variable "role_matrix" {
  description = "Матрица ролей: сервисный аккаунт -> список минимально необходимых IAM-ролей"
  type = map(object({
    description = string
    roles       = list(string)
  }))
  default = {
    "platform-admin" = {
      description = "Администратор платформы: управление инфраструктурой и сетями"
      roles       = ["admin"]
    }
    "security-auditor" = {
      description = "Инженер ИБ / аудитор: просмотр ресурсов и конфигураций без права изменения"
      roles       = ["viewer", "audit-trails.viewer", "logging.reader"]
    }
    "cicd-deployer" = {
      description = "Автоматизация CI/CD: публикация образов и деплой приложений"
      roles       = ["container-registry.images.pusher", "compute.operator", "serverless.functions.admin"]
    }
    "developer" = {
      description = "Разработчик: доступ на чтение и подключение к кластерам разработки"
      roles       = ["viewer", "k8s.tunnelClusters.agent"]
    }
    "workload-k8s" = {
      description = "Сервисный аккаунт кластера и нод Kubernetes"
      roles       = ["k8s.clusters.agent", "vpc.publicAdmin", "container-registry.images.puller"]
    }
  }
}
