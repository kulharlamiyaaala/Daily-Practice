# ============================================================
# STEP 1 - Central Monitoring System
# Azure Monitor + Prometheus + Grafana + Loki + Action Groups
# ============================================================

# ── Log Analytics Workspace (Loki equivalent on Azure) ───────
resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.prefix}-law"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

# ── Azure Monitor Workspace (Prometheus-compatible) ──────────
resource "azurerm_monitor_workspace" "main" {
  name                = "${var.prefix}-amw"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  tags                = var.tags
}

# ── Grafana Dashboard ────────────────────────────────────────
resource "azurerm_dashboard_grafana" "main" {
  name                              = "${var.prefix}-grafana"
  location                          = data.azurerm_resource_group.main.location
  resource_group_name               = data.azurerm_resource_group.main.name
  sku                               = "Standard"
  grafana_major_version             = 10
  api_key_enabled                   = true
  deterministic_outbound_ip_enabled = true
  public_network_access_enabled     = true
  tags                              = var.tags

  azure_monitor_workspace_integrations {
    resource_id = azurerm_monitor_workspace.main.id
  }

  identity {
    type = "SystemAssigned"
  }
}

# Grant Grafana Monitoring Reader role
resource "azurerm_role_assignment" "grafana_monitor_reader" {
  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Monitoring Reader"
  principal_id         = azurerm_dashboard_grafana.main.identity[0].principal_id
}

# ── Application Insights (for VM + App telemetry) ────────────
resource "azurerm_application_insights" "main" {
  name                = "${var.prefix}-appinsights"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  workspace_id        = azurerm_log_analytics_workspace.main.id
  application_type    = "web"
  tags                = var.tags
}

# ── Diagnostic Settings: VMs → Log Analytics ─────────────────


# ============================================================
# STEP 2 — Alert Rules (Failed Request >=89%, Response >20s)
# ============================================================

resource "azurerm_monitor_metric_alert" "failed_requests_high" {
  name                = "${var.prefix}-alert-failed-requests"
  resource_group_name = data.azurerm_resource_group.main.name
  scopes              = [azurerm_application_insights.main.id]
  description         = "L1 Alert: Failed request rate exceeded 89% - P1 Incident"
  severity            = 0
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "requests/failed"
    aggregation      = "Count"
    operator         = "GreaterThanOrEqual"
    threshold        = 89
  }

  action {
    action_group_id = azurerm_monitor_action_group.l1_alert.id
    webhook_properties = {
      alertType = "FailedRequests"
      severity  = "P1"
    }
  }
}

resource "azurerm_monitor_metric_alert" "response_time_high" {
  name                = "${var.prefix}-alert-response-time"
  resource_group_name = data.azurerm_resource_group.main.name
  scopes              = [azurerm_application_insights.main.id]
  description         = "L1 Alert: Response time exceeded 20 seconds"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "requests/duration"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 20000
  }

  action {
    action_group_id = azurerm_monitor_action_group.l1_alert.id
    webhook_properties = {
      alertType = "ResponseTime"
      severity  = "P1"
    }
  }
}

resource "azurerm_monitor_metric_alert" "vm_cpu_high" {
  name                = "${var.prefix}-alert-vm-cpu"
  resource_group_name = data.azurerm_resource_group.main.name
  scopes              = [for vm in data.azurerm_linux_virtual_machine.backend : vm.id]
  description         = "L1 Alert: Backend VM CPU exceeded 90%"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.l1_alert.id
    webhook_properties = {
      alertType = "VMHealthCheck"
      severity  = "P1"
    }
  }
}

# ============================================================
# STEP 2 — Event Grid Topic (receives all L1 alerts)
# ============================================================

resource "azurerm_eventgrid_topic" "incident" {
  name                = "${var.prefix}-incident-topic"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  tags                = var.tags
  input_schema        = "CloudEventSchemaV1_0"

  identity {
    type = "SystemAssigned"
  }
}

# ============================================================
# STEP 2 — Action Group: fires alerts to Event Grid + email
# ============================================================

resource "azurerm_monitor_action_group" "l1_alert" {
  name                = "${var.prefix}-l1-action-group"
  resource_group_name = data.azurerm_resource_group.main.name
  short_name          = "L1Alert"
  tags                = var.tags

  webhook_receiver {
    name                    = "EventGridWebhook"
    service_uri             = azurerm_eventgrid_topic.incident.endpoint
    use_common_alert_schema = true
  }

  email_receiver {
    name          = "L1TeamEmail"
    email_address = var.l1_team_email
  }
}

