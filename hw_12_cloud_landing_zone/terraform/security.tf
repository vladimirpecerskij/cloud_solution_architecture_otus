resource "yandex_vpc_security_group" "base_web_sg" {
  for_each   = var.environments
  folder_id  = yandex_resourcemanager_folder.env[each.key].id
  name       = "${var.project_prefix}-${each.key}-web-sg"
  network_id = yandex_vpc_network.env_net[each.key].id

  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }
  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }
  ingress {
    protocol          = "ANY"
    predefined_target = "self_security_group"
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_storage_bucket" "audit_logs" {
  folder_id = yandex_resourcemanager_folder.env["shared"].id
  bucket    = "${var.project_prefix}-audit-logs-${var.cloud_id}"
}

resource "yandex_audit_trails_trail" "cloud_trail" {
  folder_id          = yandex_resourcemanager_folder.env["shared"].id
  name               = "${var.project_prefix}-org-trail"
  service_account_id = yandex_iam_service_account.audit_sa.id

  storage_destination {
    bucket_name = yandex_storage_bucket.audit_logs.bucket
  }
  filtering_policy {
    management_events_filter {
      resource_scopes {
        resource_id   = var.cloud_id
        resource_type = "resource-manager.cloud"
      }
    }
  }
}
