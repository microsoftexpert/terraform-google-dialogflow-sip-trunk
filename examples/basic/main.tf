terraform {
 required_version = ">= 1.12.0"
 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

provider "google" {}

module "sip_trunk" {
 source = "git::https://github.com/microsoftexpert/terraform-google-dialogflow-sip-trunk.git?ref=v1.0.0"

 location = "us-central1"
 display_name = "Contact Center Trunk"
 expected_hostname = ["sip.partner-carrier.example.com"]
}

output "sip_trunk_id" {
 value = module.sip_trunk.id
}

output "sip_trunk_name" {
 value = module.sip_trunk.name
}
