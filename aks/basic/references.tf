data "http" "myip" {
  url = "https://checkip.amazonaws.com/"

  lifecycle {
    postcondition {
      condition     = self.status_code == 200 && can(cidrnetmask("${chomp(self.response_body)}/32"))
      error_message = "Public IPv4 discovery failed; refusing to configure API access."
    }
  }
}

data "azurerm_client_config" "current" {}