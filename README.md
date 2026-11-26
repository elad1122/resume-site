# Elad Alayoff — Personal Resume Website

A fast, static resume website hosted on **AWS (S3 + CloudFront)** and provisioned entirely with **Terraform**.

```
Browser ──HTTPS──▶ CloudFront (CDN, TLS, security headers)
                       │  Origin Access Control (SigV4)
                       ▼
                  S3 bucket (private, encrypted, versioned)
```

## What's inside

| Path | Contents |
|---|---|
| `site/` | The website: plain HTML, CSS and a little JavaScript. No build step. |
| `bootstrap/` | One-time Terraform that creates the S3 bucket holding Terraform state. |
| `infra/` | Terraform that creates the website bucket, the CloudFront distribution and uploads the site. State lives in the bootstrap bucket. |
| `.github/workflows/ci.yml` | CI: `terraform fmt`, `terraform validate` and HTML validation on every push and PR. |

## Security and best practices

- **Private bucket.** Block Public Access is on, and the bucket policy only lets *this* CloudFront distribution read objects (Origin Access Control + `AWS:SourceArn` condition).
- **TLS only.** CloudFront redirects HTTP to HTTPS, and the bucket policy denies any non-TLS request.
- **Security headers** via a CloudFront response headers policy: HSTS, a strict Content-Security-Policy, `X-Frame-Options: DENY`, `nosniff` and a referrer policy.
- **Encryption and versioning** on the bucket. Old object versions expire after 30 days.
- **Cache strategy.** HTML is revalidated on every visit; assets are cached for a day; Terraform invalidates the CloudFront cache whenever a file changes.
- **Tags** on every resource through the provider's `default_tags`.

## Deploy

**Prerequisites:** Terraform ≥ 1.10, AWS CLI v2, and AWS credentials (`aws login`).

### 1. Create the remote state bucket (once)

```bash
cd bootstrap
terraform init
terraform apply
```

This creates `resume-site-tfstate-<account-id>`:
- private;
- encrypted;
- versioned, so you can roll back a bad state file;
- TLS-only;
- protected by `prevent_destroy`.

It also writes `infra/backend.hcl`. Locking uses S3 native lock files (`use_lockfile = true`), so there is no DynamoDB table.

*Optional:* move the bootstrap's own state into the bucket. In `bootstrap/versions.tf`, uncomment the `backend "s3"` block, then run:

```bash
terraform init "-backend-config=../infra/backend.hcl" -migrate-state
```

### 2. Deploy the website

```bash
cd ../infra
terraform init "-backend-config=backend.hcl"
terraform plan
terraform apply
```

> **Windows PowerShell:** keep the quotes around `-backend-config=backend.hcl`. Without them, PowerShell splits the argument at the `.` and `init` fails with "No positional arguments are expected".

If you already applied `infra` with local state before, add `-migrate-state` to the `init` command so Terraform copies the existing state into S3.

The `website_url` output is your live site (`https://<id>.cloudfront.net`). The first deployment takes about 5–10 minutes while CloudFront rolls out.

**Update the site:** edit files in `site/`, then run `terraform apply` again. Terraform uploads only the changed files and clears the CDN cache.

**Remove everything:** `terraform destroy`.

### Cost

**Budget alert:** set `budget_alert_email` in `infra/terraform.tfvars`; copy it from `terraform.tfvars.example`. The file is gitignored, so your email stays out of the repo. Terraform then creates a monthly AWS Budget, $2 by default, for CloudFront + S3.
- It excludes credits, so it shows real usage.
- It emails you at 50% and 100% of the budget, and when the forecast passes 100%.
- It's scoped by service, not by tag, because tag-based budgets need cost allocation tags. Some accounts, such as AWS-managed member accounts, can't turn those on.


For a personal site this stays inside the AWS Free Tier / credits: CloudFront's always-free tier covers 1 TB of transfer and 10M requests a month, and the S3 storage is a few hundred KB.

## Before going live

- [ ] Replace the LinkedIn placeholder link in `site/index.html` (search for `TODO`).

## Ideas for next steps

- **Custom domain:** an ACM certificate in `us-east-1` plus a Route 53 alias record, then set `aliases` and `viewer_certificate` on the distribution.
- **Deploy from CI with OIDC:** a GitHub Actions workflow that assumes an IAM role through OIDC (no stored AWS keys) and runs `terraform apply` on merge to `main`.
## Run locally

```bash
cd site
python -m http.server 8080
# open http://localhost:8080
```
