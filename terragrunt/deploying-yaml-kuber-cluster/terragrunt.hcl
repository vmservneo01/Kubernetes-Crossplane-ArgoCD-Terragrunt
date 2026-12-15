include "root" {
  path = find_in_parent_folders()
}


terraform {
    source = "../../Terraform-modules/Deploying-yaml-resources"
}

dependency "k8s_cluster" {
  config_path = "../create-kuber-cluster"
  
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan", "destroy"]
  

  mock_outputs = {
    external_v4_endpoint = "fake_external_v4_endpoint"
    cluster_ca_certificate = "fake_cluster_ca_certificate"
    kubeconfig = "empty-mock-config"
  }
}


generate "provider" {
  path = "kub_provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
  terraform {
  required_version = ">= 1.4.0"
 
  required_providers {
    kubernetes = {
      source = "hashicorp/kubernetes"
    }
   }
  } 

  provider "kubernetes" {
    config_path = "~/.kube/config"
  }
EOF
}

dependencies {
  paths = ["../create-kuber-cluster", "../helm-kuber-cluster"]
}