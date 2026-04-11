terraform {
  required_providers {
    unifi = {
      source  = "ubiquiti-community/unifi"
      version = "0.41.25"
    }
    sops = {
      source  = "carlpett/sops"
      version = "1.4.1"
    }
  }
}
