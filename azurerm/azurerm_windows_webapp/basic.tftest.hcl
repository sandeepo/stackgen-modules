variables {
  subscription_id       = "0000000-0000-0000-0000-000000000000"
  location              = "East US"
  resource_group_name   = "eerr-test-template"
  create_resource_group = "false"

  # App Service Plan
  name     = "test-webapp-123456"
  sku_name = "B1" # Basic tier as a default

  # Web App
  zip_deploy_file               = ""
  virtual_network_subnet_id     = ""
  public_network_access_enabled = true
  https_only                    = false
  always_on                     = true
  current_stack                 = "dotnet"
  current_stack_version         = "v4.0"

  # App settings and tags
  app_settings = {}
  tags         = {}
  worker_count = 2

  # Identity
  identity_ids = []
  connection_string = [{
    name  = "Database"
    type  = "SQLServer"
    value = "Server=tcp:myserver.database.windows.net,1433;Initial Catalog=mydatabase;Persist Security Info=False;User ID=myusername;Password=mypassword;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  }]
}

run "deploy_windows_webapp" {
  command = apply
  assert {
    condition     = azurerm_windows_web_app.this.name == var.name
    error_message = "The web app does not match the expected name."
  }
}
