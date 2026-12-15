# Deploy GitOps-Crossplane-Argocd-S3 infrastructure using Terragrunt
Данный репозиторий представлен как пример развертывания k8s кластера для внедрения GitOps практик используя Terragrunt в Yandex Cloud 

## Описание инфрастуктуры
Инфрастуктура состоит из 4 каталогов:
- Каталог **`Crossplane-Argocd-GitLab`** его описание и используемые ресурсы.
Каталог для реализации GitOps-подхода, связывающий кластер Kubernetes, контроллер Crossplane и пайплайны доставки.
*   **`infra-chart/`** — Helm-чарт для развертывания базовых инфраструктурных манифестов(таких как новый k8s-кластер,сеть,ноды и сервисные аккаунты) используя Crossplane внутри Kubernetes.У Helm-чарта также есть `values.yaml` в котором в дальнейшем нужно указать свои переменные при создании Application в ArgoCD(об этом смотреть в разделе `Выполнение работы внутри инфрастуктуры`)
*   **`post-install-pipeline/`** — Манифесты (например, `test-app.yaml`) для развертывания Helm-чарта через Application в ArgoCD. В нем будет присутствовать root манифест(он же test-app.yaml) для управления 5 других Helm-чартов(которые развернут статические сайты).Второй файл (`gitlab.ci.yml`) нужен для подключения к уже новому созданному кластеру с помощью Crossplane, добавления k8s-кластера в ArgoCD  и также предназначен для запуска root манифеста(он же test-app.yaml) в новый кластер после первичной установки.

- Каталог **`S3_GitLab_Bucket_YDB`** его описание и используемые ресурсы.
Компонент для развертывания инфраструктуры удаленного хранения состояния Terraform(используя Terragrunt).
*   **`s3_backend/`** — Terraform-код, создающий S3-бакет и базу данных YDB (Yandex Database) и документную таблицу для блокировок (State Locking).Также создает Gitlab для создания pipeline.
*   **`terragrunt.hcl`** — Конфигурация Terragrunt для управления данным бакетом.

- Каталог `Terraform-modules` его описание и используемые ресурсы.
Набор переиспользуемых, чистых Terraform-модулей, которые не содержат жестко прописанных сред (environments).Используется в качестве шаблона для применения конфигурации в Terragrunt.
*   **`Creating-Kuber-cluster/`** — Модуль для создания Managed Service for Kubernetes кластера и его сетевой структуры.
*   **`Deploying-yaml-resources/`** — Модуль для нативного деплоя стандартных Kubernetes YAML-манифестов и конфигурации провайдеров (`providerconfig.yaml`) - здесь указан провайдер yc для работы с Crossplane ресурсами.
*   **`Helm-Kuber-resources/`** — Модуль для установки Helm-чартов в созданный кластер ArgoCD и Crossplane(здесь crossplane создается через модуль и использует сервисный аккаунт для создания ресурсов в облаке)

- Каталог `terragrunt` его описание и используемые ресурсы.
Основная точка управления инфраструктурой (DRY-конфигурация), которая вызывает модули из папки `Terraform-modules` с конкретными параметрами.
*   **`create-kuber-cluster/`** — Описание развертывания конкретного Kubernetes-кластера через Terragrunt.
*   **`deploying-yaml-kuber-cluster/`** — Описание применения YAML-ресурсов для этого кластера.
*   **`helm-kuber-cluster/`** — Деплой необходимых Helm-ресурсов (ArgoCD, Crossplane и т.д.).
*   **`env.hcl`** — Глобальные переменные для нашего окружения.
*   **`terragrunt.hcl`** — Главный файл оркестрации, настраивающий удаленный backend для всех подкаталогов автоматически.
А также файл `tf.env.example` с переменными окружения и `auto-deploy.sh` запуск инфрастуктуры

