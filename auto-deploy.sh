#!/bin/bash

#команда для очистки кеша terragrunt (если ранее terragrunt уже запускали)
#find . -type d -name ".terragrunt-cache" -prune -exec rm -rf {} +
#.terraform.lock.hcl

echo "==> Шаг 1: Разворачиваем s3 backend + gitlab"
source tf.env.example ### Yandex cloud environment var
terragrunt init --working-dir S3_GitLab_Bucket_YDB && \
terragrunt apply -auto-approve --working-dir S3_GitLab_Bucket_YDB


echo "==> Шаг 2: Экспорт outputs из S3 для создания .state файла будущего проекта в Шаге 3"
export TF_STATE_BUCKET=$(terragrunt output -raw endpoint_bucket --working-dir S3_GitLab_Bucket_YDB)
export TF_STATE_YDB_ENDPOINT=$(terragrunt output -raw endpoint_database --working-dir S3_GitLab_Bucket_YDB)
export TF_STATE_ACCESS_KEY_ID=$(terragrunt output -raw static_access_key_id --working-dir S3_GitLab_Bucket_YDB)
export TF_STATE_ACCESS_KEY_SECRET=$(terragrunt output -raw static_access_key_secret --working-dir S3_GitLab_Bucket_YDB)



echo "==> Шаг 3: Запуск выбранных модулей основной инфраструктуры..."
terragrunt init --working-dir terragrunt
terragrunt run --all --working-dir terragrunt/create-kuber-cluster --non-interactive apply -- -auto-approve
terragrunt run --all --working-dir terragrunt/helm-kuber-cluster --non-interactive apply -- -auto-approve

#Для того чтобы поменять уже созданный ресурс нужно выполнить команды ниже
# Находим ID кластера по его имени 
CLUSTER_ID=$(yc managed-kubernetes cluster get k8s-cluster --format json | jq -r '.id')
# Передаем переменную в команду получения учетных данных
yc managed-kubernetes cluster get-credentials --id "$CLUSTER_ID" --external --force
#Принудительно вносим запись о существующем providerconfig/default в файл terraform.tfstate для того чтобы
#поменять существующий providerconfig на свой
terragrunt import kubernetes_manifest.Crossplane_provider "apiVersion=yandex-cloud.jet.crossplane.io/v1beta1,kind=ProviderConfig,name=default" --working-dir terragrunt/deploying-yaml-kuber-cluster

#проверка и полная сборка инфрастуктуры
terragrunt run --all --working-dir terragrunt --non-interactive apply -- -auto-approve 
#домен Gitlab
terragrunt output -raw gitlab_domain --working-dir S3_GitLab_Bucket_YDB

# Удаление инфрастуктуры
#terragrunt run --all --working-dir terragrunt/create-kuber-cluster  --non-interactive destroy -- -auto-approve && \ 
#terragrunt destroy -auto-approve --working-dir S3_GitLab_Bucket_YDB && \
#find . -type d -name ".terragrunt-cache" -prune -exec rm -rf {} +
