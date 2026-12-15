locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}


include "root" {
  path = find_in_parent_folders()
}


terraform {
    source = "../../Terraform-modules/Helm-Kuber-resources"
}

dependency "k8s_cluster" {
  config_path = "../create-kuber-cluster"
  

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  
  mock_outputs = {
    external_v4_endpoint = "fake_external_v4_endpoint"
    cluster_ca_certificate = "fake_cluster_ca_certificate"
    k8s_token = "fake_token"
  }
}

generate "provider" {
  path = "helm_providers.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
  terraform {
  required_version = ">= 1.4.0"
 
  required_providers {
    helm = {
      source  = "hashicorp/helm"
    }
   }
  }
 
 provider "helm" {
  kubernetes = {
    host                   = "${dependency.k8s_cluster.outputs.external_v4_endpoint}"
    cluster_ca_certificate = base64decode("${base64encode(dependency.k8s_cluster.outputs.cluster_ca_certificate)}")
    token                  = "${dependency.k8s_cluster.outputs.k8s_token}"
  }
}
EOF
}

dependencies {
  paths = ["../create-kuber-cluster"]
}

inputs = {
  YC_ACC_KEY_FILE_CROSSPLANE = local.env.YC_ACC_KEY_FILE_CROSSPLANE
}



