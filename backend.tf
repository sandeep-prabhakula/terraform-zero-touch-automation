terraform {
  backend "azurerm" {
    storage_account_name = "sandyojasstorageacc"
    key = "terraform.tfstate"
    container_name = "statecontainer"
    resource_group_name = "sandeepRG"
  }
}