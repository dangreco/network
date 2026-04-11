provider "sops" {}

provider "unifi" {
  api_url        = ephemeral.sops_file.secrets.data["unifi.api_url"]
  api_key        = ephemeral.sops_file.secrets.data["unifi.api_key"]
  site           = ephemeral.sops_file.secrets.data["unifi.site"]
  allow_insecure = true
}
