variable "zone_name" {
  description = "Name of the Private DNS Zone (e.g. privatelink.blob.core.windows.net)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group where the DNS Zone is created"
  type        = string
}

variable "vnet_links" {
  description = "Map of VNets to link with this Private DNS Zone"
  type = map(object({
    vnet_id              = string
    registration_enabled = optional(bool, false)
  }))
  default = {}
}

variable "a_records" {
  description = "Map of optional static A-records to create"
  type = map(object({
    records = list(string)
    ttl     = optional(number, 300)
  }))
  default = {}
}

variable "tags" {
  description = "Tags for the DNS resources"
  type        = map(string)
  default     = {}
}

