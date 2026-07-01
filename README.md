# AWS S3 Static Website Hosting with CloudFront using Terraform

This project provisions a static website on AWS using **Terraform**. Website files are stored in a private **Amazon S3** bucket and securely delivered through **Amazon CloudFront** using **Origin Access Control (OAC)**.

## Features

- Private Amazon S3 bucket
- Amazon CloudFront distribution
- Origin Access Control (OAC)
- HTTPS enabled via CloudFront
- Infrastructure as Code using Terraform

## Project Structure

```
.
├── website/
│   ├── index.html
│   ├── error.html
│   └── style.css
├── main.tf
├── provider.tf
├── variables.tf
├── outputs.tf
└── terraform.tfvars.example
```

## Usage

```bash
terraform init
terraform plan
terraform apply
```

To remove all resources:

```bash
terraform destroy
```

## Author

**Swaraj Kawade**