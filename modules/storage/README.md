\# Storage Module



This module creates an encrypted and versioned S3 bucket.



\## Resources



\- S3 bucket

\- S3 versioning

\- S3 server-side encryption



\## Usage



```hcl

module "storage" {

&#x20; source = "./modules/storage"



&#x20; bucket\_name = "unique-terraform-platform-bucket"

&#x20; name        = "terraform-platform-storage"

}

