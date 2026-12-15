output "static_access_key_id" {
  value = yandex_iam_service_account_static_access_key.sa-static-key.access_key
  sensitive = true
}

output "static_access_key_secret" {
  value = yandex_iam_service_account_static_access_key.sa-static-key.secret_key
  sensitive = true
}

output "endpoint_bucket" {
  value = yandex_storage_bucket.s3-bucket-test.bucket
}

output "endpoint_database" {
  value = data.yandex_ydb_database_serverless.serverless_database.document_api_endpoint
}

output "my_folder" {
  value = data.yandex_resourcemanager_folder.my_folder.folder_id
}

output "gitlab_domain" {
  value = data.yandex_gitlab_instance.gitlab_data.domain
}
