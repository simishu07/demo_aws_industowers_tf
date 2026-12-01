# IndusTowers × HCP Terraform Premium: Complete Demo & Walkthrough

> **Demo Folder**: `demo_aws_industowers_tf/`  
> **HCP Terraform Org**: `simrssin-tf-org` (Premium Edition)  
> **Target Cloud (Live)**: AWS (`ap-south-1` Mumbai primary, `ap-southeast-1` Singapore DR Stack)  
> **Multi-Cloud / On-Prem Narrative**: Azure › OCI › GCP › AWS, VMware vSphere, Red Hat OpenShift (RHOCP)

---

## 1. Architecture & Workspace Matrix (CLI-Driven vs. VCS-Driven)

| Act | Workspace Name | Flow Type | HCP-TF Project | Auth Method | Key Enterprise Features Shown |
|---|---|---|---|---|---|
| **Act 0** | `indus-act0-cli-primer` | **CLI-Driven** (`workspaces/00-cli-primer`) | `indus-sandbox-selfservice` | VarSet (`Doormat-AWS-Credentials`) | `init / plan / apply`, remote execution, state locking, run history |
| **Act 1** | *All (`bootstrap/`)* | **CLI-Driven** (`bootstrap/`) | All 4 projects | Local AWS + `TFE_TOKEN` | Projects, Teams, RBAC, Delegated Policy Overrides, Variable Sets |
| **Act 2** | `indus-noc-airtel-prod` | **VCS-Driven** (`workspaces/02-noc-app-vcs`) | `indus-noc-apps` | VarSet (`Doormat-AWS-Credentials`) | Private Registry, `terraform test`, Deprecation/Revocation, Explorer |
| **Act 3** | `indus-aws-oidc-keyless` | **CLI-Driven** (`workspaces/05-oidc-keyless-cli`) | `indus-platform-core` | **OIDC Dynamic Creds** (`TFC_AWS_*`) | Zero static keys, split Plan (`ReadOnly`) vs Apply (`Scoped`) IAM roles |
| **Act 4** | `indus-hybrid-agent-dc` | **VCS-Driven + Agent** (`workspaces/04-hybrid-agent-vcs`) | `indus-platform-core` | VarSet + `indus-dc-agents` pool | Outbound-only `hashicorp/tfc-agent` (443), zero inbound firewall ports |
| **Act 5** | `indus-noc-airtel-prod` | **VCS-Driven (PR)** (`workspaces/02-noc-app-vcs`) | `indus-noc-apps` | VarSet | `tfpolicy` (P1, P2, P3, P5) + Sentinel (P4, P6 Cost Guard, P7) + Overrides |
| **Act 6** | `indus-vi-energy-dev-ephemeral` | **CLI-Driven** (`workspaces/03-ephemeral-sandbox-cli`) | `indus-energy-analytics` | VarSet | No-Code Provisioning UI, 72h Inactivity Auto-Destroy, Cost Estimation |
| **Act 7** | `indus-network-baseline` → `indus-noc-airtel-prod` | **VCS-Driven** (`workspaces/01-network-baseline-vcs`) | `indus-platform-core` → `indus-noc-apps` | VarSet | Drift Detection, Continuous Validation (`check`), `tfe_outputs`, Run Triggers, Search & Import |
| **Act 8** | Stack: `noc-app` | **VCS-Driven Stack** (`stacks/noc-app`) | `indus-noc-apps` | **Stacks OIDC (`identity_token`)** | Multi-region deployment (Mumbai + Singapore DR), Audit Trail API, Usage Insights |

---

## 2. Pre-Demo Setup (10 Minutes Before Customer Call)

### Step 1: Verify CLIs, AWS Session & HCP-TF Variable Set
```bash
cd demo_aws_industowers_tf
./scripts/01-verify-prereqs.sh
```
> **Important Check on `Doormat-AWS-Credentials`**: Your HCP-TF org has a global Variable Set `Doormat-AWS-Credentials`. If `01-verify-prereqs.sh` reports `EXPIRED`, refresh it via Doormat so HCP-TF remote runs can authenticate to AWS.

### Step 2: Push Code to GitHub (Enables VCS-Driven Flows & Private Registry)
```bash
# Pushes main demo repo to simishu07/demo_aws_industowers_tf
# Set PUBLISH_REGISTRY_MODULE=true to also create simishu07/terraform-aws-indus-vm with v1.0.0 & v1.1.0 tags
PUBLISH_REGISTRY_MODULE=true ./scripts/02-publish-github.sh
```

