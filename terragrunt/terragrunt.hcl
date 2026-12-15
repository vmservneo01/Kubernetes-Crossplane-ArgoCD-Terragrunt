locals {
  # backend
  s3_access_key = get_env("TF_STATE_ACCESS_KEY_ID")
  s3_secret_key = get_env("TF_STATE_ACCESS_KEY_SECRET")
  bucket_name = get_env("TF_STATE_BUCKET")
  bucket_region = get_env("TF_VAR_YC_ZONE")
  dynamodb_endpoint = get_env("TF_STATE_YDB_ENDPOINT")
  dynamodb_table = get_env("TF_VAR_YC_TABLE_NAME")
}

remote_state {
  backend = "s3"
  generate = {
    path      = "gen_backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    endpoint = "https://storage.yandexcloud.net"
    bucket   = "${local.bucket_name}"
    region   = "${local.bucket_region}"
    key      = "${path_relative_to_include()}/terraform.tfstate"
    access_key                  = "${local.s3_access_key}"
    secret_key                  = "${local.s3_secret_key}"

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id = true
    skip_s3_checksum = true

    dynamodb_endpoint = "${local.dynamodb_endpoint}"
    dynamodb_table    = "${local.dynamodb_table}"
  }
}
