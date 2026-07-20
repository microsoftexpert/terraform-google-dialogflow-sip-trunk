# No `self_link` output: confirmed absent from this resource's schema — `id` and `name` are the
# only identity attributes it exposes.

output "id" {
 description = "Terraform-internal id of the SIP trunk (projects/{project}/locations/{location}/sipTrunks/{sip_trunk})."
 value = google_dialogflow_sip_trunk.this.id
}

output "name" {
 description = "Identifier. The unique resource name of the SIP trunk, as assigned by the API."
 value = google_dialogflow_sip_trunk.this.name
}

output "connections" {
 description = <<-EOT
 Output only. The connections of the SIP trunk — a list of
 `{ connection_id, error_details: [{ code, message }], state, update_time }` records reporting
 the live status of each carrier connection. Fully computed; never settable as an input. Useful
 for a caller-side health check or alerting composition, not for wiring into another module's
 input (no sibling module in this batch consumes it).
 EOT
 value = google_dialogflow_sip_trunk.this.connections
}