### Step 3: Bootstrap HCP Terraform & AWS OIDC Roles
```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# Ensure vcs_identifier = "simishu07/demo_aws_industowers_tf" and oauth_token_id = "ot-GTEv7cAhxvtQeKBv"
terraform init -input=false
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```

### Step 4: Start the Self-Hosted Agent (for Act 4)
```bash
cd ../agents
printf "TFC_AGENT_TOKEN=%s\n" "$(cd ../bootstrap && terraform output -raw agent_token)" > .env
docker compose up -d
docker compose logs -f tfc-agent
```
Verify in HCP Terraform UI: **Settings → Agents → `indus-dc-agents`** shows `indus-dc-gurugram-01` as **Idle**.

### Step 5: Pre-Seed Day-2 State (Recommended Before Live Call)
Apply `workspaces/01-network-baseline-vcs` and `workspaces/02-noc-app-vcs` once before the session (or during Act 2) so Act 7 Drift Detection has a live EC2 + Security Group ready.

---

## 3. Live Walkthrough (9-Act Speaker Script)

### Act 0: Why Change & Terraform in 15 Minutes (CLI-Driven → VCS-Driven)
* **Audience**: All teams (assumes zero prior Terraform knowledge).
* **Story**: Today a ~40/month request bounces between tickets and manual cloud consoles. Watch how 15 lines of HCL turn into a previewable, repeatable plan.
1. Open `workspaces/00-cli-primer/main.tf` and explain the 4 words: **Provider, Plan, Apply, State**.
2. Run **CLI-driven** remote execution:
   ```bash
   cd workspaces/00-cli-primer
   terraform init
   terraform plan
   terraform apply -auto-approve
   ```
3. **Click Path (HCP-TF UI)**: Open `indus-sandbox-selfservice` → `indus-act0-cli-primer` → **Runs** & **States**. Highlight state locking, run history, and zero local `terraform.tfstate` file on laptop.
4. **Transition to VCS-driven**: Open `workspaces/01-network-baseline-vcs`, make a small tag/CIDR PR in GitHub, and show HCP-TF automatically posting a **speculative plan** directly inside the GitHub Pull Request.
* **Aha Moment**: *"The plan is a safety preview anyone can read before anything changes in AWS, Azure, or OCI."*

---

### Act 1: Front Door — Identity, Teams, Projects & Governance as Code
* **Audience**: Platform / Cloud CoE, Security & GRC, Leadership.
1. **Click Path**: HCP-TF Org `simrssin-tf-org` → **Projects**:
   * Show `indus-platform-core`, `indus-noc-apps`, `indus-energy-analytics`, `indus-sandbox-selfservice`.
2. **Teams & RBAC**: **Settings → Teams** → inspect `indus-noc-app-team` (Write only on `indus-noc-apps`, zero access to `indus-platform-core`) and `indus-secops-approvers` (Read + Delegated Policy Override).
3. **Governance as Code**: Open `bootstrap/main.tf` in editor — show that all projects, teams, variable sets, agent pools, and policy sets are themselves versioned Terraform code (`tfe` provider).
4. **Talk Track**: Mention Entra ID SAML SSO (`MemberOf` group mapping) + SCIM + IP Allowlists + API Token Max TTL.
* **Aha Moment**: *"Competing telco customer projects stay strictly isolated, and access follows your identity provider."*

---

### Act 2: Golden Path — Private Registry & Module Lifecycle
* **Audience**: Platform / Cloud CoE, App Teams.
1. Open `modules/terraform-aws-indus-vm/variables.tf` — highlight the **Unified Request Contract** (`app_code`, `environment`, `size` S/M/L, `region`, `tenant`, `cost_center`, `owner_email`, `data_classification`). Explain that the exact same form contract works across Azure, OCI, GCP, AWS, and VMware.
2. Run local/CI module unit tests (offline `mock_provider`, zero AWS cost):
   ```bash
   cd modules/terraform-aws-indus-vm
   terraform test
   ```
3. **Click Path (Private Registry)**: **Registry → Publish → Module** → select `simishu07/terraform-aws-indus-vm` (enable **Test-integrated publishing**).
4. Demonstrate **Deprecation (`v1.0.0`)** and **Revocation** (Premium feature) so consumers automatically see warnings or blocks on defective module versions.
5. **Explorer**: Open **Explorer** in HCP-TF to show a single inventory of which workspaces run which module and Terraform versions.
* **Aha Moment**: *"Platform CoE patches a security baseline once; every circle team inherits it with a version bump."*

---

