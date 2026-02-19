# AWS Terraform Bootstrap

Bootstrap the Terraform state backend in your own AWS account: an S3 bucket for state storage and a DynamoDB table for state locking. Use this once per account/region so your other Terraform projects can use remote state safely.

## What gets created

- **S3 bucket** – Terraform state storage with versioning, encryption (KMS), and a policy that denies non-HTTPS access
- **DynamoDB table** – State locking to prevent concurrent runs from corrupting state

This module uses **local state** (no `backend` block) so you can run it without an existing backend.

---

## Prerequisites

### 1. Terraform

Install Terraform (1.x):

- **macOS (Homebrew):** `brew install terraform`
- **Linux:** [Download](https://developer.hashicorp.com/terraform/downloads) and unzip into your `PATH`
- **Windows:** [Download](https://developer.hashicorp.com/terraform/downloads) or use Chocolatey: `choco install terraform`

Verify:

```bash
terraform version
```

### 2. AWS credentials

You need credentials that can create S3 buckets and DynamoDB tables in the target account/region.

**Option A – AWS CLI (recommended)**

1. Install the [AWS CLI](https://aws.amazon.com/cli/).
2. Configure credentials:

   ```bash
   aws configure
   ```

   Enter your Access Key ID, Secret Access Key, and default region (e.g. `ap-southeast-2`).

**Option B – Environment variables**

```bash
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="ap-southeast-2"
```

**Option C – IAM role** (e.g. on EC2/ECS/Lambda)

No extra config if the role already has the required permissions.

Verify access:

```bash
aws sts get-caller-identity
```

---

## Quick start (with Task)

If you use [Task](https://taskfile.dev/) (`brew install go-task` or see [installation](https://taskfile.dev/installation/)):

1. **Clone and enter the repo**

   ```bash
   git clone <this-repo-url>
   cd aws-terraform-bootstrap
   ```

2. **Check prerequisites**

   ```bash
   task prereqs
   ```

3. **Bootstrap**

   ```bash
   task init
   task plan    # review changes
   task apply   # confirm at the prompt
   ```

Other tasks: `task validate`, `task fmt`, `task apply:auto` (no prompt), `task destroy`.

---

## Quick start (without Task)

1. **Clone and enter the repo**

   ```bash
   git clone <this-repo-url>
   cd aws-terraform-bootstrap
   ```

2. **Ensure Terraform and AWS credentials are set up** (see [Prerequisites](#prerequisites)).

3. **Initialize Terraform**

   ```bash
   terraform init
   ```

4. **Review the plan**

   ```bash
   terraform plan
   ```

   To pass custom values:

   ```bash
   terraform plan -var="project_name=myapp" -var="region=us-east-1"
   ```

   Or use a `terraform.tfvars` file (see [Customization](#customization)); it is in `.gitignore` and not committed.

5. **Apply**

   ```bash
   terraform apply
   ```

   Type `yes` when prompted.

---

## Customization

Variables (with defaults) in `variables.tf`:

| Variable            | Default              | Description                          |
|---------------------|----------------------|--------------------------------------|
| `project_name`      | `"x"`                | Prefix for bucket and DynamoDB name  |
| `region`            | `"ap-southeast-2"`   | AWS region                           |
| `env`               | `"prd"`              | Environment (e.g. dev, stg, prd)     |
| `state_bucket_name` | `"terraform-state"`  | Base name for the S3 bucket          |
| `locks_table_name`  | `"terraform-state-locks"` | Base name for the DynamoDB table |

Override via:

- **File:** create `terraform.tfvars` in the repo root (do not commit if it contains secrets):

  ```hcl
  project_name = "xcelerateit"
  region       = "us-east-1"
  env          = "prd"
  ```

- **Command line:**  
  `terraform plan -var="project_name=xcelerateit" -var="region=us-east-1"`

---

## Using the backend in other projects

After bootstrap, add a `backend "s3"` block to your other Terraform configs and run `terraform init` (and migrate state if you had local state):

```hcl
terraform {
  backend "s3" {
    bucket         = "xcelerateit-terraform-state-prd"   # match the created bucket name
    key            = "my-project/terraform.tfstate"
    region         = "ap-southeast-2"
    dynamodb_table = "xcelerateit-terraform-state-locks-prd"
  }
}
```

Bucket and table names follow: `{project_name}-{state_bucket_name}-{env}` and `{project_name}-{locks_table_name}-{env}`.

---

## Destroying the bootstrap resources

To remove the S3 bucket and DynamoDB table:

- **With Task:** `task destroy`
- **With Terraform:** `terraform destroy`

Ensure no other Terraform projects are using this backend before destroying.
