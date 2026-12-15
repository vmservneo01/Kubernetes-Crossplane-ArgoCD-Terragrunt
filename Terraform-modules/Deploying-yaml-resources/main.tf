resource "kubernetes_manifest" "Crossplane_provider" {
  field_manager {
    force_conflicts = true #предназначен для перезаписи providerconfig
  }
  manifest = yamldecode(file("providerconfig.yaml"))
}