# ============================================================
# STEP 3 & 4 — Logic App Workflow
# Event Grid → Logic App → ServiceNow Ticket → Approval
# ============================================================

locals {
  rca_function_url = "https://${var.prefix}-rca.azurewebsites.net/api/rca-solver"
}

resource "azurerm_resource_group_template_deployment" "logic_app_incident" {
  name                = "${var.prefix}-logic-app-incident"
  resource_group_name = data.azurerm_resource_group.main.name
  deployment_mode     = "Incremental"
  tags                = var.tags

  template_content = jsonencode({
    "$schema"      = "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#"
    contentVersion = "1.0.0.0"
    parameters     = {}
    resources = [
      {
        type       = "Microsoft.Logic/workflows"
        apiVersion = "2019-05-01"
        name       = "${var.prefix}-incident-workflow"
        location   = var.location
        identity   = { type = "SystemAssigned" }
        properties = {
          state = "Enabled"
          definition = {
            "$schema"      = "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#"
            contentVersion = "1.0.0.0"
            triggers = {
              When_Event_Grid_fires = {
                type = "Request"
                kind = "Http"
                inputs = {
                  schema = {
                    properties = {
                      alertType = { type = "string" }
                      severity  = { type = "string" }
                      details   = { type = "object" }
                    }
                  }
                }
              }
            }
            actions = {
              Parse_Alert_Body = {
                type     = "ParseJson"
                runAfter = {}
                inputs = {
                  content = "@triggerBody()"
                  schema = {
                    properties = {
                      alertType = { type = "string" }
                      severity  = { type = "string" }
                    }
                  }
                }
              }
              Create_ServiceNow_Ticket = {
                type     = "Http"
                runAfter = { Parse_Alert_Body = ["Succeeded"] }
                inputs = {
                  method = "POST"
                  uri    = "@{concat(parameters('servicenow_url'), '/api/now/table/incident')}"
                  headers = {
                    Content-Type  = "application/json"
                    Authorization = "@{parameters('servicenow_auth')}"
                  }
                  body = {
                    short_description = "@{concat('[P1] ', body('Parse_Alert_Body')?['alertType'], ' - Auto-detected by L1 Monitor')}"
                    urgency           = "1"
                    impact            = "1"
                    priority          = "1"
                    category          = "Infrastructure"
                    assignment_group  = "L2-CloudOps"
                  }
                }
              }
              Notify_Team_FYI = {
                type     = "Http"
                runAfter = { Create_ServiceNow_Ticket = ["Succeeded"] }
                inputs = {
                  method = "POST"
                  uri    = "@{parameters('email_webhook_url')}"
                  body = {
                    to      = "@{parameters('l1_team_email')}"
                    subject = "@{concat('[AUTO-FIXING] ', body('Parse_Alert_Body')?['alertType'], ' - so jao, bot sambhal lega!')}"
                    message = "@{concat('Bot auto-fix shuru - Ticket: ', body('Create_ServiceNow_Ticket')?['result']?['number'])}"
                  }
                }
              }
              Trigger_RCA_Azure_Function = {
                type = "Http"
                inputs = {
                  method = "POST"
                  uri    = "@{parameters('rca_function_url')}"
                  body = {
                    alertType  = "@{body('Parse_Alert_Body')?['alertType']}"
                    ticketId   = "@{body('Create_ServiceNow_Ticket')?['result']?['sys_id']}"
                    ticketNum  = "@{body('Create_ServiceNow_Ticket')?['result']?['number']}"
                    resourceRG = var.resource_group_name
                  }
                }
              }
              Close_ServiceNow_Ticket = {
                type     = "Http"
                runAfter = { Trigger_RCA_Azure_Function = ["Succeeded"] }
                inputs = {
                  method = "PATCH"
                  uri    = "@{concat(parameters('servicenow_url'), '/api/now/table/incident/', body('Create_ServiceNow_Ticket')?['result']?['sys_id'])}"
                  headers = {
                    Content-Type  = "application/json"
                    Authorization = "@{parameters('servicenow_auth')}"
                  }
                  body = {
                    state       = "7"
                    close_code  = "Solved (Permanently)"
                    close_notes = "@{concat('Auto-remediated. Root Cause: ', body('Trigger_RCA_Azure_Function')?['rootCause'], '. Action: ', body('Trigger_RCA_Azure_Function')?['actionTaken'])}"
                    resolved_by = "azure-automation"
                  }
                }
              }
            }
          }
          parameters = {
            servicenow_url = {
              defaultValue = var.servicenow_url
              type         = "String"
            }
            servicenow_auth = {
              defaultValue = var.servicenow_auth_header
              type         = "SecureString"
            }
            l2_team_email = {
              defaultValue = var.l2_team_email
              type         = "String"
            }
            email_webhook_url = {
              defaultValue = var.email_webhook_url
              type         = "String"
            }
            rca_function_url = {
              defaultValue = local.rca_function_url
              type         = "String"
            }
          }
        }
      }
    ]
  })
}

