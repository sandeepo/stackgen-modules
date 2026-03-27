variables {
  name                        = "my-eks"
  role_arn                    = "arn:aws:service:us-east-2:012345678911:resource-id"
  endpoint_private_access     = false
  endpoint_public_access      = true
  public_access_cidrs         = ["0.0.0.0/0"]
  subnet_ids                  = ["subnet-123456789"]
  security_group_ids          = []
  access_config               = []
  enabled_cluster_log_types   = []
  encryption_provider_key_arn = "keyarn"
  kubernetes_network_config   = []
  outpost_config              = []
  tags                        = {}
  eks_version                 = null
  region                      = "us-east-1"
}

provider "aws" {
  region = var.region
}

run "test" {
  command = plan
  assert {
    condition     = aws_eks_cluster.this.name == "my-eks"
    error_message = "The test for aws_eks did not pass."
  }
}
