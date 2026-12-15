variable "YC_CLOUD_ID" {
    type = string
    description = "Yandex Cloud id"
}


variable "YC_FOLDER_ID" {
    type = string
    description = "Yandex Folder id"
}

variable "YC_ZONE" {
    type = string
    description = "Yandex avaiable zone "
}

variable "YC_ACC_KEY_FILE" {
    type = string
    description = "Path service-account for Yandex Cloud" 
}

variable "YC_USER_METADATA" {
    type = string
    description = "Path user metadata for Yandex Cloud" 
}


# variable "YC_SSH_PATH" {
#     type = string
#     description = "Ssh-key Ubuntu for Yandex Cloud" 
#     default = "path for ssh-key"
# }

