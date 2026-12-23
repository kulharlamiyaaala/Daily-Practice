# Deployment & Operations Guide (चरण-दर-चरण परिनियोजन मार्गदर्शिका)

यह गाइड आपको `c:\practice 5.11.26` प्रोजेक्ट को Azure Cloud में स्क्रैच से deploy और verify करने में मदद करेगी।

---

## 1. Prerequisites (शुरुआती आवश्यकताएं)

Deployment शुरू करने से पहले सुनिश्चित करें कि आपके सिस्टम पर ये टूल्स उपलब्ध हैं:
1. **Azure CLI (`az`):** Azure subscription से बात करने के लिए।
2. **Terraform (>= 1.5.0):** Infrastructure as Code (IaC) deploy करने के लिए।
3. **PowerShell 7.x या Windows PowerShell:** Scripts execute करने के लिए।
4. **Azure Permissions:**
   - Azure Subscription पर `Owner` या `Contributor` + `User Access Administrator` (RBAC role assignments के लिए)।
   - Microsoft Entra ID (Azure AD) में `Global Administrator` या `Privileged Role Administrator` (Graph API permission consent के लिए)।

---

## 2. Configuration Setup (कॉन्फ़िगरेशन सेटअप)

`terraform` फोल्डर में जाएं और example configuration copy करें:

```powershell
cd c:\practice 5.11.26\terraform
Copy-Item terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` file को ओपन करके निम्नलिखित values भरें:

```hcl
subscription_id         = "your-azure-subscription-id"
location                = "eastus"            # या আপনার পছন্দের Region (e.g., centralindia)
environment             = "prod"
batch_size              = 100                  # 100 applications scan करने के लिए
servicenow_instance_url = "https://yourinstance.service-now.com"
servicenow_auth_token   = "YWRtaW46U2VjdXJlMTIzIQ==" # Base64 encoded 'username:password'
teams_webhook_url       = "https://yourcompany.webhook.office.com/..."
alert_email_dl          = "cloudsec-alerts@yourcompany.com"
```

---

## 3. Automated One-Click Deployment (स्वचालित परिनियोजन)

हमने `scripts` डायरेक्टरी में एक automated wrapper तैयार किया है:

```powershell
cd c:\practice 5.11.26\scripts
.\deploy.ps1
```

### यह स्क्रिप्ट क्या-क्या करती है?
1. **Azure CLI Check:** Confirm करती है कि आप Azure CLI में logged in हैं।
2. **Terraform Check:** Terraform presence और syntax को validate करती है।
3. **Terraform Init:** Provider plugins (`azurerm`, `azuread`) download करती है।
4. **Terraform Apply:**
   - Resource Group `rg-appmon-prod-100` बनाती है।
   - Managed Identity `id-appmon-prod-scanner` बनाती है।
   - Microsoft Graph API पर `Application.Read.All` assign करती है।
   - Key Vault `kv-appmon-prod-100` बनाती है और secrets securely store करती है।
   - Logic App `la-appmon-prod-100` create करके workflow JSON inject करती है।
   - Log Analytics Workspace `law-appmon-prod-100` में diagnostics configure करती है।

---

## 4. Testing & Verification (परीक्षण और सत्यापन)

### Test Mock Apps बनाना
Testing के लिए production secrets के expire होने का इंतज़ार करने की ज़रूरत नहीं है! हमने एक test harness script बनाई है:

```powershell
cd c:\practice 5.11.26\scripts
.\test-mock-expiries.ps1
```
यह script Entra ID में 5 mock test applications बनाएगी:
- `TEST-APPMON-MOCK-15DAYS` (Day 15 Trigger test करने के लिए)
- `TEST-APPMON-MOCK-7DAYS`  (Day 7 Trigger test करने के लिए)
- `TEST-APPMON-MOCK-3DAYS`  (Day 3 Trigger test करने के लिए)
- `TEST-APPMON-MOCK-1DAY`   (Day 1 Critical Trigger test करने के लिए)
- `TEST-APPMON-MOCK-30DAYS` (Scope filter test करने के लिए - इसे Logic App ignore करेगा)

### Logic App को Trigger करना
1. **Azure Portal** $\rightarrow$ **Resource Groups** $\rightarrow$ `rg-appmon-prod-100` में जाएं।
2. **Logic App** (`la-appmon-prod-100`) पर click करें।
3. Top bar में **Run Trigger** $\rightarrow$ Click **Run**.
4. **Runs History** में Latest run खोलें:
   - Verify करें कि `HTTP_Get_Applications_From_Graph` Succeeded है।
   - Verify करें कि 15, 7, 3, और 1 day वाले test apps के लिए ServiceNow Incident create हुआ और Teams alert receive हुआ।
   - Verify करें कि 30-day वाला mock app ignore हुआ।

### Mock Data Cleanup
Testing पूरी होने के बाद test resources को साफ़ करने के लिए:
```powershell
.\test-mock-expiries.ps1 -Cleanup
```

---

## 5. Troubleshooting (समस्या निवारण)

| Error Code / Symptom | Root Cause | Solution |
| :--- | :--- | :--- |
| **HTTP 403 on Graph API** | Managed Identity lacks `Application.Read.All` | Run `.\scripts\grant-graph-permissions.ps1` with Global Admin account. |
| **Key Vault 403 Forbidden** | Deployer does not have `Key Vault Administrator` | Ensure the deployer has the role or check Azure Portal IAM on the Key Vault. |
| **Logic App 401 on ServiceNow** | Incorrect ServiceNow Base64 token | Update `ServiceNow-AuthToken` inside Key Vault. |
| **Teams Webhook 400 Bad Request** | Malformed JSON in Adaptive card | Verify Teams incoming connector URL allows standard Webhook payload format. |

