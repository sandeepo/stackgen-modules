variables {
  name                         = "attestor"
  note_reference               = "note"
  ascii_armored_pgp_public_key = <<EOF
MuutRMIa1IkR13uKiW56csEMnbOQpn9rDqwIr5R8nlZP5h
MAU9vdm1DIv567meMqTaVZgR3w7bck2P49AO8lO5ERFpVkErtu/98y+rUy9d789l
+OPuS1NGnxI1YKsNaWJF4uJVuvQuZ1twrhCbGNtVorO2U12+cEq+YtUxj7kmdOC1
qoIRW6y0+UlAc+MbqfL0ziHDOAmcqz1GnROg
=6Bvm
EOF

  iam_roles = [
    {
      role    = "role/artifactregistry.reader"
      members = ["user:jane@example.com"]
    }
  ]
}

run "test" {
  command = plan

  assert {
    condition     = google_binary_authorization_attestor.this.name == "attestor"
    error_message = "google_binary_authorization_attestor did not create correctly"
  }
}