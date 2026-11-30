output "folders" {
  value = { for k, v in yandex_resourcemanager_folder.env : k => v.id }
}
output "vpc_networks" {
  value = { for k, v in yandex_vpc_network.env_net : k => v.id }
}
output "shared_registry_id" {
  value = yandex_container_registry.shared_registry.id
}
