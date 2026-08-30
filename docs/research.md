# Terraform Platform Research & Written Analysis

## 1. Terraform Workspaces vs Terragrunt vs Separate State Files

### 1.1 Terraform Workspaces

Terraform CLI workspaces allow multiple distinct state instances to be associated with the same Terraform configuration.

Advantages:
- Simple to create and manage.
- Reuses the same Terraform configuration.
- Useful when environments have the same infrastructure structure.
- Workspace switching can be performed with Terraform CLI commands.

Limitations:
- Workspaces use the same backend configuration.
- They are not designed for strong separation of credentials and access controls.
- Large systems can become difficult to manage when many environments and components share the same configuration.

HashiCorp recommends alternatives to CLI workspaces for complex deployments that require separate credentials and access controls.

Source:
https://developer.hashicorp.com/terraform/cli/workspaces

---

### 1.2 Terragrunt

Terragrunt is an orchestration tool that works with Terraform and helps keep infrastructure configuration DRY.

Advantages:
- Reduces repeated Terraform configuration across environments.
- Shared backend configuration can be centralized.
- Environment-specific values can be defined separately.
- Useful for managing many Terraform modules and environments.
- Can help coordinate dependencies between infrastructure units.

Limitations:
- Adds another tool and layer of configuration.
- Teams must learn both Terraform and Terragrunt.
- Debugging can become more complex because Terragrunt operates as an additional orchestration layer.

Terragrunt is particularly useful when an organization has many environments and wants to avoid repeating backend, provider, and module configuration.

Source:
https://terragrunt.com/faqs-overview

---

### 1.3 Separate State Files / Environment Directories

A separate configuration and state file can be maintained for each environment.

Example:

    modules/
      networking/
      compute/
      storage/

    dev/
      main.tf
      backend.tf

    staging/
      main.tf
      backend.tf

    production/
      main.tf
      backend.tf

Advantages:
- Stronger isolation between environments.
- Different backend configurations can be used.
- Different credentials and access controls can be applied.
- Changes to one environment have a smaller blast radius.

Limitations:
- More configuration files and directories must be maintained.
- Common configuration must be kept synchronized.
- CI/CD pipelines may require additional configuration.

HashiCorp recommends using separate directories and state files when separate environment isolation is required outside HCP Terraform/Terraform Enterprise.

Source:
https://developer.hashicorp.com/terraform/language/style

---

## 1.4 Comparison

| Approach | Blast Radius Isolation | Complexity at Scale | CI/CD Integration |
|---|---|---|---|
| Terraform Workspaces | Medium | Low to Medium | Good |
| Terragrunt | High | Medium | Good |
| Separate State Files | High | Medium | Good |

### Recommendation

Terraform workspaces are suitable for simple environments that share the same configuration and backend.

Terragrunt is useful for larger Terraform estates where configuration needs to remain DRY across many environments and modules.

Separate state files and environment configurations provide the strongest environment isolation and are appropriate when production and non-production environments require different credentials, access controls, or independent deployment boundaries.

---

# 2. OPA Policy-as-Code vs AWS Service Control Policies

## 2.1 OPA Policy-as-Code

Open Policy Agent (OPA) can evaluate Terraform plan data before infrastructure is deployed.

OPA can:
- Inspect Terraform plan JSON.
- Detect policy violations before deployment.
- Enforce organizational rules.
- Provide fine-grained policy checks.
- Be integrated into CI/CD pipelines.

For this project, OPA/conftest policies can check requirements such as:
- S3 encryption.
- Prohibited EC2 instance types.
- Security group exposure.
- Required resource tags.
- Production RDS deletion protection.

Source:
https://www.openpolicyagent.org/docs/terraform

---

## 2.2 AWS Service Control Policies

AWS Service Control Policies (SCPs) are organization-level permission guardrails.

SCPs:
- Apply centrally through AWS Organizations.
- Limit the maximum permissions available to principals in member accounts.
- Can be attached to the organization root, organizational units, or accounts.
- Do not grant permissions themselves.
- Operate as a permission boundary for member accounts.

Source:
https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html

---

## 2.3 Key Differences

| Feature | OPA / Conftest | AWS SCP |
|---|---|---|
| Main purpose | Validate infrastructure configuration | Limit AWS permissions |
| Evaluation point | Terraform plan / configuration | AWS authorization |
| Primary input | Terraform plan JSON or configuration | AWS API authorization request |
| Scope | Infrastructure changes in CI/CD | AWS Organizations member accounts |
| Example | Reject unencrypted S3 bucket | Deny use of a restricted AWS service |
| Grants permissions? | No | No |
| Prevents deployment? | Yes, when CI/CD gate fails | Yes, when AWS authorization is denied |
| Best use | Infrastructure policy validation | Organization-wide permission guardrails |

---

## 2.4 How They Complement Each Other

OPA and SCPs solve different governance problems.

OPA can detect that a Terraform plan violates an infrastructure rule before deployment.

An SCP provides an additional organization-level safety boundary that limits what principals in member accounts can actually perform.

Therefore, using both provides defense in depth:

Terraform code
        ↓
OPA / Conftest
        ↓
CI/CD approval
        ↓
Terraform Apply
        ↓
AWS Organizations SCP
        ↓
AWS resources

OPA provides preventive policy validation during the infrastructure delivery process, while SCPs provide centralized permission guardrails at the AWS organization level.

---

# 3. Conclusion

Terraform workspaces provide a simple way to maintain multiple states from one configuration, while Terragrunt and separate state configurations provide stronger approaches for larger and more isolated environments.

OPA is focused on infrastructure policy validation before deployment, whereas AWS SCPs are focused on limiting permissions across AWS Organizations.

A mature Terraform platform can use these mechanisms together to provide both CI/CD policy enforcement and organization-level AWS permission guardrails.
