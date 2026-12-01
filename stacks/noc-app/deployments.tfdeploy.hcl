identity_token "aws" {
  audience = ["aws.workload.identity"]
}

deployment "mumbai_prod" {
  inputs = {
    region         = "ap-south-1"
    environment    = "prod"
    tower_site_id  = "BOM-IN-PROD-01"
    role_arn       = "arn:aws:iam::221082216446:role/indus-hcp-aws-stacks-noc"
    identity_token = identity_token.aws.jwt
  }
}

deployment "singapore_dr" {
  inputs = {
    region         = "ap-southeast-1"
    environment    = "prod"
    tower_site_id  = "SIN-DR-01"
    role_arn       = "arn:aws:iam::221082216446:role/indus-hcp-aws-stacks-noc"
    identity_token = identity_token.aws.jwt
  }
}