### Act 3: No Keys — Credentials per Platform (Variable Sets & OIDC)
* **Audience**: Security & GRC, Platform CoE.
1. **Current State (Variable Set)**: Open **Settings → Variable sets → `Doormat-AWS-Credentials`**. Show how credentials are centralized in HCP-TF rather than on developer laptops.
2. **Target Zero-Key State (OIDC Dynamic Credentials)**:
   * Open `indus-platform-core` → `indus-aws-oidc-keyless` → **Variables**: highlight `TFC_AWS_PROVIDER_AUTH = true`, `TFC_AWS_PLAN_ROLE_ARN` (`ReadOnlyAccess`), `TFC_AWS_APPLY_ROLE_ARN` (India-only EC2/SSM).
   * *(Optional live switch)*: To demonstrate pure OIDC without `Doormat-AWS-Credentials` overriding the AWS SDK env vars, temporarily uncheck *Apply globally* on `Doormat-AWS-Credentials` (scope it to the other 3 projects), then run:
     ```bash
     cd workspaces/05-oidc-keyless-cli
     terraform init && terraform apply -auto-approve
     ```
   * Observe output `aws_assumed_caller_arn` showing `assumed-role/indus-hcp-aws-apply-oidc/...`. *(Remember to re-enable `Doormat-AWS-Credentials` on `indus-platform-core` after Act 3 if needed for Act 4/7!)*
3. **Multi-Cloud Creds Matrix (Talk Track)**: Azure (Entra OIDC), GCP (WIF), AWS (OIDC), OCI (Instance Principal on OCI Agent VM), vSphere (Vault or sensitive project varset), RHOCP (K8s OIDC / Operator SA).
* **Aha Moment**: *"A copied Terraform config is useless outside its assigned project, workspace, and run phase."*

---

### Act 4: Hybrid — Self-Hosted Agents for On-Prem VMware, RHOCP & OCI
* **Audience**: VMware & OpenShift Ops, Security, Platform CoE.
1. **Click Path**: **Settings → Agents → `indus-dc-agents`** — show active container `indus-dc-gurugram-01`. Highlight **outbound HTTPS 443 only — zero inbound firewall rules**.
2. Open `indus-platform-core` → `indus-hybrid-agent-dc` → **Settings → General** (Execution Mode: **Agent**).
3. Trigger a run (via HCP-TF UI **New Run** or pushing a small edit to `workspaces/04-hybrid-agent-vcs/main.tf`).
4. Watch `docker compose logs -f tfc-agent` pick up the job locally and stream logs live back to HCP-TF UI!
* **Aha Moment**: *"One control plane provisions AWS/Azure/OCI and private DC VMware/OpenShift without punching firewall holes."*

---

### Act 5: Guardrails — Policy as Code (`tfpolicy` + Sentinel + OPA), Cost & Run Tasks
* **Audience**: Security & GRC, FinOps, Platform CoE.
1. **Click Path**: **Settings → Policy sets** → show `indus-tfpolicy-guardrails` (`tfpolicy`) and `indus-sentinel-guardrails` (`sentinel`) attached to `indus-noc-apps` and `indus-energy-analytics`.
2. **Trigger Failing Request R7 (VCS PR Flow)**:
   * Create a branch `demo/r7-policy-violation` and apply `workspaces/02-noc-app-vcs/scenarios/policy-violations.tfvars` values (or edit `variables.tf` defaults / workspace variables on `indus-noc-airtel-prod`):
     * `region = "us-east-1"` → **P1 Hard-Mandatory Fail** (`india-regions-only`)
     * `cost_center = ""` → **P2 Hard-Mandatory Fail** (`mandatory-tags`)
     * `allow_public_ip = true` + `extra_ssh_cidrs = ["0.0.0.0/0"]` → **P4 Hard-Mandatory Fail** (`no-public-ingress`)
     * `environment = "dev", size = "L"` → **P3 Soft-Mandatory** (`size-by-environment`) + **P6 Soft-Mandatory** (`cost-guard` > `$50/mo`)
3. Show the **Plan → Cost Estimation → Policy Check** pipeline in HCP-TF UI:
   * Hard-mandatory rules **block the Apply button completely**.
   * Fix hard-mandatory inputs (`ap-south-1`, `CC-AIRTEL-NOC-01`, `allow_public_ip = false`, `extra_ssh_cidrs = []`) while keeping `size = "L"` in `dev` (`m6i.2xlarge`), re-run, and demonstrate **Delegated Soft-Mandatory Override** by `indus-secops-approvers` with an audit justification!
