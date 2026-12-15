output "my_folder" {
  value = data.yandex_resourcemanager_folder.my_folder.folder_id
}

# output "gitlab_domain" {
#   value = data.yandex_gitlab_instance.gitlab_data.domain
# }

output "external_v4_endpoint" {
  value = data.yandex_kubernetes_cluster.k8s-cluster.master[0].external_v4_endpoint
}

output "cluster_ca_certificate" {
  description = <<EOF
    Kubernetes cluster certificate.
  EOF
  value       = data.yandex_kubernetes_cluster.k8s-cluster.master[0].cluster_ca_certificate
  sensitive = true
}

output "k8s_token" {
  value = data.yandex_client_config.client.iam_token
  sensitive = true
}