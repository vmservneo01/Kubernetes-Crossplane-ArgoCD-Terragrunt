locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
  tf_providers = {
    yandex = ">= 0.129.0"
  }
}

include "root" {
  path = find_in_parent_folders()
}


terraform {
    source = "../../Terraform-modules/Creating-Kuber-cluster"
}


generate "my_config" {
  path = "config.tf"
  if_exists = "overwrite"
  
  contents = <<EOF
  terraform {
  required_version = ">= 1.4.0"
 
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "${local.tf_providers.yandex}"
    }
   }
  }
  
  provider "yandex" { 
   cloud_id  =                "${local.env.YC_CLOUD_ID}"
   folder_id =                "${local.env.YC_FOLDER_ID}"
   service_account_key_file = "${local.env.YC_ACC_KEY_FILE}"
   zone      =                "${local.env.YC_ZONE}"
  }
EOF
}


inputs = {
  YC_FOLDER_ID = local.env.YC_FOLDER_ID
  YC_USER_METADATA = local.env.YC_USER_METADATA
}