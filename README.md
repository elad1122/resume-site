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
| `infra/` | Terraform that creates the bucket, the CloudFront distribution and uploads the site. |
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

```bash
aws login
cd infra
terraform init
terraform plan
terraform apply
```

The `website_url` output is your live site (`https://<id>.cloudfront.net`). The first deployment takes about 5–10 minutes while CloudFront rolls out.

**Update the site:** edit files in `site/`, then run `terraform apply` again. Terraform uploads only the changed files and clears the CDN cache.

**Remove everything:** `terraform destroy`.

### Cost

For a personal site this stays inside the AWS Free Tier / credits: CloudFront's always-free tier covers 1 TB of transfer and 10M requests a month, and the S3 storage is a few hundred KB.

## Before going live

- [ ] Replace the LinkedIn placeholder link in `site/index.html` (search for `TODO`).

## Ideas for next steps

- **Custom domain:** an ACM certificate in `us-east-1` plus a Route 53 alias record, then set `aliases` and `viewer_certificate` on the distribution.
- **Deploy from CI with OIDC:** a GitHub Actions workflow that assumes an IAM role through OIDC (no stored AWS keys) and runs `terraform apply` on merge to `main`.
- **Remote state:** an S3 backend with native locking (`use_lockfile = true`); the block is ready in `infra/versions.tf`.

## Run locally

```bash
cd site
python -m http.server 8080
# open http://localhost:8080
```
