locals {
  YC_CLOUD_ID = get_env("TF_VAR_YC_CLOUD_ID")
  YC_FOLDER_ID = get_env("TF_VAR_YC_FOLDER_ID")
  YC_ACC_KEY_FILE = get_env("TF_VAR_YC_ACC_KEY_FILE")
  YC_ZONE = get_env("TF_VAR_YC_ZONE")
  YC_MAIL_GITLAB = get_env("TF_VAR_YC_MAIL_GITLAB")
  YC_TABLE_NAME = get_env("TF_VAR_YC_TABLE_NAME")
  tf_providers = {
    yandex = ">= 0.129.0"
  }
}

terraform {
    source = "./s3_backend"
}


inputs = {
  YC_ACC_KEY_FILE = local.YC_ACC_KEY_FILE
  YC_CLOUD_ID = local.YC_CLOUD_ID
  YC_FOLDER_ID = local.YC_FOLDER_ID
  YC_ZONE = local.YC_ZONE
  YC_TABLE_NAME = local.YC_TABLE_NAME
  YC_MAIL_GITLAB = local.YC_MAIL_GITLAB
}