# ── Retrieve Logic App workflow (for Event Grid subscription URL) ─
data "azurerm_logic_app_workflow" "incident" {
  name                = "${var.prefix}-incident-workflow"
  resource_group_name = data.azurerm_resource_group.main.name
  depends_on          = [azurerm_resource_group_template_deployment.logic_app_incident]
}

data "azurerm_subscription" "current" {}

# Event Grid → Logic App subscription (STEP 3)
resource "azurerm_eventgrid_event_subscription" "to_logic_app" {
  name  = "${var.prefix}-to-logic-app"
  scope = azurerm_eventgrid_topic.incident.id

  webhook_endpoint {
    url                               = data.azurerm_logic_app_workflow.incident.access_endpoint
    max_events_per_batch              = 1
    preferred_batch_size_in_kilobytes = 64
  }

  retry_policy {
    max_delivery_attempts = 30
    event_time_to_live    = 1440
  }
}

# ============================================================
# STEP 6 — Azure Function App (RCA + Auto-Remediation)
# ============================================================

resource "azurerm_storage_account" "functions" {
  name                     = var.func_sa_name
  resource_group_name      = data.azurerm_resource_group.main.name
  location                 = data.azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

resource "azurerm_service_plan" "functions" {
  name                = "${var.prefix}-func-plan"
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = "Y1"
  tags                = var.tags
}

resource "azurerm_linux_function_app" "rca_solver" {
  name                       = "${var.prefix}-rca"
  location                   = data.azurerm_resource_group.main.location
  resource_group_name        = data.azurerm_resource_group.main.name
  service_plan_id            = azurerm_service_plan.functions.id
  storage_account_name       = azurerm_storage_account.functions.name
  storage_account_access_key = azurerm_storage_account.functions.primary_access_key
  tags                       = var.tags

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = "3.11"
    }
  }

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME              = "python"
    APPINSIGHTS_INSTRUMENTATIONKEY        = azurerm_application_insights.main.instrumentation_key
    APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.main.connection_string
    AZURE_SUBSCRIPTION_ID                 = data.azurerm_subscription.current.subscription_id
    RESOURCE_GROUP_NAME                   = var.resource_group_name
    LOG_ANALYTICS_WORKSPACE_ID            = azurerm_log_analytics_workspace.main.workspace_id
    LOG_ANALYTICS_WORKSPACE_KEY           = azurerm_log_analytics_workspace.main.primary_shared_key
    SERVICENOW_URL                        = var.servicenow_url
    SERVICENOW_AUTH                       = var.servicenow_auth_header
    BACKEND_VM_1_ID                       = data.azurerm_linux_virtual_machine.backend[0].id
    BACKEND_VM_2_ID                       = data.azurerm_linux_virtual_machine.backend[1].id
    FRONTEND_VM_1_ID                      = data.azurerm_linux_virtual_machine.frontend[0].id
    FRONTEND_VM_2_ID                      = data.azurerm_linux_virtual_machine.frontend[1].id
    POSTGRESQL_SERVER_ID                  = data.azurerm_postgresql_flexible_server.main.id
    BACKEND_LB_ID                         = data.azurerm_lb.backend.id
  }
}

# Grant Function App permission to manage VMs
resource "azurerm_role_assignment" "function_vm_contributor" {
  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = azurerm_linux_function_app.rca_solver.identity[0].principal_id
}

# Grant Function App permission to read monitoring data
resource "azurerm_role_assignment" "function_monitoring_reader" {
  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Monitoring Reader"
  principal_id         = azurerm_linux_function_app.rca_solver.identity[0].principal_id
}
