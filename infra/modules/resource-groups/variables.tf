variable "name" {
  description = "Azure resource group name"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "tags" {
  description = "Resource group tags"
  type        = map(string)
  default     = {}
}
