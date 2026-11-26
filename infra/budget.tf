# ---------------------------------------------------------------------------
# Cost guardrail: a monthly budget for the services this site runs on.
#
# Scoped by service (CloudFront + S3) rather than by the `project` tag, because
# tag-based budgets need the tag activated as a cost allocation tag, which
# isn't possible in every account (for example AWS-managed member accounts).
# Credits are excluded, so the budget shows real usage even while credits pay for it.
# ---------------------------------------------------------------------------
resource "aws_budgets_budget" "site" {
  count = var.budget_alert_email == "" ? 0 : 1

  name         = "${var.project_name}-monthly"
  budget_type  = "COST"
  limit_amount = format("%.2f", var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name   = "Service"
    values = ["Amazon CloudFront", "Amazon Simple Storage Service"]
  }

  cost_types {
    include_credit = false
    include_refund = false
  }

  # Half the budget used
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  # Budget fully used
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  # On track to go over by the end of the month
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.budget_alert_email]
  }
}
