# Account-wide spend guard. Alerts when the forecast for the month goes over the limit.
resource "aws_budgets_budget" "total" {
  name         = "total-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.total_budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [data.aws_organizations_organization.this.master_account_email]
  }
}
