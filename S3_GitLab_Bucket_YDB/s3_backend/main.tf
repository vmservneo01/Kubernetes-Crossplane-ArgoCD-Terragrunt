# S3 Storage for Terraform state
# Create Bucket, YDB , service-accounts and  Gitlab for deploying 
# Blue-Green Autoscale L7balancer with internat domain
#------------------------------------------------------------------
data "yandex_ydb_database_serverless" "serverless_database" {
  database_id = yandex_ydb_database_serverless.database1.id
}

data "yandex_resourcemanager_folder" "my_folder" {
  folder_id = var.YC_FOLDER_ID
}

data "yandex_gitlab_instance" "gitlab_data" {
  id = yandex_gitlab_instance.my_gitlab_instance.id
}

resource "random_string" "unique_id" {
  length  = 8
  upper   = false
  lower   = true
  numeric = true
  special = false
}

resource "yandex_iam_service_account" "sa" {
  name = "storage-bucket-sa"
}

// Назначение роли сервисному аккаунту
resource "yandex_resourcemanager_folder_iam_member" "sa-admin-storage" {
  folder_id = data.yandex_resourcemanager_folder.my_folder.id
  role      = "storage.admin"
  member    = "serviceAccount:${yandex_iam_service_account.sa.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "sa-editor-ydb" {
  folder_id = data.yandex_resourcemanager_folder.my_folder.id
  role      = "ydb.editor"
  member    = "serviceAccount:${yandex_iam_service_account.sa.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "binding" {
  folder_id = data.yandex_resourcemanager_folder.my_folder.id
  role      = "kms.keys.encrypterDecrypter"
  member    = "serviceAccount:${yandex_iam_service_account.sa.id}"
}

// Создание статического ключа доступа
resource "yandex_iam_service_account_static_access_key" "sa-static-key" {
  service_account_id = yandex_iam_service_account.sa.id
  description        = "static access key for object storage"
}

resource "yandex_kms_symmetric_key" "key-a" {
  name              = "AES-key"
  description       = "key for server side encryption"
  default_algorithm = "AES_128"
  rotation_period   = "8760h" // 1 год
}

resource "yandex_storage_bucket" "s3-bucket-test" {
  bucket     = "storage-bucket-${random_string.unique_id.result}"
  access_key = yandex_iam_service_account_static_access_key.sa-static-key.access_key
  secret_key = yandex_iam_service_account_static_access_key.sa-static-key.secret_key
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.key-a.id
        sse_algorithm     = "aws:kms"
      }
    }
  }
}

resource "yandex_ydb_database_serverless" "database1" {
  name                = "test-ydb-serverless"
  
  serverless_database {
    enable_throttling_rcu_limit = false
    provisioned_rcu_limit       = 10
    storage_size_limit          = 50
    throttling_rcu_limit        = 0
  }
}

resource "aws_dynamodb_table" "terraform_table_s3_Terragrunt" {
  name         = "${var.YC_TABLE_NAME}"
  billing_mode = "PAY_PER_REQUEST"

  hash_key  = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

}

//
// Create a new GitLab instance.
//
resource "yandex_gitlab_instance" "my_gitlab_instance" {
  name                      = "gitlab-created-with-terraform"
  resource_preset_id        = "s2.micro"
  disk_size                 = 30
  admin_login               = "gitlab"
  admin_email               = var.YC_MAIL_GITLAB
  domain                    = "${random_string.unique_id.result}-gitlab-terraform.gitlab.yandexcloud.net"
  subnet_id                 = yandex_vpc_subnet.subnet-1.id
  approval_rules_id         = "STANDARD"
  backup_retain_period_days = 7
}

###virtual network in cloud
resource "yandex_vpc_network" "network-1" {
  name = "network1"
  description = "My internal network for gitlab"
}

resource "yandex_vpc_subnet" "subnet-1" {
  name           = "subnet1"
  zone           = var.YC_ZONE
  network_id     = yandex_vpc_network.network-1.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}
