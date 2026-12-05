output "app_url" {
  description = "URL of the deployed app on the host"
  value       = "http://localhost:${var.external_port}"
}

output "app_container_name" {
  value = docker_container.app.name
}

output "redis_container_name" {
  value = docker_container.redis.name
}

output "network_name" {
  value = docker_network.app.name
}

output "volume_name" {
  value = docker_volume.redis_data.name
}
