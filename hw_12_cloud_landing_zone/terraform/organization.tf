resource "yandex_resourcemanager_folder" "env" {
  for_each    = var.environments
  cloud_id    = var.cloud_id
  name        = "${var.project_prefix}-${each.key}"
  description = each.value.description
}

resource "yandex_container_registry" "shared_registry" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  name      = "${var.project_prefix}-registry"
}

resource "yandex_storage_bucket" "tf_state" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  bucket    = "${var.project_prefix}-tfstate-${var.cloud_id}"
  versioning {
    enabled = true
  }
}
