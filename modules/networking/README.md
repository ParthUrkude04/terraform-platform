\# Networking Module



This module creates the networking foundation for the Terraform platform.



\## Resources



\- VPC

\- Public subnets

\- Private subnets

\- Internet Gateway

\- NAT Gateway

\- Public route table

\- Private route table



\## Usage



```hcl

module "networking" {

&#x20; source = "./modules/networking"



&#x20; name                  = "terraform-platform"

&#x20; vpc\_cidr              = "10.0.0.0/16"

&#x20; availability\_zones    = \["ap-south-1a", "ap-south-1b"]

&#x20; public\_subnet\_cidrs   = \["10.0.1.0/24", "10.0.2.0/24"]

&#x20; private\_subnet\_cidrs  = \["10.0.11.0/24", "10.0.12.0/24"]

}

