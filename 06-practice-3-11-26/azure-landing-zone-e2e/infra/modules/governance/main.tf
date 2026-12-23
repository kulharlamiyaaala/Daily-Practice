# Log Analytics Workspace (Azure Monitor Backbone)
resource "azurerm_log_analytics_workspace" "log_analytics" {
  name                = "log-${var.project_name}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = {
    Environment = var.environment
    Function    = "CentralLogging"
  }
}

# Application Insights (APM for App Service & Functions)
resource "azurerm_application_insights" "app_insights" {
  name                = "appi-${var.project_name}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.log_analytics.id
  application_type    = "web"

  tags = {
    Environment = var.environment
    Function    = "APM"
  }
}

# Action Group for Automated Alerts (Slack/Email/SMS)
resource "azurerm_monitor_action_group" "devops_alert_group" {
  name                = "ag-${var.project_name}-alerts"
  resource_group_name = var.resource_group_name
  short_name          = "DevOpsAlert"

  email_receiver {
    name          = "PrimaryAdmin"
    email_address = var.alert_email
  }
}

# FinOps: Cost Management & Billing Budget Alert
resource "azurerm_consumption_budget_resource_group" "budget" {
  name              = "budget-${var.project_name}"
  resource_group_id = var.resource_group_id
  amount            = var.monthly_budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = formatdate("YYYY-MM-01'T'00:00:00Z", timestamp())
  }

  notification {
    enabled   = true
    threshold = 80.0
    operator  = "GreaterThan"

    contact_emails = [
      var.alert_email
    ]
  }

  notification {
    enabled        = true
    threshold      = 100.0
    operator       = "GreaterThan"
    contact_emails = [
      var.alert_email
    ]
  }

  lifecycle {
    ignore_changes = [time_period]
  }
}

