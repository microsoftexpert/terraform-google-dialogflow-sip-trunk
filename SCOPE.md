# SCOPE.md — terraform-google-dialogflow-sip-trunk

## Design intent

A standalone module managing a single project+location Dialogflow SIP trunk
(`google_dialogflow_sip_trunk.this`) — the telephony-trunking resource that authenticates and
tracks a partner carrier's SIP connection into Dialogflow via TLS peer-certificate hostname
matching. Fully independent leaf resource with no natural child collection.

## In scope

- `google_dialogflow_sip_trunk.this` (keystone, one per SIP trunk).

## Out of scope / consumed by id

- **No cross-reference to any other Dialogflow resource anywhere in this batch.** Confirmed via
  schema-JSON: this resource's attribute and block-type list contains no `agent`/`parent`/
  `security_settings`-style field pointing at a Dialogflow CX agent, environment, or any other
  Dialogflow object. It is not scoped under a CX agent (`parent`, `agent`, or similar is absent
  from the schema). The only real-world coupling to a Dialogflow CX telephony integration is
  operational — a human or a separate console/API step wires this trunk's carrier connection into
  an agent's telephony gateway — not a Terraform graph edge.

## Consumes

| Input | Type | Source module |
|---|---|---|
| — | — | None. Every input (`location`, `display_name`, `expected_hostname`, `deletion_policy`, `timeouts`) is caller-supplied literal data, not sourced from another module's output. |

## 🔑 Required IAM Roles

- `roles/dialogflow.admin` (or a narrower Dialogflow configuration role) on the target project —
  needed to create/update/delete SIP trunk resources.

## ☁️ GCP Prerequisites

- `dialogflow.googleapis.com` enabled on the target project.
- The partner carrier's TLS certificate must present the hostname(s) supplied via
  `expected_hostname`, or peer authentication fails at the SIP/TLS layer (not something
  `terraform validate`/`plan` can catch — it is a runtime telephony-layer check).
- Confirm the target `location` is a supported Dialogflow CX/telephony-integration region before
  applying — availability is not encoded in this module's schema and changes independently of the
  provider version.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id (`projects/{project}/locations/{location}/sipTrunks/{sip_trunk}`) | None — no downstream module reference |
| `name` | Identifier. The unique resource name of the SIP trunk, as assigned by the API | None — no downstream module reference |
| `connections` | Output only, computed. List of `{ connection_id, error_details, state, update_time }` carrier-connection status records | None — no downstream module reference; caller-side observability only |

No `self_link` — confirmed absent from this resource's schema.

## Provider gotchas

- **`connections` is fully computed** — it never accepts a caller value and cannot be used to seed
  or force a particular connection state; it only reports what the API/carrier side has
  established.
- **`deletion_policy` provider default is `"DELETE"`; this module overrides to `"PREVENT"`** per
  house convention, matching every other deletion-policy-bearing module in this library.
- **`location` is effectively force-new** — GCP does not support relocating a SIP trunk between
  locations in place; changing it destroys and recreates the resource.
- **No `update` timeout gap** — unlike `terraform-google-dialogflow-encryption-spec`, this resource's
  schema supports all three (`create`/`update`/`delete`) timeouts.
- **No IAM propagation concern is relevant here** — this module grants no IAM; the required role
  above is what the *applying principal* needs, not something this module configures.

## Design decisions

- No `labels` — confirmed absent from schema (this resource predates/sits outside GCP's standard
  labeling convention, consistent with several other Dialogflow resources in this batch).
- No `project` variable — inherited from the provider block per house standard; this module has no
  cross-project use case documented in the schema that would justify an explicit override.
- `connections` modeled purely as an output, never a variable, because it is 100% `computed` in the
  live schema.
