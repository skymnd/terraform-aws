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
| `org` | eu-west-2 | IAM Identity Center permission sets, group assignments, and the policies they attach (including the Ergo invoke policy). Also a multi-region CloudTrail management events trail (home region eu-west-2) with its log bucket, a CloudWatch Logs group (7 day retention) and a root console login alarm. The alarm emails the organization's root user address (`master_account_email`); confirm the SNS subscription after the first apply. |
| `ai` | eu-west-1 | Monthly Bedrock budget. |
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

## Ergo on Bedrock with Authentik login

Amazon Ergo-1.0 is called through the Bedrock Runtime endpoint. From eu-west-1 only the Global cross-Region inference profile `global.amazon.ergo-1.0` is available (the base model ID can't be called directly).

```
aws sso login --> Authentik (SAML) --> IAM Identity Center --> 8h role session
                  Authentik (SCIM) --> Identity Center users and groups
Codex --(SigV4, SSO profile 'ergo')--> Bedrock global.amazon.ergo-1.0
```

Cost: IAM Identity Center, SAML and SCIM are free. Bedrock charges per token (see the Ergo model card for current prices). The `ai` unit adds a monthly budget alert on the `Amazon Bedrock` service.

Access:

- `ergo-users` (Authentik group) gets only the `ErgoBedrock` permission set: invoke Ergo, 8 hour sessions.
- `aws-admins` (Authentik group) gets `AdministratorAccess` (1 hour sessions, as before).
- Only the groups bound to the Authentik application can sign in to AWS at all.

### Setup order

The only ordering constraint is that `org` must be applied after SCIM has created the groups it
looks up. The `ai` unit (the budget) has no dependencies and can be applied at any point.

1. **Switch Identity Center to Authentik.** Follow the runbook in
   `authentik/docs/aws-identity-center.md`. It includes renaming the existing Identity Center
   user so its username is the email address of the matching Authentik user. IAM Identity Center requires the SAML NameID to be an email and to
   match the username exactly, so `md` cannot be used as a username.

   ```sh
   aws identitystore update-user --region eu-west-2 \
     --identity-store-id <identity-store-id> \
     --user-id <user-id> \
     --operations '[{"AttributePath":"userName","AttributeValue":"<authentik-email>"}]'
   ```

   The user ID stays the same, so group memberships and assignments carry over.

2. **Apply `org`** once SCIM has created the `ergo-users` and `aws-admins` groups. The existing
   `AdministratorAccess` permission set and its `aws-admins` assignment were adopted with
   `import` blocks, which have since been removed.

   The legacy groups (`Admin`, `SysAdmin`, `NetworkAdmin`, `Billing`) are not managed here.
   SCIM recreated the user, so the legacy groups are now empty and only the SCIM groups grant
   access. The `TerraformState` permission set and its `aws-admins` assignment are managed in
   `terraform-state.tf`.

3. **Apply `ai`** (any time). Run `terragrunt apply` in
   `deployment/personal/ai`. Budget alerts go to the organization's root email address.

4. **Configure the client.** See below.

### Client (Codex)

1. Add the profile from `helper-scripts/ergo/aws-config.example` to `~/.aws/config`.
2. Merge `helper-scripts/ergo/codex.toml` into `~/.codex/config.toml`.
3. Log in and run Codex:

   ```sh
   aws sso login --profile ergo
   AWS_PROFILE=ergo AWS_REGION=eu-west-1 codex
   ```

   The session lasts 8 hours. After that, run `aws sso login --profile ergo` again.

If Codex cannot authenticate to Ergo with the SSO profile, use
`helper-scripts/ergo/codex-fallback.toml` and install `ergo-bedrock-token`. It mints a short-lived
Bedrock token from the SSO session, so no long-lived API key is stored.

### Verifying

```sh
aws sts get-caller-identity --profile ergo          # role is AWSReservedSSO_ErgoBedrock_*
aws bedrock-runtime converse --profile ergo --region eu-west-1 \
  --model-id global.amazon.ergo-1.0 \
  --messages '[{"role":"user","content":[{"text":"Reply with: ok"}]}]' \
  --inference-config '{"maxTokens":8192}'            # works
aws s3 ls --profile ergo                             # AccessDenied
```
