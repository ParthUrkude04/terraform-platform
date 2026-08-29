\# Compute Module



This module creates an EC2 instance.



\## Inputs



\- AMI ID

\- Instance type

\- Subnet ID

\- Name



\## Usage



```hcl

module "compute" {

&#x20; source = "./modules/compute"



&#x20; ami\_id        = "AMI\_ID"

&#x20; instance\_type = "t2.micro"

&#x20; subnet\_id     = module.networking.public\_subnet\_ids\[0]

&#x20; name          = "terraform-platform-ec2"

}

