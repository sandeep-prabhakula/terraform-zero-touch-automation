provider "azurerm" {
  
}
# module "myStorageAccount"{
#   source = "./modules/storageaccount"
#   rgName = "sandeepRG"
#   location = "Central India"
#   storageAccName = "max33storageacc"
#   containerName = "simplylovely"
# }

module "myvirtualmachine" {
  source = "./modules/vm"
  vmName = "sandeepprabhakula"
  vmsize = "Standard_B2as_v2"
  rgName = "sandeepRG"
  location = "Central India"
  nicName = "sandeepNIC"
  vnetName = "sandeepVNet"
  ipConfig = "internal"
  publicIPName = "sandeepVMPublicIP"
  NSGName = "sandeepVMNSG"
  applicationOpenPort = "8080"
}

