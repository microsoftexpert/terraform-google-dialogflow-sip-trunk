# ☁️ Google Cloud **Dialogflow SIP Trunk** Terraform Module

> Provisions a Dialogflow SIP trunk (`google_dialogflow_sip_trunk`) — the project+location
> telephony-trunking resource that authenticates a partner carrier's SIP connection into Dialogflow
> via TLS peer-certificate hostname matching — targeting `hashicorp/google ~> 7.0` on Terraform
> `>= 1.12.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4?logo=googlecloud&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resource Count](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- ☎️ Provisions a single `google_dialogflow_sip_trunk` — the resource that authenticates and
 tracks a partner carrier's SIP connection into Dialogflow telephony integration.
- 🔒 Authenticates the carrier via `expected_hostname` — the hostname(s) that must appear in the
 partner's TLS peer certificate.
- 🧯 `deletion_policy` defaults to `"PREVENT"` — a house override of the provider's own `"DELETE"`
 default.
- 🔗 **Fully independent leaf resource** — confirmed schema-JSON: no reference to any Dialogflow CX
 agent, environment, or other Dialogflow object anywhere in its attribute or block-type list.
- 📡 `connections` is a fully computed, output-only status list — never an input.

> 💡 **Why it matters:** A SIP trunk is the telephony front door for a Dialogflow CX contact-center
> deployment. Getting `expected_hostname` wrong doesn't fail at `plan` time — it fails silently at
> the TLS layer when the carrier's actual connection attempt is rejected, which surfaces as a
> telephony outage, not a Terraform error.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
graph LR
 ST["☎️ terraform-google-dialogflow-sip-trunk<br/>(this module)"] -.->|"used alongside<br/>(no Terraform reference)"| AGENT["🤖 terraform-google-dialogflow-cx-agent<br/>(telephony-integrated, same project)"]

 style ST fill:#4285F4,color:#fff
 style AGENT fill:#e8eaed,color:#3c4043
```

This module has no sibling Terraform dependency in either direction — every input is caller-literal
data and no other module in this batch consumes its outputs. The dashed edge above documents the
*operational* pairing only: a Dialogflow CX telephony deployment typically applies this module
alongside a CX agent, wiring the trunk into the agent's telephony gateway through a separate
console/API step, not through a Terraform reference.

---

## 🧬 What this builds

```mermaid
graph TD
 L["location"] --> R["google_dialogflow_sip_trunk.this"]
 D["display_name"] --> R
 H["expected_hostname"] --> R
 P["deletion_policy"] --> R
 T["timeouts (create/update/delete)"] --> R
 R --> O1["id"]
 R --> O2["name"]
 R --> O3["connections (computed)"]

 style R fill:#4285F4,color:#fff
```

- One resource: `google_dialogflow_sip_trunk.this`. No child collection.

---

## ✅ Provider / Versions

