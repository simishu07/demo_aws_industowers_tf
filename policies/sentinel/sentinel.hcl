policy "p4-no-public-ingress" {
  source            = "./p4-no-public-ingress.sentinel"
  enforcement_level = "hard-mandatory"
}

policy "p6-cost-guard" {
  source            = "./p6-cost-guard.sentinel"
  enforcement_level = "soft-mandatory"
}

policy "p7-approved-modules-only" {
  source            = "./p7-approved-modules-only.sentinel"
  enforcement_level = "advisory"
}
