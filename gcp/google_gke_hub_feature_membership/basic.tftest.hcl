variables {
  feature                           = "my-feature"
  location                          = "us-west2"
  membership                        = "my-memberhsip"
  automatic_service_mesh_management = true
  use_config_sync_auto_upgrades     = true
  git_sync_repo                     = null
  policy_controller_install_spec    = "INSTALL_SPEC_ENABLED"
}

run "test" {
  command = plan
  assert {
    condition     = google_gke_hub_feature_membership.this.feature == "my-feature"
    error_message = "google_gke_hub_feature_membership did not create correctly"
  }
}