| Component | Constraint |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` | `~> 7.0` |
| Provider block | None — the caller configures `google` (project/region/credentials) |

**Schema notes that bite:**
- `connections` is 100% `computed` — confirmed via schema-JSON; it is exposed only as an output in
 this module and can never be supplied as an input.
- `deletion_policy` provider default is `"DELETE"`; this module overrides the default to
 `"PREVENT"`, consistent with every other deletion-policy-bearing module in this library.
- All three timeouts (`create`/`update`/`delete`) are supported — unlike
 `terraform-google-dialogflow-encryption-spec`, which has no `update` entry.
- No `labels` — confirmed absent from this resource's schema, unlike most GCP resources.
- No `self_link` — confirmed absent; `id` and `name` are the only identity attributes exposed.

---

## 🔑 Required IAM Roles

- `roles/dialogflow.admin` (or a narrower Dialogflow configuration role) on the target project.

---

## ☁️ GCP Prerequisites

- `dialogflow.googleapis.com` enabled on the target project.
- The partner carrier's TLS certificate must present the hostname(s) supplied via
 `expected_hostname`, or peer authentication fails at the TLS layer — this is a runtime telephony
 check, not something `terraform validate`/`plan` can catch.
- Confirm the target `location` is a supported Dialogflow CX/telephony-integration region before
 applying.

---

## 📁 Module Structure

```
terraform-google-dialogflow-sip-trunk/
├── providers.tf # required_providers + required_version
├── variables.tf # location, display_name, expected_hostname, deletion_policy, timeouts
├── main.tf # google_dialogflow_sip_trunk.this
├── outputs.tf # id, name, connections
├── README.md # this file
├── SCOPE.md # cross-module contract
└── examples/basic/ # runnable example
```

---

## ⚙️ Quick Start

```hcl
module "sip_trunk" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  display_name      = "Contact Center Trunk"
  expected_hostname = ["sip.partner-carrier.example.com"]
}
```

Caller configures the `google` provider block (project, region, ADC/WIF auth) — this module
invents no `project`/`region`/`credentials` variable.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| — | — | None — every input is caller-literal data |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id (`projects/{project}/locations/{location}/sipTrunks/{sip_trunk}`) | None in this batch |
| `name` | Identifier assigned by the API | None in this batch |
| `connections` | Computed carrier-connection status records | None in this batch — caller-side observability only |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal trunk, single hostname</strong></summary>

```hcl
module "sip_trunk" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip.partner-carrier.example.com"]
}
```

> 💡 The smallest valid call — two required arguments, no optional fields.

</details>

<details><summary><strong>2 · Multiple expected hostnames</strong></summary>

```hcl
module "sip_trunk_multi_host" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location = "us-central1"
  expected_hostname = [
    "sip-primary.partner-carrier.example.com",
    "sip-secondary.partner-carrier.example.com",
  ]
}
```

> ℹ️ Useful when the carrier presents different TLS certificates across a primary/failover SIP
> pair.

</details>

<details><summary><strong>3 · With a display name</strong></summary>

```hcl
module "sip_trunk_named" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  display_name      = "Member Support — Primary Trunk"
  expected_hostname = ["sip.partner-carrier.example.com"]
}
```

</details>

<details><summary><strong>4 · Explicit <code>deletion_policy = "DELETE"</code> opt-out</strong></summary>

```hcl
module "sip_trunk_delete_allowed" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip.partner-carrier.example.com"]
  deletion_policy   = "DELETE"
}
```

> ⚠️ Overrides this module's `"PREVENT"` default. Confirm the trunk is genuinely disposable (e.g.
> a scratch/dev environment) before setting this.

</details>

<details><summary><strong>5 · <code>deletion_policy = "ABANDON"</code></strong></summary>

```hcl
module "sip_trunk_abandon" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip.partner-carrier.example.com"]
  deletion_policy   = "ABANDON"
}
```

> 🔒 Removes the resource from Terraform state without calling the Dialogflow API — the trunk keeps
> running. Use only when ownership is being handed off outside Terraform.

</details>

<details><summary><strong>6 · Explicit create/update/delete timeouts</strong></summary>

```hcl
module "sip_trunk_custom_timeouts" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip.partner-carrier.example.com"]

  timeouts = {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}
```

> ℹ️ All three timeouts are supported — unlike `terraform-google-dialogflow-encryption-spec`, which has
> no `update` entry.

</details>

<details><summary><strong>7 · Global location</strong></summary>

```hcl
module "sip_trunk_global" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "global"
  expected_hostname = ["sip.partner-carrier.example.com"]
}
```

</details>

<details><summary><strong>8 · europe-west1 for EU telephony traffic</strong></summary>

```hcl
module "sip_trunk_eu" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "europe-west1"
  display_name      = "EU Contact Center Trunk"
  expected_hostname = ["sip.eu-partner-carrier.example.com"]
}
```

> 🔒 Region choice here should match a documented data-residency requirement, not just proximity.

</details>

<details><summary><strong>9 · asia-northeast1 deployment</strong></summary>

```hcl
module "sip_trunk_apac" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "asia-northeast1"
  expected_hostname = ["sip.apac-partner-carrier.example.com"]
}
```

</details>

<details><summary><strong>10 · Multi-trunk fan-out via for_each in the caller</strong></summary>

```hcl
locals {
  sip_trunks = {
    us = { location = "us-central1", hostnames = ["sip-us.partner-carrier.example.com"] }
    eu = { location = "europe-west1", hostnames = ["sip-eu.partner-carrier.example.com"] }
  }
}

module "sip_trunk_multi" {
  source   = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"
  for_each = local.sip_trunks

  location          = each.value.location
  expected_hostname = each.value.hostnames
}
```

> ℹ️ This module itself has no internal `for_each` (one trunk per module call) — multi-region
> fan-out is a caller-level pattern.

</details>

<details><summary><strong>11 · Development environment, short timeouts</strong></summary>

```hcl
module "sip_trunk_dev" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  display_name      = "dev-sip-trunk"
  expected_hostname = ["sip-dev.partner-carrier.example.com"]
  deletion_policy   = "DELETE"

  timeouts = {
    create = "5m"
    delete = "5m"
  }
}
```

</details>

<details><summary><strong>12 · Sourced from a variable-driven root module</strong></summary>

```hcl
variable "carrier_sip_hostnames" {
  type = list(string)
}

module "sip_trunk_var" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = var.carrier_sip_hostnames
}
```

</details>

<details><summary><strong>13 · Wrong-hostname trunk (documented failure mode)</strong></summary>

```hcl
# This plans and applies successfully — expected_hostname is caller-supplied literal data with
# no server-side validation against the carrier's actual certificate at apply time. The failure
# only surfaces when the carrier attempts to connect and TLS peer authentication rejects the
# mismatched hostname. Neither terraform validate nor terraform plan can catch this.
module "sip_trunk_mismatched_host" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip-typo.partner-carrier.example.com"]
}
```

> ⚠️ Included to document a real telephony-layer failure mode this library's plan-only posture
> cannot catch — verify `expected_hostname` against the carrier's actual certificate out of band.

</details>

<details><summary><strong>14 · Reading back the computed connections output</strong></summary>

```hcl
module "sip_trunk_monitored" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  expected_hostname = ["sip.partner-carrier.example.com"]
}

