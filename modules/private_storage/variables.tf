variable "location" {
  description = "The location for the private storage account."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group for the private storage account."
  type        = string
}

variable "storage_account_name" {
  description = "The globally unique name of the private storage account."
  type        = string
}
