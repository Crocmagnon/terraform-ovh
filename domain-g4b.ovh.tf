data "ovh_domain_zone" "g4b_ovh" {
  name = "g4b.ovh"
}

# ----------------------------------------------------------------------
# NS
# ----------------------------------------------------------------------
resource "ovh_domain_zone_record" "g4b_ovh_ns1" {
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "NS"
  ttl       = local.domain_ttl
  target    = "dns11.ovh.net."
}
resource "ovh_domain_zone_record" "g4b_ovh_ns2" {
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "NS"
  ttl       = local.domain_ttl
  target    = "ns11.ovh.net."
}

# ----------------------------------------------------------------------
# CAA
# ----------------------------------------------------------------------
resource "ovh_domain_zone_record" "g4b_ovh_caa_letsencrypt" {
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "CAA"
  ttl       = local.domain_ttl
  target    = "0 issue \"letsencrypt.org; accounturi=https://acme-v02.api.letsencrypt.org/acme/acct/2973688846\""
}
resource "ovh_domain_zone_record" "g4b_ovh_caa_nowildcard" {
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "CAA"
  ttl       = local.domain_ttl
  target    = "0 issuewild \";\""
}

# ----------------------------------------------------------------------
# Web services
# ----------------------------------------------------------------------
resource "ovh_domain_zone_record" "g4b_ovh_apex_v4" {
  for_each  = local.ip_srv_1_v4
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "A"
  ttl       = local.domain_ttl
  target    = each.key
}

resource "ovh_domain_zone_record" "g4b_ovh_apex_v6" {
  for_each  = local.ip_srv_1_v6
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = ""
  fieldtype = "AAAA"
  ttl       = local.domain_ttl
  target    = each.key
}

resource "ovh_domain_zone_record" "g4b_ovh_visio_v4" {
  for_each  = local.ip_srv_1_v4
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = "visio"
  fieldtype = "A"
  ttl       = local.domain_ttl
  target    = each.key
}

resource "ovh_domain_zone_record" "g4b_ovh_visio_v6" {
  for_each  = local.ip_srv_1_v6
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = "visio"
  fieldtype = "AAAA"
  ttl       = local.domain_ttl
  target    = each.key
}

# ----------------------------------------------------------------------
# Work dev server
# ----------------------------------------------------------------------
# Own name for the claude-chef-ui web view on the shared work dev server (fixed port in Gabriel's
# range): the work host name stays out of public repos (Authelia redirect_uri, certificate), and
# the view's cookies, scoped by host name, not port, do not go to colleagues' services under the
# shared name. IPv4 only.
# The view serves a self-signed certificate, so the CAA above does not apply to it; it still keeps
# anyone else from getting a public certificate for this name.
resource "ovh_domain_zone_record" "g4b_ovh_sdev_v4" {
  zone      = data.ovh_domain_zone.g4b_ovh.name
  subdomain = "sdev"
  fieldtype = "A"
  ttl       = local.domain_ttl
  target    = "5.196.197.1" # public (NAT) address of the shared work dev server
}

# ----------------------------------------------------------------------
# Migadu
# ----------------------------------------------------------------------
module "g4b_ovh_migadu" {
  source = "./modules/migadu"
  zone   = data.ovh_domain_zone.g4b_ovh.name
  ttl    = local.domain_ttl
}
