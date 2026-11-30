resource "yandex_iam_service_account" "cicd_sa" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  name      = "${var.project_prefix}-cicd-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "cicd_pusher" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  role      = "container-registry.images.pusher"
  member    = "serviceAccount:${yandex_iam_service_account.cicd_sa.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "cicd_deploy" {
  for_each  = toset(["stage", "prod"])
  folder_id = yandex_resourcemanager_folder.env[each.key].id
  role      = "editor"
  member    = "serviceAccount:${yandex_iam_service_account.cicd_sa.id}"
}

resource "yandex_iam_service_account" "k8s_sa" {
  for_each  = toset(["stage", "prod"])
  folder_id = yandex_resourcemanager_folder.env[each.key].id
  name      = "${var.project_prefix}-k8s-${each.key}-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "k8s_agent" {
  for_each  = toset(["stage", "prod"])
  folder_id = yandex_resourcemanager_folder.env[each.key].id
  role      = "k8s.clusters.agent"
  member    = "serviceAccount:${yandex_iam_service_account.k8s_sa[each.key].id}"
}

resource "yandex_resourcemanager_folder_iam_member" "k8s_puller" {
  for_each  = toset(["stage", "prod"])
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  role      = "container-registry.images.puller"
  member    = "serviceAccount:${yandex_iam_service_account.k8s_sa[each.key].id}"
}

resource "yandex_iam_service_account" "audit_sa" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  name      = "${var.project_prefix}-audit-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "audit_uploader" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  role      = "storage.uploader"
  member    = "serviceAccount:${yandex_iam_service_account.audit_sa.id}"
}

resource "yandex_resourcemanager_cloud_iam_member" "audit_viewer" {
  cloud_id = var.cloud_id
  role     = "audit-trails.viewer"
  member   = "serviceAccount:${yandex_iam_service_account.audit_sa.id}"
}
