output "shared_vpc_id" { value = yandex_vpc_network.shared_vpc.id }
output "prod_vpc_id"   { value = yandex_vpc_network.prod_vpc.id }
output "nat_gw_id"     { value = yandex_vpc_gateway.prod_nat.id }
