variable "rgName" {
  description = "value for resource group"
}
variable "vmName" {
  description = "value for VM name"
}
variable "location" {
  description = "value for location"
}

variable "vmsize" {
  description = "value of VM Size"
}
variable "publicIPName" {
  description = "value of public IP Name"
}
variable "ssh_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}
variable "ssh_key_path_private_key" {
  type = string
  default = "~/.ssh/id_ed25519"
}
variable "applicationOpenPort" {
  description = "Provide the port in which app should run"
}
variable "nicName" {
  description = "value for NIC of the VM"
}
variable "vnetName" {
  description = "value of vnet Name"
}
variable "ipConfig" {
  description = "value of the IP Config in NIC"
}
variable "NSGName" {
  description = "value of the NSG Name"
}