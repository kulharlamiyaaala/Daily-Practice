variable "private_endpoint_name" {
  description = "Name of the Private Endpoint"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group for the Private Endpoint"
  type        = string
}

variable "location" {
  description = "Azure region for the Private Endpoint"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the Private Endpoint NIC will be created"
  type        = string
}

variable "target_resource_id" {
  description = "Resource ID of the target service (e.g. Storage Account ID)"
  type        = string
}

variable "subresource_names" {
  description = "List of subresource names (e.g. ['blob'])"
  type        = list(string)
  default     = ["blob"]
}

variable "service_connection_name" {
  description = "Custom name for the private service connection (optional)"
  type        = string
  default     = null
}

variable "is_manual_connection" {
  description = "Whether the private endpoint connection requires manual approval"
  type        = bool
  default     = false
}

variable "static_private_ip" {
  description = "Static IP address for the Private Endpoint within the subnet CIDR (e.g. 10.124.2.4)"
  type        = string
  default     = null
}

variable "private_dns_zone_group_name" {
  description = "Name for the private DNS zone group"
  type        = string
  default     = "default-dns-zone-group"
}

variable "private_dns_zone_ids" {
  description = "List of Private DNS Zone IDs to link with the Private Endpoint"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags for the Private Endpoint"
  type        = map(string)
  default     = {}
}

