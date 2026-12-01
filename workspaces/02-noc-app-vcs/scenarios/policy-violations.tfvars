# Act 5 (Request R7): Deliberate policy-violation inputs to trigger P1, P2, P3, P4, and P6!
# Pass via PR branch or workspace variables to demonstrate Policy-as-Code blocking BEFORE apply.
app_code            = "airtel-noc"
environment         = "dev"
size                = "L"         # Triggers P3 (soft-mandatory: size L in dev) + P6 (cost > $50)
region              = "us-east-1" # Triggers P1 (hard-mandatory: non-India region)
tenant              = "airtel"
cost_center         = "" # Triggers P2 (hard-mandatory: missing CostCenter tag)
owner_email         = "noc-ops@industowers-demo.example"
data_classification = "confidential"
tower_site_id       = "DEL-IN-8821"
allow_public_ip     = true          # Triggers P4 (hard-mandatory: public IP on confidential data)
extra_ssh_cidrs     = ["0.0.0.0/0"] # Triggers P4 (hard-mandatory: open SSH 0.0.0.0/0)
