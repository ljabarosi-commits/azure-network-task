resource "azurerm_resource_group" "rg-2" {
  name     = "dev-task"
  location = "West Europe"

  tags = {
    environment = "dev"
    purpose     = "terraform-backend"
  }
}
resource "azurerm_virtual_network" "main" {
  name                = "vnet-devops"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name
  address_space       = ["10.0.0.0/16"]

  tags = {
    Environment = var.environment
  }
}

//public subnet

resource "azurerm_subnet" "public" {
  name                 = "snet-public"
  resource_group_name  = azurerm_resource_group.rg-2.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

//private subnet

resource "azurerm_subnet" "private" {
  name                 = "snet-private"
  resource_group_name  = azurerm_resource_group.rg-2.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.2.0/24"]
}

//Public NSG

resource "azurerm_network_security_group" "public" {
  name                = "nsg-public"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name

  security_rule {
    name                       = "allow-ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Environment = var.environment
  }
}

//Private NSG

resource "azurerm_network_security_group" "private" {
  name                = "nsg-private"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name

  tags = {
    Environment = var.environment
  }
}

//Public subnet association

resource "azurerm_subnet_network_security_group_association" "public" {
  subnet_id                 = azurerm_subnet.public.id
  network_security_group_id = azurerm_network_security_group.public.id
}

//Private subnet association

resource "azurerm_subnet_network_security_group_association" "private" {
  subnet_id                 = azurerm_subnet.private.id
  network_security_group_id = azurerm_network_security_group.private.id
}

//public ip
resource "azurerm_public_ip" "vm" {
  name                = "pip-vm-devops"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
  }
}

//Add Network Interface (NIC)

resource "azurerm_network_interface" "vm" {
  name                = "nic-vm-devops"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.public.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm.id
  }

  tags = {
    Environment = var.environment
  }
}

//Add the Linux VM

resource "azurerm_linux_virtual_machine" "main" {
  name                = "vm-devops"
  location            = azurerm_resource_group.rg-2.location
  resource_group_name = azurerm_resource_group.rg-2.name
  size                = "Standard_D2ads_v7"

  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.vm.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
  }
}


