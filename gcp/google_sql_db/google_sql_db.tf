resource "google_sql_database" "this" {
  name            = var.name
  instance        = google_sql_database_instance.this.name
  deletion_policy = var.deletion_policy
}

# See versions at https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_database_instance#database_version
resource "google_sql_database_instance" "this" {
  name             = var.database_instance_name
  database_version = var.database_version
  settings {
    tier = var.tier

    #database flags
    dynamic "database_flags" {
      for_each = var.database_flags != null ? var.database_flags : []
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }


    #IP_configuration iwth either ipv4 or private network
    dynamic "ip_configuration" {
      for_each = var.ipv4_enabled || var.private_network != "" ? [1] : []
      content {
        ipv4_enabled                                  = var.ipv4_enabled
        private_network                               = var.private_network != "" ? var.private_network : null
        enable_private_path_for_google_cloud_services = var.enable_private_path_for_google_cloud_services
      }
    }
  }
  deletion_protection = var.deletion_protection

}

resource "google_sql_user" "this" {
  name     = var.user_name
  instance = google_sql_database_instance.this.name
  type     = var.user_type
  password = var.user_type == "CLOUD_IAM_USER" || var.user_type == "CLOUD_IAM_SERVICE_ACCOUNT" ? "" : var.user_password
}