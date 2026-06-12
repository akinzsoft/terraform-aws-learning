# Terraform AWS Learning Project

A hands-on Infrastructure as Code (IaC) project built while learning Terraform from scratch,
deploying real AWS infrastructure using best practices.

## Project Overview

This project provisions a production-grade S3 bucket on AWS using Terraform, covering
core Terraform concepts including providers, variables, resources, outputs, state management,
and the full plan/apply workflow.

## What is Terraform?

Terraform is an Infrastructure as Code tool that lets you describe your cloud infrastructure
in code (`.tf` files) and then automatically creates, updates, or deletes resources on AWS
to match your configuration. Instead of clicking around the AWS console manually, you write
code and Terraform handles the rest.

**Key principle — Idempotency:** You can run `terraform apply` 100 times and if nothing
changed in your code, nothing changes on AWS. Terraform only acts on differences.

---

## Prerequisites

- Ubuntu 22.04+ (or any Linux distribution)
- Terraform v1.6+
- AWS CLI v2+
- An AWS account with an IAM user configured for programmatic access

### Installation

**Terraform:**
```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt-get install terraform -y
```

**AWS CLI:**
```bash
sudo apt install awscli -y
```

**Configure AWS credentials:**
```bash
aws configure
# Enter your IAM user Access Key ID, Secret Access Key, region (eu-west-2), and output format (json)
```

**Verify connection:**
```bash
aws sts get-caller-identity
```

---

## Project Structure

```
terraform-learning/
├── providers.tf        # AWS provider and Terraform version configuration
├── variables.tf        # Input variable declarations
├── main.tf             # Core infrastructure resources
├── outputs.tf          # Output value declarations
├── .gitignore          # Excludes sensitive and generated files
└── README.md           # This file
```

---

## Infrastructure Built

### S3 Bucket (`aws_s3_bucket`)
The core storage resource. An S3 bucket is AWS's object storage service — used for storing
files, hosting static websites, data pipelines, backups, and much more.

- **Bucket name:** `tf-learning-bucket-2026`
- **Region:** `eu-west-2` (AWS London)
- **Tags:** Environment, Project, ManagedBy, Owner, Name

### Versioning (`aws_s3_bucket_versioning`)
Keeps a full history of every file uploaded to the bucket. If a file is overwritten or
deleted, previous versions are retained and can be restored. Critical for data recovery
and compliance in financial services.

```hcl
versioning_configuration {
  status = "Enabled"
}
```

### Public Access Block (`aws_s3_bucket_public_access_block`)
A hard security override that prevents the bucket from ever being made publicly accessible,
even if a developer accidentally misconfigures a bucket policy. All four settings are
enabled for maximum protection.

```
block_public_acls       = true
block_public_policy     = true
ignore_public_acls      = true
restrict_public_buckets = true
```

### Encryption (`aws_s3_bucket_server_side_encryption_configuration`)
Explicitly configures AES-256 server-side encryption for all objects stored in the bucket.
While AWS applies this by default, declaring it explicitly ensures it is visible in code
for security audits and compliance requirements.

- Algorithm: `AES256`
- Bucket key enabled: `true` (reduces KMS API calls by up to 99%, saving cost)

### Lifecycle Rules (`aws_s3_bucket_lifecycle_configuration`)
Automatically manages objects over time to optimise storage costs. As files age and are
accessed less frequently, they are moved to progressively cheaper storage tiers.

```
Day 0   → STANDARD        (frequent access, full price)
Day 30  → STANDARD_IA     (infrequent access, ~40% cheaper)
Day 90  → GLACIER_IR      (archive tier, ~70% cheaper)

Old versions → deleted after 30 days
```

---

## Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `aws_region` | string | `eu-west-2` | AWS region to deploy into |
| `project_name` | string | `tf-learning` | Name prefix for all resources |
| `environment` | string | `dev` | Deployment environment (dev/staging/prod) |

The `environment` variable uses Terraform validation to enforce only allowed values:
```hcl
validation {
  condition     = contains(["dev", "staging", "prod"], var.environment)
  error_message = "Environment must be dev, staging, or prod."
}
```

---

## Outputs

| Output | Description |
|---|---|
| `bucket_name` | The name of the S3 bucket |
| `bucket_arn` | The ARN (Amazon Resource Name) — AWS's unique identifier for the bucket |

---

## Terraform Workflow

```bash
# 1. Initialise — download providers, set up backend
terraform init

# 2. Validate — check syntax without touching AWS
terraform validate

# 3. Plan — preview changes, never touches real infrastructure
terraform plan

# 4. Apply — execute changes on AWS
terraform apply

# 5. Inspect outputs
terraform output

# 6. List managed resources
terraform state list

# 7. Tear down all resources (use with caution)
terraform destroy
```

---

## Plan Symbols

| Symbol | Meaning |
|---|---|
| `+` | Create — new resource being built |
| `~` | Update in place — existing resource being modified |
| `-` | Destroy — existing resource being deleted |

Always read the summary line before applying:
```
Plan: 1 to add, 0 to change, 0 to destroy.
```
If the destroy count is non-zero, understand why before proceeding.

---

## Key Concepts Learned

### State File (`terraform.tfstate`)
Terraform's memory. After every apply, it records everything it knows about the resources
it manages. Never manually edit this file. In production, store it remotely in S3 with
DynamoDB state locking (covered in next module).

### Idempotency
Running `terraform apply` multiple times produces the same result. Terraform only makes
changes when your code differs from reality.

### Resource References
Resources reference each other using dot notation:
```hcl
bucket = aws_s3_bucket.my_first_bucket.id
#        resource_type . local_name   . attribute
```
Terraform builds a dependency graph from these references and creates resources in the
correct order automatically.

### Variables and Interpolation
```hcl
bucket = "${var.project_name}-bucket-2026"
```
String interpolation works exactly like template literals in JavaScript.

---

## Security Notes

- Never commit `*.tfstate` files — they contain sensitive resource details in plain text
- Never commit `*.tfvars` files — they may contain secrets
- Never use the AWS root account for Terraform — always use a dedicated IAM user
- Never paste real AWS credentials anywhere (chat, email, GitHub, Slack)
- The `.terraform/` directory can be hundreds of MB — always add to `.gitignore`

---

## What's Next

- **Remote Backend** — Move state file to S3 + DynamoDB for team safety and state locking
- **VPC and Networking** — Build the network foundation (subnets, routing, security groups)
- **EC2** — Deploy compute instances inside the VPC
- **RDS** — Provision a managed database
- **IAM** — Roles, policies, and least-privilege access patterns
- **Modules** — Reusable, composable infrastructure components

---

## Author

**Ayotunde Daniel Akinwumi**  
Senior Software Engineer & Systems Architect  
Planmsys Ltd | [GitHub: akinzsoft](https://github.com/akinzsoft)

*Built as part of a structured AWS + Terraform learning programme.*
