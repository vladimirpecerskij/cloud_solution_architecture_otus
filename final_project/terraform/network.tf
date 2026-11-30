resource "yandex_vpc_network" "main_vpc" {
  folder_id = yandex_resourcemanager_folder.infra_prod.id
  name      = "${var.project_prefix}-vpc"
}

resource "yandex_vpc_gateway" "nat_gw" {
  folder_id = yandex_resourcemanager_folder.infra_prod.id
  name      = "${var.project_prefix}-nat-gw"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private_rt" {
  folder_id  = yandex_resourcemanager_folder.infra_prod.id
  name       = "${var.project_prefix}-private-rt"
  network_id = yandex_vpc_network.main_vpc.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gw.id
  }
}

resource "yandex_vpc_subnet" "public_a" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-public-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.1.0/24"]
}

resource "yandex_vpc_subnet" "public_d" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-public-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.2.0/24"]
}

resource "yandex_vpc_subnet" "app_a" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-app-private-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.11.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

resource "yandex_vpc_subnet" "app_d" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-app-private-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.12.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

resource "yandex_vpc_subnet" "db_a" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-db-private-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.21.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

resource "yandex_vpc_subnet" "db_d" {
  folder_id      = yandex_resourcemanager_folder.infra_prod.id
  name           = "${var.project_prefix}-db-private-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.main_vpc.id
  v4_cidr_blocks = ["10.50.22.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}