output "sip_trunk_connection_states" {
  value = [for c in module.sip_trunk_monitored.connections : c.state]
}
```

> 💡 `connections` is fully computed — this is a read-only observability pattern, not a
> cross-module input wiring.

</details>

<details><summary><strong>15 · 🏗️ End-to-end composition</strong></summary>

```hcl
module "sip_trunk" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

  location          = "us-central1"
  display_name      = "Member Support Trunk"
  expected_hostname = ["sip.partner-carrier.example.com"]
}

# Applied independently — there is genuinely no attribute reference between a SIP trunk and a
# CX agent in this provider's schema. The two are wired together operationally (through the
# Dialogflow CX console/API telephony-gateway configuration step), not through Terraform.
module "cx_agent" {
  source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-cx-agent.git?ref=v1.0.0"

  display_name          = "Member Support Agent"
  location              = "us-central1"
  default_language_code = "en"
  time_zone             = "America/Chicago"
}
```

> 💡 No `depends_on` is added here — unlike the encryption-spec module, there is no ordering
> requirement between a SIP trunk and a CX agent; both can be created in any order. The composition
> is included to be honest that this is a documentation-level pairing, not a Terraform dependency.

</details>

---

## 📥 Inputs

| Variable | Type | Default | Notes |
|---|---|---|---|
| `location` | `string` | — required | Effectively force-new |
| `display_name` | `string` | `null` | Human-readable alias |
| `expected_hostname` | `list(string)` | — required | At least one hostname required |
| `deletion_policy` | `string` | `"PREVENT"` | One of `DELETE` / `ABANDON` / `PREVENT` |
| `timeouts` | `object({ create, update, delete })` | `null` | All three supported |

<details><summary>Full <code>object</code> schemas</summary>

```hcl
variable "timeouts" {
  type = object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```

</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | Terraform-internal id (`projects/{project}/locations/{location}/sipTrunks/{sip_trunk}`) |
| `name` | Identifier assigned by the API |
| `connections` | Computed carrier-connection status records — never settable |

No `self_link` — confirmed absent from this resource's schema.

---

## 🧠 Architecture Notes

- `location` is effectively force-new — GCP does not support relocating a SIP trunk between
 locations in place; changing it destroys and recreates the resource.
- `connections` is 100% computed and cannot be used to seed or force a particular connection
 state — it only reports what the API/carrier side has established.
- No Terraform graph edge to any other Dialogflow resource in this batch — confirmed schema-JSON
 leaf resource with no `agent`/`parent`/`security_settings`-style cross-reference field.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out |
|---|---|---|
| Deletion protection | `deletion_policy = "PREVENT"` | Caller sets `"DELETE"` or `"ABANDON"` explicitly |
| TLS peer authentication | `expected_hostname` required, minimum one entry enforced at parse time | N/A — the field is mandatory by schema |

---

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin `?ref=v1.0.0` — never a branch. Plan-only; a human applies from CI.

---

## 🧪 Testing

`validate`/`fmt -check` confirm structural correctness only. GCP enforces the TLS
peer-certificate/hostname match server-side (and only when the carrier actually connects) —
`terraform plan` (with valid ADC/WIF credentials against a real project) confirms the resource
shape but cannot exercise the telephony-layer handshake at all; that requires a live carrier
connection attempt outside Terraform's remit entirely.

---

## 💬 Example Output

```
$ terraform output
sip_trunk_id = "projects/casey-prod-networking/locations/us-central1/sipTrunks/a1b2c3d4"
sip_trunk_name = "projects/casey-prod-networking/locations/us-central1/sipTrunks/a1b2c3d4"
connections = []
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Carrier cannot connect / TLS handshake fails | `expected_hostname` doesn't match the carrier's actual certificate | Confirm the exact hostname with the carrier and update `expected_hostname` |
| `destroy` fails | `deletion_policy` is `"PREVENT"` (the default) | Set `deletion_policy = "DELETE"` explicitly, then re-apply before destroying |
| `connections` stays empty after apply | The carrier has not yet initiated a SIP connection | Confirm the carrier-side telephony gateway configuration; this module cannot force a connection |
| Resource destroyed and recreated on an unrelated change | `location` was modified | `location` is effectively force-new — treat it as immutable in practice |

---

## 🔗 Related Docs

- [`google_dialogflow_sip_trunk`](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dialogflow_sip_trunk)
- `terraform-google-dialogflow-cx-agent` (operational pairing only — no Terraform reference)
- This module's `SCOPE.md`
