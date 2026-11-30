data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_instance_group" "app_ig" {
  folder_id          = yandex_resourcemanager_folder.infra_prod.id
  name               = "${var.project_prefix}-app-ig"
  service_account_id = yandex_iam_service_account.ig_sa.id

  instance_template {
    platform_id = "standard-v3"
    resources {
      cores         = 2
      memory        = 4
      core_fraction = 100
    }
    boot_disk {
      mode = "READ_WRITE"
      initialize_params {
        image_id = data.yandex_compute_image.ubuntu.id
        size     = 15
        type     = "network-ssd"
      }
    }
    network_interface {
      network_id = yandex_vpc_network.main_vpc.id
      subnet_ids = [yandex_vpc_subnet.app_a.id, yandex_vpc_subnet.app_d.id]
    }
    metadata = {
      user-data = "#cloud-config\nruncmd:\n  - python3 -m http.server 8080 &\n"
    }
  }

  scale_policy {
    auto_scale {
      min_zone_size          = 1
      max_size               = 6
      initial_size           = 2
      measurement_duration   = 60
      warmup_duration        = 60
      stabilization_duration = 120
      cpu_utilization_target = 70.0
      custom_rule {
        rule_type   = "UTILIZATION"
        metric_type = "GAUGE"
        metric_name = "app.requests_per_second"
        target      = 500
      }
    }
  }

  allocation_policy {
    zones = ["ru-central1-a", "ru-central1-d"]
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 1
  }

  health_check {
    interval            = 5
    timeout             = 3
    healthy_threshold   = 2
    unhealthy_threshold = 2
    http_options {
      port = 8080
      path = "/"
    }
  }

  application_load_balancer {
    target_group_name = "${var.project_prefix}-app-tg"
  }
}

resource "yandex_mdb_postgresql_cluster" "main_db" {
  folder_id   = yandex_resourcemanager_folder.infra_prod.id
  name        = "${var.project_prefix}-pg-cluster"
  environment = "PRODUCTION"
  network_id  = yandex_vpc_network.main_vpc.id

  config {
    version = 15
    resources {
      resource_preset_id = "s2.micro"
      disk_type_id       = "network-ssd"
      disk_size          = 20
    }
  }

  host {
    zone      = "ru-central1-a"
    subnet_id = yandex_vpc_subnet.db_a.id
  }
  host {
    zone      = "ru-central1-d"
    subnet_id = yandex_vpc_subnet.db_d.id
  }
}
