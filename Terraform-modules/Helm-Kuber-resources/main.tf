resource "helm_release" "argo_cd" {
  description = "Map for overriding ArgoCD Helm chart settings"
    name       = "argocd"
    repository = "oci://cr.yandex/yc-marketplace/yandex-cloud/argo/chart"
    chart      = "argo-cd"
    version    = "7.3.11-2"
    namespace  = "argo-cd"
    create_namespace = true
}

module "helm_addons" {
  source = "./modules"
  install_crossplane       = true
  crossplane = {
    service_account_key = file(var.YC_ACC_KEY_FILE_CROSSPLANE)
    version    = "v1.20.6"
  }
}