4. Mention `policies/opa/cis-ebs-encryption.rego` for teams using OPA/Rego and Run Tasks for external Snyk/Wiz/Infracost hooks.
* **Aha Moment**: *"Non-compliant or over-budget infrastructure is stopped on the plan, before a single cloud rupee is spent."*

---

### Act 6: Self-Service — No-Code Provisioning & Ephemeral Workspaces
* **Audience**: App & Project Teams, FinOps, Leadership.
1. **No-Code UX (Zero HCL Required)**:
   * **Registry → Modules → `indus-vm` → Configure No-Code** (enable No-Code with dropdown options for `environment`, `size`, `tenant`, `region`, `data_classification`).
   * Click **Provision Workspace** → select **Airtel / Dev / Size S / Mumbai** using dropdowns only! Point out that 40 monthly requests become 40 safe form submissions (and integrate natively with ServiceNow via the `20261129_ServiceNow_Terraform_Self_Service_Demo` pattern).
2. **Ephemeral Workspace (Auto-Destroy)**:
   ```bash
   cd workspaces/03-ephemeral-sandbox-cli
   terraform init
   terraform apply -auto-approve
   ```
   * Open `indus-energy-analytics` → `indus-vi-energy-dev-ephemeral` → **Settings → Destruction and Deletion**: show **72h Inactivity Auto-Destroy** active with automated 24h & 12h warning emails.
* **Aha Moment**: *"Engineers with zero Terraform knowledge self-serve safely, and forgotten dev sandboxes clean themselves up."*

---

### Act 7: Day 2 Operations — Drift, Continuous Validation, State Sharing, Search & Import
* **Audience**: Ops / SRE / NOC, Platform CoE.
1. **Project-Scoped State Sharing & Run Triggers**:
   * Open `indus-platform-core` → `indus-network-baseline` → apply it to create the dedicated `10.42.0.0/16` VPC.
   * Point out **Run Triggers** automatically queuing `indus-noc-airtel-prod` when network outputs update (`tfe_outputs` reads outputs only, never full state secrets).
2. **Out-of-Band Drift Simulation & Healing**:
   ```bash
   SG_ID=$(cd workspaces/02-noc-app-vcs && terraform output -raw security_group_id 2>/dev/null || echo "<paste-sg-id-from-hcp-ui>")
   ./scripts/03-simulate-drift.sh "$SG_ID"
   ```
   * Open `indus-noc-airtel-prod` → **Health → Drift**: show the rogue port 22 rule and `DriftInjected` tag detected automatically! Click **Start Run / Reconcile** to revert the rogue console change.
3. **Continuous Validation (`check` blocks)**:
   * Show the **Health → Continuous Validation** tab passing `imds_and_encryption_posture` and `mandatory_noc_tags_intact` continuously post-apply.
4. **Terraform Search & Import**:
   ```bash
   ./scripts/04-create-unmanaged-for-import.sh
   ```
   * Show how `import {}` blocks / Terraform Search discover brownfield manually-created AWS resources and generate clean HCL without recreating them. (Clean up with `./scripts/04-create-unmanaged-for-import.sh --cleanup`.)
* **Aha Moment**: *"Shadow console edits and legacy brownfield assets are brought back under code control automatically."*

---

### Act 8: Scale & Governance — Terraform Stacks, Audit Trail & Usage Insights
* **Audience**: IT Leadership, Security & GRC, FinOps.
1. **Terraform Stacks (`stacks/noc-app/`)**:
   * **Click Path**: `indus-noc-apps` → **Stacks → Create Stack** → connect `simishu07/demo_aws_industowers_tf`, path `stacks/noc-app`.
   * Show one component blueprint (`components.tfcomponent.hcl`) deploying concurrently across **Mumbai Primary (`ap-south-1`)** and **Singapore DR (`ap-southeast-1`)** via native OIDC (`deployments.tfdeploy.hcl`).
2. **Audit Trail API (CERT-In 180-Day SIEM Forwarding)**:
   ```bash
   ./scripts/05-poll-audit-trail.py
   ```
   * Show every run, login, and Act 5 policy override traced to an actor for SIEM ingestion beyond HCP-TF's 14-day window.
3. **Usage Insights & RUM**:
   * **Organization Settings → Usage** — filter managed resources by `Tenant` and `CostCenter` tags to show chargeback across Airtel, Vodafone Idea, and Internal IT.

---

## 4. Clean Teardown
```bash
./scripts/06-cleanup.sh
```
*(Destroy VCS-driven workspaces & Stacks in HCP-TF UI before destroying `bootstrap/` so AWS resources are never orphaned.)*
