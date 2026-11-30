resource "yandex_vpc_network" "shared_vpc" {
  name        = "${var.prefix}-shared-vpc"
  description = "Shared Services / Hub VPC"
}

resource "yandex_vpc_network" "prod_vpc" {
  name        = "${var.prefix}-prod-vpc"
  description = "Production Workloads VPC"
}

resource "yandex_vpc_gateway" "prod_nat" {
  name = "${var.prefix}-prod-nat-gw"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "prod_private_rt" {
  name       = "${var.prefix}-prod-private-rt"
  network_id = yandex_vpc_network.prod_vpc.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.prod_nat.id
  }
}

resource "yandex_vpc_subnet" "shared_a" {
  name           = "${var.prefix}-shared-subnet-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.shared_vpc.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_subnet" "shared_d" {
  name           = "${var.prefix}-shared-subnet-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.shared_vpc.id
  v4_cidr_blocks = ["10.10.2.0/24"]
}

resource "yandex_vpc_subnet" "prod_public_a" {
  name           = "${var.prefix}-prod-public-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.prod_vpc.id
  v4_cidr_blocks = ["10.30.1.0/24"]
}

resource "yandex_vpc_subnet" "prod_public_d" {
  name           = "${var.prefix}-prod-public-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.prod_vpc.id
  v4_cidr_blocks = ["10.30.2.0/24"]
}

resource "yandex_vpc_subnet" "prod_private_a" {
  name           = "${var.prefix}-prod-private-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.prod_vpc.id
  v4_cidr_blocks = ["10.30.11.0/24"]
  route_table_id = yandex_vpc_route_table.prod_private_rt.id
}

resource "yandex_vpc_subnet" "prod_private_d" {
  name           = "${var.prefix}-prod-private-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.prod_vpc.id
  v4_cidr_blocks = ["10.30.12.0/24"]
  route_table_id = yandex_vpc_route_table.prod_private_rt.id
}

resource "yandex_vpc_security_group" "prod_web_sg" {
  name        = "${var.prefix}-prod-web-sg"
  network_id  = yandex_vpc_network.prod_vpc.id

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
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "prod_db_sg" {
  name        = "${var.prefix}-prod-db-sg"
  network_id  = yandex_vpc_network.prod_vpc.id

  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = ["10.30.11.0/24", "10.30.12.0/24"]
    port           = 5432
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
