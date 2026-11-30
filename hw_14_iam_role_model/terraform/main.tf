# 1. Создание сервисных аккаунтов согласно ролевой матрице
resource "yandex_iam_service_account" "roles_sa" {
  for_each = var.role_matrix

  folder_id   = var.folder_id
  name        = "${var.prefix}-${each.key}"
  description = each.value.description
}

# Формируем плоский список пар (роль_аккаунта, iam_роль) для назначения прав
locals {
  iam_bindings = flatten([
    for sa_key, cfg in var.role_matrix : [
      for role in cfg.roles : {
        binding_key = "${sa_key}--${role}"
        sa_key      = sa_key
        role        = role
      }
    ]
  ])
}

# 2. Назначение IAM-ролей на каталог (принцип минимальных привилегий)
resource "yandex_resourcemanager_folder_iam_member" "role_bindings" {
  for_each = { for b in local.iam_bindings : b.binding_key => b }

  folder_id = var.folder_id
  role      = each.value.role
  member    = "serviceAccount:${yandex_iam_service_account.roles_sa[each.value.sa_key].id}"
}

# 3. Выпуск авторизованного ключа для CI/CD-аккаунта (пример интеграции с пайплайном)
resource "yandex_iam_service_account_key" "cicd_key" {
  service_account_id = yandex_iam_service_account.roles_sa["cicd-deployer"].id
  description        = "Authorized key for CI/CD pipeline"
}
