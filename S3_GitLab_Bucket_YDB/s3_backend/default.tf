terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 0.13"
}

provider "aws" {
  region     = "ru-central1" 
  endpoints {
    dynamodb = data.yandex_ydb_database_serverless.serverless_database.document_api_endpoint 
  }
  profile = "default"
  skip_credentials_validation = true
  skip_metadata_api_check = true
  skip_region_validation = true
  skip_requesting_account_id = true
}


provider "yandex" { 
   #token     =        var.YC_TOKEN
   cloud_id  =                var.YC_CLOUD_ID
   folder_id =                var.YC_FOLDER_ID
   service_account_key_file = var.YC_ACC_KEY_FILE
   zone      =                var.YC_ZONE

}

