output "created_service_accounts" {
  description = "Созданные субъекты ролевой модели"
  value = {
    for k, sa in yandex_iam_service_account.roles_sa : k => {
      id   = sa.id
      name = sa.name
    }
  }
}

output "assigned_iam_bindings" {
  description = "Назначенные привязки ролей"
  value       = [for k, v in yandex_resourcemanager_folder_iam_member.role_bindings : "${v.role} -> ${v.member}"]
}
