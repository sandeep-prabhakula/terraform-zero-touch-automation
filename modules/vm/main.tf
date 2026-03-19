provider "azurerm" {
  features {
    
  }
}

resource "azurerm_virtual_network" "exampleVnet"{
  name = var.vnetName
  location = var.location
  resource_group_name = var.rgName
  address_space = ["10.0.0.0/16"]

}
resource "azurerm_public_ip" "examplePublicIP" {
  name = var.publicIPName
  resource_group_name = var.rgName
  location = var.location
  allocation_method = "Static"
}
resource "azurerm_subnet" "internalSubnet" {
  name = "internal"
#   ------ below line created race condition while creating the Virtual net and Subnet-----
# RaceCondition: waiting for the task to complete by two resources.
#   virtual_network_name = var.vnetName  
# ------ XXXXXX------ #
  virtual_network_name = azurerm_virtual_network.exampleVnet.name 
  resource_group_name = var.rgName
  address_prefixes = ["10.0.2.0/24"]
}

resource "azurerm_network_interface" "networkInterface2" {
  name= var.nicName
  resource_group_name = var.rgName
  location = var.location
  
  ip_configuration {
    name = var.ipConfig
    subnet_id = azurerm_subnet.internalSubnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.examplePublicIP.id
  }
}
resource "azurerm_network_security_group" "exampleNSG" {
  name = var.NSGName
  resource_group_name = var.rgName
  location = var.location
  
  security_rule = [  
    {
      name = "SSH"
      priority = 100
      access = "Allow"
      protocol = "*"
      direction = "Inbound"
      destination_port_range = "22"
      source_address_prefix = "*"
      source_port_range = "*"
      destination_address_prefix = "*"
      description = "Allow App Port"
      source_port_ranges = []
      destination_port_ranges = []
      source_address_prefixes = []
      destination_address_prefixes = []
      source_application_security_group_ids = []
      destination_application_security_group_ids = []
    },
    {
      name = "AllowAppInbound"
      priority = 110
      access = "Allow"
      protocol = "*"
      direction = "Inbound"
      destination_port_range = var.applicationOpenPort
      source_address_prefix = "*"
      source_port_range = "*"
      destination_address_prefix = "*"
      description = "Allow App Port"
      source_port_ranges = []
      destination_port_ranges = []
      source_address_prefixes = []
      destination_address_prefixes = []
      source_application_security_group_ids = []
      destination_application_security_group_ids = []
    }
  ]

}
resource "azurerm_network_interface_security_group_association" "nicWithNSG" {
  network_interface_id = azurerm_network_interface.networkInterface2.id
  network_security_group_id = azurerm_network_security_group.exampleNSG.id
}
resource "azurerm_linux_virtual_machine" "exampleVM1" {
  name = var.vmName
  resource_group_name = var.rgName
  location = var.location
  network_interface_ids = [azurerm_network_interface.networkInterface2.id]
  size = var.vmsize #"Standard_B2as_v2"
  admin_ssh_key {
    username   = "adminuser"
    public_key = file(pathexpand(var.ssh_key_path))
  }
  admin_username = "adminuser"
  os_disk {
    caching = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  connection {
    type = "ssh"
    user = "adminuser"
    private_key = file(pathexpand(var.ssh_key_path_private_key))
    host = self.public_ip_address
  }
  provisioner "file" {
    source = "app.py"
    destination = "/home/adminuser/app.py"
  }
  provisioner "remote-exec"  {
    inline = [ 
      "export DEBIAN_FRONTEND=noninteractive", 
      # doesnot show user interative screens
      # Edits the configuration file for needrestart
      # It changes the setting to "a", which stands for Automatic
      # It tells the system: "If a service needs to restart after an update, just do it. Don't ask me."
      "sudo sed -i 's/#$nrconf{restart} = .*/$nrconf{restart} = \"a\";/' /etc/needrestart/needrestart.conf || true",
      "sudo apt-get update",
      "sudo apt-get install -y -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' python3-pip",
      "mkdir -p /home/adminuser/my-app",
      "mv /home/adminuser/app.py /home/adminuser/my-app/app.py",
      
      "cd /home/adminuser/my-app",
      "sudo pip3 install flask",
      # nohup -> NoHangUP even after ssh is terminated
      # > app.log 2>&1 Redirects all output and errors into a file called app.log so you can debug it later.
      # & is used to run as the background task
      "nohup sudo python3 app.py > app.log 2>&1 &",
      # Sleep: Pauses the script for 2 seconds. This gives the background process just enough time to initialize before Terraform closes the connection
      "sleep 2"
    ]
  }
}