## Создание инфрастуктуры
Далее будут представлены необходимые действия для создания.
1. Первым делом что нам нужно сделать это создать файл по пути ~/.aws/credentials или если он уже есть добавить в него строки:
```shell
[default]
aws_access_key_id = id
aws_secret_access_key = key
```
Данное действие нужно для создания профиля aws, чтобы создать таблицу через Terraform в YDB.
Чтобы заполнить key_id и access_key нужно создать статический ключ ключ доступа,[подробнее в Yandex Cloud](https://yandex.cloud/ru/docs/iam/operations/authentication/manage-access-keys#cli_1)

2.Указать основные переменны в `tf.env.example`. Не забыть создать и указать два сервисных аккаунта, один для управления crossplane, второй для управления облаком. 

3.Также указать в `Terraform-modules/Deploying-yaml-resources/providerconfig.yaml` id облака и папки,куда будет установлен новый kuber-cluster через crossplane.

4.Создать инфрастуктуру с помощью файла `auto-deploy.sh`

```shell
. auto-deploy.sh
```
## Выполнение работы внутри инфрастуктуры 
После создания нашей инфрастуктуры нужно выполнить следующие действия:
1. Добавить в наш созданный Gitlab ssh ключ для push папки Crossplane-Argocd-Gitlab.
2. Создаем репозиторий и клонируем каталог с crossplane в Gitlab, инструкция для выполнения команд будет в самом репозитории Gitlab.
3. Создаем Gitlab-runner для запуска проекта.Есть две версии выполнения `.gitlab-ci.yml`, когда `executor = "docker"`(то что находится в папке **`Crossplane-Argocd-GitLab/infra-chart`**,и также есть возможность использовать `executor = "kubernetes"`, но тогда нужно воспользоваться другим `.gitlab-ci.yml`(который был помещен отдельно в папку `Crossplane-Argocd-GitLab/example-kuber-executor`).Основной `.gitlab-ci.yml` находится в `Crossplane-Argocd-GitLab/infra-chart`.Поменять конфигурацию Gitlab-runner можно используя путь `/etc/gitlab-runner/config.toml`
4. Создаем pipeline тригер для запуска `.gitlab-ci.yml` и после укажем этот тригер в ArgoCD при создании Application. 
5. Далее для входа в панель ArgoCD нам нужно выполнить следующие команды:
```shell
# Получаем секрет для входа в ArgoCD
kubectl -n argo-cd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Далее для того чтобы зайти в панель прокидываем порт
kubectl port-forward svc/argocd-server -n argo-cd 8080:443
```
6. После нужно подключить наши репозитории к ArgoCD их 2 (Gitlab с crossplane и github с Helm-чартами для ArgoCD)

https://<your index>-gitlab-terraform.gitlab.yandexcloud.net/gitlab/<your repo> (При создании Application нужно будет выбрать infra-chart,а не весь репо из корня)

https://github.com/vmservneo01/argocd.git

7. Далее создаем Application под названием infra(с репозитория Gitlab) и указываем необходимые параметры(id облака и каталог,тригер и его url).
8. Далее запустится Application,в нем выполнится создание k8s-кластера через Crossplane,в этом новом кластере появятся Helm-чарты с репозитория github.


## Основные заметки
### Про ресурс aws-table
Для того чтобы создать таблицу terraform_table_s3_Terragrunt через Terragrunt нам нужно не забыть создать аккаунт aws и использовать в модуле [s3_backend](S3_GitLab_Bucket_YDB/s3_backend) resource "aws_dynamodb_table"

### Про указании в провайдере другого каталога(общая инфрастуктура отдельно от новой созданной)
После создания общей инфраструктуры  нам нужно развернуть Helm-чарты с репозитория github на новый созданный кластер в другой каталог yc рядом с основой.Для этого нужно создать два сервисных акаунта для двух разных каталогов.Один для общей инфраструктуры и другой для создания Helm-чартов(с github) внутри нового созданного кластера.Второй соответственно указывается в модуле [Helm-Kuber-resources](Terraform-modules/Helm-Kuber-resources/)

### Про тригер в Gitlab
В [Crossplane-Argocd](Crossplane-Argocd/infra-chart/templates/trigger-job.yaml) есть `trigger-job.yaml` засчет которого после создания Application в ArgoCD начнется применение Crossplane манифестов.После того как инфрастуктура будет создана,вызовется файл `trigger-job.yaml`,который в свою очередь скажет Gitlab запустить pipeline для подключения нового k8s-кластера к ArgoCD и деплою Helm-чартов с Github.

### Про config для ssh
Если присутствует config для ssh не забыть в нем указать HostName Gitlab 

### Про зависания pod и doployment
В 'Полезные команды' описаны команды kubectl,которые понадобятся если provider crossplane постоянно будет виснуть из-за нехватки ресурсов. Чтобы решить проблему нужно либо пересоздавать вновь ресурсы,при том если синхронизация постоянно падает нужно смотреть в managed создались ли ресурсы или нет и обновлять sync.Или же можно создать k8s-cluster помощнее.В проекте использовалось 4gb/Ram и 4CPU - 2 ноды, если будет меньше например 2 node по 2gb/Ram и 2CPU то возможны зависания.

### Про квоты yandex cloud
В yandex cloud ограниченное кол-во создаваемых vpc(облачные сети),всего можно создать 2 сети.Для проекта нам понадобятся 3 облачных сети(Gitlab,k8s-cluster,new crossplane-k8s-cluster),поэтому для того чтобы увеличить кол-во облачных сетей переходим в консоль yc, далее Квоты -> vpc -> кол-во облачных сетей -> Изменить.

### Про каталоги
Вся созданная инфраструктура будет находиться в двух разных каталогах в yandex cloud. В первом каталоге будет находиться оснавная сборка, во втором каталоге 
будет создан новый k8s-cluster через crossplane в котором появятся Helm-чарты с репозитория github(argocd.git).

## Полезные команды
```shell
kubectl get secret yc-creds -o yaml  -n crossplane #проверка ниличия секрета
kubectl edit ProviderConfig/default #просмотр провайдера
kubectl get providerconfig default -o jsonpath='{.apiVersion}' #api provider
yc managed-kubernetes cluster get-credentials --id <id_cluster> --external --force #добавление k8s-кластер в kubeconfig 
kubectl patch $(kubectl get app infra -n argo-cd -o jsonpath='{.status.resources[*].kind}') -n argo-cd -p '{"metadata":{"finalizers":null}}' --type=merge #удаление finalizer
find . -type d -name ".terragrunt-cache" -prune -exec rm -rf {} + #удаление ранее созданного кеша terragrunt
#копируем репозиторий
git init --initial-branch=master --object-format=sha1
git remote add gitlab gitlab:gitlab/terraform-crossplane-argocd.git
git add .
git commit -m "Initial commit"
git push --set-upstream gitlab master

#### Необходимые команды для проверки работоспособности CRD в k8s-cluster(или если кластер поды зависнут)
kubectl get managed -n <namespace где создан application> #список созданных CRD 
kubectl delete managed --all -n <namespace где создан application> #удаление созданных CRD
kubectl get all --all-namespaces 
kubect delete pod --all -n crossplane #
kubectl rollout restart deployment <имя deploymetn>  -n crossplane #перезапуск deployment
```
## Удаление инфрастуктуры
```shell
terragrunt run --all --working-dir terragrunt --non-interactive destroy -- -auto-approve && terragrunt destroy -auto-approve --working-dir S3_GitLab_Bucket_YDB #также есть в auto-deploy.sh 
find . -type d -name ".terragrunt-cache" -prune -exec rm -rf {} + #удалить весь кеш terragrunt
```
