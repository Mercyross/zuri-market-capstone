region              = "eu-west-2"
env                 = "dev"
vpc_cidr            = "10.10.0.0/16"
public_subnet_cidr  = "10.10.1.0/24"
private_subnet_cidr = "10.10.2.0/24"
instance_type       = "m7i-flex.large"
allowed_http_cidrs  = ["0.0.0.0/0"]
