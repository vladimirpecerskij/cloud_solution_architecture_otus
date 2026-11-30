resource "yandex_resourcemanager_folder" "core_security" {
  cloud_id    = var.cloud_id
  name        = "${var.project_prefix}-core-security"
  description = "Базовый аккаунт: безопасность, Audit Trails, биллинг"
}

resource "yandex_resourcemanager_folder" "infra_prod" {
  cloud_id    = var.cloud_id
  name        = "${var.project_prefix}-infra-prod"
  description = "Инфраструктурный аккаунт: сеть и вычисления"
}

resource "yandex_resourcemanager_folder" "ops_monitoring" {
  cloud_id    = var.cloud_id
  name        = "${var.project_prefix}-ops-monitoring"
  description = "Операционный аккаунт: мониторинг, алерты, runbooks"
}

resource "yandex_iam_service_account" "ig_sa" {
  folder_id = yandex_resourcemanager_folder.infra_prod.id
  name      = "${var.project_prefix}-ig-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_editor" {
  folder_id = yandex_resourcemanager_folder.infra_prod.id
  role      = "editor"
  member    = "serviceAccount:${yandex_iam_service_account.ig_sa.id}"
}

resource "yandex_iam_service_account" "ops_sa" {
  folder_id = yandex_resourcemanager_folder.ops_monitoring.id
  name      = "${var.project_prefix}-ops-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "ops_compute_admin" {
  folder_id = yandex_resourcemanager_folder.infra_prod.id
  role      = "compute.admin"
  member    = "serviceAccount:${yandex_iam_service_account.ops_sa.id}"
}
