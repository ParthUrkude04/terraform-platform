# Production Terraform Apply Troubleshooting Runbook

## Scenario

A Terraform apply in the production workspace has been running for approximately 45 minutes and appears to be stuck.

No other Terraform apply is known to be running.

This runbook uses only the DynamoDB lock table and S3 Terraform state file to investigate the situation.

---

## 1. Identify the Production State

First identify the S3 object used by the production workspace.

Example:

    s3://terraform-state-bucket/production/terraform.tfstate

Do not modify the state file during the initial investigation.

---

## 2. Check the DynamoDB Lock

Open the DynamoDB table used for Terraform state locking.

Locate the lock entry associated with the production state.

The LockID identifies the Terraform state being locked.

Review the lock information, including:

- Lock ID
- Operation
- Who created the lock
- Version
- Created timestamp
- Terraform information

---

## 3. Determine Whether the Lock Is Stale

Compare the lock creation time with the current time.

If the lock has existed for approximately 45 minutes, investigate whether the Terraform operation is genuinely still running.

The existence of a lock alone does not prove that the Terraform process is stuck.

A running Terraform operation normally holds the state lock to prevent concurrent modifications.

---

## 4. Check the S3 State File

Open the production Terraform state object in the S3 bucket.

Check:

- Object existence
- Last modified time
- Object version history
- Whether a recent state version exists

Do not manually edit or delete the state file.

If versioning is enabled, previous versions can be inspected without immediately changing the current state.

---

## 5. Decision

### Case A — Lock appears active

If the DynamoDB lock is recent and the state information indicates that the operation may still be progressing:

1. Do not delete the lock.
2. Do not modify the state file.
3. Continue investigating the Terraform process outside the state system.
4. Wait for confirmation that the Terraform process has actually stopped.

### Case B — Terraform process is confirmed stopped

If the Terraform process is confirmed to have terminated unexpectedly and the DynamoDB lock is stale:

1. Record the LockID.
2. Record the lock metadata.
3. Verify that no other Terraform operation is running.
4. Remove the stale lock only after confirming that it is safe to do so.
5. Run `terraform plan` before attempting another apply.

---

## 6. State Recovery

If the current S3 state appears damaged:

1. Do not overwrite the current state immediately.
2. Review S3 object versions.
3. Identify the last known-good state version.
4. Preserve the current version for investigation.
5. Restore the known-good version according to the organization's recovery procedure.
6. Run:

    terraform plan

7. Confirm that Terraform can successfully read the restored state.

---

## 7. Final Verification

Before restarting the production deployment:

- Confirm no Terraform apply is running.
- Confirm the DynamoDB lock is no longer stale.
- Confirm the production state file is readable.
- Run `terraform plan`.
- Review all proposed changes.
- Only then proceed with `terraform apply`.

---

## Important Safety Rule

Never force-unlock a Terraform state merely because an apply appears slow.

A Terraform state lock protects the state from concurrent modifications. Removing a valid lock while another Terraform process is operating can cause state corruption or conflicting infrastructure changes.
