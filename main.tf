# main.tf — terraform-google-dialogflow-sip-trunk
#
# Standalone module: `google_dialogflow_sip_trunk.this`. No `project` variable invented here
# (inherited from the provider block per house standard). No cross-reference to any other
# Dialogflow resource — confirmed schema-JSON leaf resource.

resource "google_dialogflow_sip_trunk" "this" {
 location = var.location

 display_name = var.display_name
 expected_hostname = var.expected_hostname
 deletion_policy = var.deletion_policy

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
