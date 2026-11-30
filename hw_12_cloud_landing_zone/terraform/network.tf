resource "yandex_vpc_network" "env_net" {
  for_each  = var.environments
  folder_id = yandex_resourcemanager_folder.env[each.key].id
  name      = "${var.project_prefix}-${each.key}-vpc"
}

resource "yandex_vpc_gateway" "nat_gw" {
  for_each  = var.environments
  folder_id = yandex_resourcemanager_folder.env[each.key].id
  name      = "${var.project_prefix}-${each.key}-nat-gw"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private_rt" {
  for_each   = var.environments
  folder_id  = yandex_resourcemanager_folder.env[each.key].id
  name       = "${var.project_prefix}-${each.key}-private-rt"
  network_id = yandex_vpc_network.env_net[each.key].id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gw[each.key].id
  }
}

resource "yandex_vpc_subnet" "subnet_a" {
  for_each       = var.environments
  folder_id      = yandex_resourcemanager_folder.env[each.key].id
  name           = "${var.project_prefix}-${each.key}-subnet-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.env_net[each.key].id
  v4_cidr_blocks = [each.value.cidrs.zone_a]
  route_table_id = yandex_vpc_route_table.private_rt[each.key].id
}

resource "yandex_vpc_subnet" "subnet_d" {
  for_each       = var.environments
  folder_id      = yandex_resourcemanager_folder.env[each.key].id
  name           = "${var.project_prefix}-${each.key}-subnet-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.env_net[each.key].id
  v4_cidr_blocks = [each.value.cidrs.zone_d]
  route_table_id = yandex_vpc_route_table.private_rt[each.key].id
}
