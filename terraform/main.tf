# Shared network so the app can reach Redis by container name
resource "docker_network" "app" {
  name   = "${var.project_name}-net"
  driver = "bridge"
}

# Persistent storage for Redis data
resource "docker_volume" "redis_data" {
  name = "${var.project_name}-redis-data"
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

# Container 1: Redis (not published to the host, only reachable on the network)
resource "docker_container" "redis" {
  name    = "${var.project_name}-redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"
  command = ["redis-server", "--appendonly", "yes"]

  networks_advanced {
    name = docker_network.app.name
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "5s"
    timeout  = "3s"
    retries  = 5
  }
}

# Container 2: the Flask app. The image is built by the pipeline (docker build)
# before Terraform runs, so Terraform just deploys it by name.
resource "docker_container" "app" {
  name    = "${var.project_name}-app"
  image   = "cicd-app:${var.image_tag}"
  restart = "unless-stopped"

  env = [
    "REDIS_HOST=${docker_container.redis.name}",
    "REDIS_PORT=6379",
    "APP_VERSION=${var.app_version}",
  ]

  ports {
    internal = 5000
    external = var.external_port
  }

  networks_advanced {
    name = docker_network.app.name
  }

  depends_on = [docker_container.redis]
}
