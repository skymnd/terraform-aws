# terraform-aws

For AWS terraform config

## Layout

| Path | Purpose |
| --- | --- |
| `infrastructure/<name>/` | Root modules, one per Terragrunt unit. They have no `provider.tf` or `versions.tf`, Terragrunt generates them. |
| `deployment/personal/` | Terragrunt units for the `personal` account. `root.hcl` holds the shared remote state config and generates `provider.tf` (AWS provider, `admin` profile, `ManagedBy` and `Stack` tags) and `versions.tf` (Terraform and provider versions, S3 backend) for every unit. Each unit's region is set in the `regions` map in `root.hcl`, so a new unit must be added there. |
| `modules/` | Reusable modules. Roles and policies live under `modules/iam/<service>/`. |

Units (each `deployment/personal/<unit>` points at `infrastructure/<unit>`):

| Unit | Region | Contents |
| --- | --- | --- |
| `org` | eu-west-2 | IAM Identity Center permission sets (administrator and Terraform state) and their group assignments. Also a multi-region CloudTrail management events trail (home region eu-west-2) with its log bucket, a CloudWatch Logs group (7 day retention) and a root console login alarm. The alarm emails the organization's root user address (`master_account_email`); confirm the SNS subscription after the first apply. |
| `ai` | eu-west-1 | Monthly Bedrock budget, plus the `litellm-bedrock` IAM user and the policy that lets it invoke Ergo. LiteLLM uses these (see below). |
| `backup` | eu-west-2 | The TrueNAS backup bucket (imported), its bucket policy, and the IAM user, group and policy TrueNAS uses to upload. The bucket name is not in git, it is read from the SSM parameter described below. |

The units are independent and can be applied in any order.

Modules:

- `modules/iam/bedrock/invoke-policy`: customer-managed policy that allows invoking given Bedrock inference profiles.
- `modules/iam/identity-center/permission-set`: permission set with policy attachments and assignments.

- `modules/storage/s3-default`: bucket with public access block, ACLs disabled, default encryption, versioning, and optional expiry. Also takes custom `lifecycle_rules`.
- `modules/iam/s3/bucket-policy`: bucket policy with a TLS-only deny by default plus any extra statements.
- `modules/cloudtrail/trail`: management events trail that delivers to an existing bucket, plus an optional CloudWatch Logs group, IAM role and root login alarm (metric filter, SNS topic with email subscriptions). The trail's home region is the provider's region.

State lives in the existing S3 bucket (eu-west-2) under `aws/<unit>/terraform.tfstate`, using the `terraform-state` profile. That profile's `TerraformState` permission set allows every key under `aws/`, so new units need no permission change.

The bucket name and region are kept out of git in `deployment/personal/backend.hcl`. Create it before running Terragrunt:

```sh
cp deployment/personal/backend.hcl.example deployment/personal/backend.hcl
# then set the bucket name
```

## Backup unit

The `backup` unit manages the bucket that TrueNAS Cloud Sync writes to, and the IAM user `truenas_core_to_cloud`, its group and the `policy-upload-to-truenas-backup` policy.

The bucket name is kept out of git. It is stored in the SecureString SSM parameter `/backup/bucket-name` in eu-west-2, which you create by hand. The unit imports the parameter as a resource and takes the bucket name from it. `ignore_changes` on its value means Terraform never writes the value. Keep the parameter in state: if it is ever removed, the placeholder value in the code would be used as the bucket name. The name still ends up in the (encrypted) remote state and can show in plan output. Only the SSM value itself is redacted.

Access keys for the TrueNAS user are not managed, so no secret enters state.

The existing resources were adopted with `import` blocks, which have since been removed. The import ids needed the bucket name before the parameter was in state, so those blocks read it from a data source for that first apply.

## Ergo on Bedrock through LiteLLM

Amazon Ergo-1.0 is called through the Bedrock Runtime endpoint. From eu-west-1 only the Global cross-Region inference profile `global.amazon.ergo-1.0` is available (the base model ID can't be called directly).

Users do not call AWS themselves. They sign in to LiteLLM (the `litellm` repo) with Authentik and use LiteLLM API keys, so spend is tracked per user. LiteLLM calls Bedrock with one shared credential:

```
User --(LiteLLM API key)--> LiteLLM --(Bedrock API key)--> Bedrock global.amazon.ergo-1.0
        Authentik (OIDC) --> LiteLLM login
```

The `ai` unit creates the IAM user `litellm-bedrock`. Its only permissions are invoking Ergo (policy `LiteLLMErgoInvoke`), invoking OpenAI GPT-6 Luna (policy `LiteLLMLunaInvoke`, profile `global.openai.gpt-6-luna`, used by Mealie) and `bedrock:CallWithBearerToken`, which Bedrock API keys need. The first call to Luna may need OpenAI's model terms accepted in the Bedrock console. Cost: Bedrock charges per token (see the Ergo model card for current prices). The `ai` unit also has a monthly budget alert on the `Amazon Bedrock` service.
