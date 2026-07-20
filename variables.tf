# variables.tf — terraform-google-dialogflow-sip-trunk
#
# Standalone module: `google_dialogflow_sip_trunk.this`. Confirmed schema-JSON: this resource has
# NO reference to any Dialogflow CX agent, environment, or other Dialogflow resource anywhere in
# its attribute or block-type list — it is a fully independent, project+location-scoped leaf
# resource for SIP telephony trunking. `connections` is fully `computed` (a complex nested list of
# connection status records) and is exposed only as an output — never a variable. No `labels`
# attribute — confirmed absent from the schema, unlike most GCP resources.

variable "location" {
 description = <<-EOT
 The location of the SIP trunk (`google_dialogflow_sip_trunk.this.location`). Required.
 Not validated against a hardcoded enum here since Dialogflow CX/telephony-integration region
 availability changes independently of this resource — confirm against the current
 [Available Regions](https://cloud.google.com/dialogflow/cx/docs/concept/region#avail) list
 before applying. Treated as force-new: GCP does not support relocating a SIP trunk between
 locations in place (consistent with the library-wide rule that `location`/`region`/`zone`
 arguments are force-new on nearly every resource — not separately flagged in the schema text
 for this attribute, but the resource's fully-qualified name is location-scoped).
 EOT
 type = string
}

variable "display_name" {
 description = <<-EOT
 Optional. Human-readable alias for this trunk
 (`google_dialogflow_sip_trunk.this.display_name`). Default `null` (provider leaves it unset).
 EOT
 type = string
 default = null
}

variable "expected_hostname" {
 description = <<-EOT
 Required. The expected hostnames in the peer certificate from the partner that is used for TLS
 authentication (`google_dialogflow_sip_trunk.this.expected_hostname`). At least one hostname
 must be supplied — an empty list would leave the trunk unable to authenticate any peer.
 EOT
 type = list(string)

 validation {
 condition = length(var.expected_hostname) >= 1
 error_message = "expected_hostname: must contain at least one hostname."
 }
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying the trunk. One of `"DELETE"`, `"ABANDON"`, or
 `"PREVENT"`. Provider default is `"DELETE"`; this module defaults to `"PREVENT"` — a house
 extension over the provider's own default, consistent with every other deletion-policy-bearing
 module in this library. Set to `"DELETE"` explicitly to allow `terraform destroy`/`apply` to
 remove the trunk, or `"ABANDON"` to drop it from Terraform state without calling the API.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_dialogflow_sip_trunk.this`. All three are
 supported (confirmed via schema — unlike `terraform-google-dialogflow-encryption-spec`, which has no
 `update` entry). Default `null` (provider defaults apply).
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
