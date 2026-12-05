variable "project_name" {
  description = "Prefix used for all resource names"
  type        = string
  default     = "cicd"
}

variable "image_tag" {
  description = "Tag of the locally built app image (cicd-app:<tag>). The pipeline passes the short commit SHA."
  type        = string
  default     = "local"
}

variable "app_version" {
  description = "Version string the app reports"
  type        = string
  default     = "1.0"
}

variable "external_port" {
  description = "Host port the app is published on"
  type        = number
  default     = 8080
}
