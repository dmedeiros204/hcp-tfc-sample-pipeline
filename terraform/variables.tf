variable "environment" { type = string }
variable "name_prefix" { type = string, default = "example" }
variable "location"    { type = string, default = "canadacentral" }
variable "tags"        { type = map(string), default = {} }
variable "unique_suffix" {
  type        = string
  description = "Short unique suffix for storage account (<=24 total)"
}
