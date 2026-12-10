# Module Security & WAF (`modules/security-waf`)

Ce module fournit une protection périmétrique d'entreprise complète au niveau de la couche applicative (Layer 7) en utilisant **Google Cloud Armor**, combinée avec la gestion d'adresses IP globales statiques, de certificats SSL managés par Google et l'attribution des droits d'accès Zero Trust via **Identity-Aware Proxy (IAP)**.

## 🌟 Fonctionnalités

- **Règles WAF Pré-configurées OWASP Top 10** :
  - `sqli-v33-stable` : Prévention des injections SQL.
  - `xss-v33-stable` : Prévention des attaques Cross-Site Scripting.
  - `lfi-v33-stable` : Protection contre l'inclusion de fichiers locaux (LFI).
  - `rfi-v33-stable` : Protection contre l'inclusion de fichiers distants (RFI).
  - `rce-v33-stable` : Blocage de l'exécution de code à distance.
  - `protocolattack-v33-stable` : Rejet des anomalies et violations de protocoles HTTP.
  - `scannerdetection-v33-stable` : Détection et blocage des scanners de vulnérabilités automatiques.
  - `sessionfixation-v33-stable` : Protection contre la fixation de session.
- **Limitation de Débit Adaptative (Rate Limiting)** :
  - Plafonne le nombre de requêtes autorisées par adresse IP client sur une fenêtre glissante (ex: 120 req/min).
  - En cas de dépassement, applique un blocage temporaire (`rate_based_ban` renvoyant un HTTP 429).
- **Protection Adaptative Cloud Armor (Adaptive Protection)** :
  - Détection des attaques DDoS applicatives de couche 7 par Machine Learning Google.
- **Mode Prévisualisation (Preview Mode)** :
  - Possibilité d'activer les règles en mode journalisation seule sans bloquer le trafic pour observer le comportement lors des phases de démonstration.
- **Gestionnaire SSL & IP** :
  - Réservation d'une adresse IPv4 globale externe pour l'Ingress (`google_compute_global_address.ingress_ip`).
  - Provisionnement d'un certificat SSL managé Google (`google_compute_managed_ssl_certificate.ssl_cert`, renouvellement automatique).
- **Stack External HTTPS Load Balancer pour Cloud Run (`enable_cloudrun_lb = true`)** :
  - **Serverless NEG** (`google_compute_region_network_endpoint_group.cloudrun_neg`) raccordé à `cloudrun_service_name` dans `cloudrun_region`.
  - **Backend Service** (`google_compute_backend_service.cloudrun_backend`, `EXTERNAL_MANAGED`, `HTTPS`) protégé par la politique Cloud Armor WAF, IAP optionnel (`enable_cloudrun_iap`) et journalisation 100 %.
  - **URL Map** (`google_compute_url_map.cloudrun_url_map`), **Target HTTPS Proxy** (`google_compute_target_https_proxy.cloudrun_https_proxy`) et **Global Forwarding Rule :443** (`google_compute_global_forwarding_rule.cloudrun_https_rule`) activés automatiquement dès que `domain_name` et `create_external_ip` sont définis (ou contrôlés via `enable_cloudrun_https_proxy`).
- **Accès Sécurisé IAP Scopé** :
  - En mode Cloud Run LB (`enable_cloudrun_lb = true`), attribue `roles/iap.httpsResourceAccessor` **strictement au Backend Service** (`google_iap_web_backend_service_iam_member.cloudrun_iap_accessor` pour `admin_email` et `cloudrun_iap_additional_accessors` pour `cloudrun_iap_members`).
  - En mode GKE Ingress (`enable_cloudrun_lb = false`), repli sur `google_iap_web_iam_member.iap_accessor` (le Backend Service étant créé par l'Ingress Kubernetes).

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `policy_name` | Nom de la stratégie Cloud Armor | `string` | `"ai-foundation-waf-policy"` | Non |
| `enable_adaptive_protection` | Activer la protection ML Layer 7 | `bool` | `true` | Non |
| `enable_owasp_rules` | Activer le jeu de règles CRS OWASP Top 10 | `bool` | `true` | Non |
| `enable_rate_limiting` | Activer le rate limiting anti-DDoS / anti-bruteforce | `bool` | `true` | Non |
| `rate_limit_threshold_count` | Seuil maximal de requêtes par IP dans la fenêtre | `number` | `120` | Non |
| `rate_limit_interval_sec` | Fenêtre d'évaluation en secondes | `number` | `60` | Non |
| `rate_limit_ban_duration_sec` | Durée du bannissement temporaire en secondes | `number` | `300` | Non |
| `preview_mode` | Mode journalisation seule sans blocage | `bool` | `false` | Non |
| `enforce_sqli_xss` | Appliquer activement SQLi (2000) et XSS (2001) par défaut (`false` optionnel pour démos IAP Profil A) | `bool` | `true` | Non |
| `excluded_upload_paths` | Chemins URL POST exacts exclus de l'inspection OWASP body (évite les faux positifs 403 sur les PDF) | `list(string)` | `["/api/documents/upload"]` | Non |
| `allowed_ip_ranges` | Plages CIDR autorisées (Allowlist, max 10) ; lorsqu'elle est définie, la règle par défaut passe à `deny(403)` | `list(string)` | `[]` | Non |
| `denied_ip_ranges` | Plages IP explicitement bloquées (Blocklist) | `list(string)` | `[]` | Non |
| `create_external_ip` | Réserver une IP globale externe statique | `bool` | `true` | Non |
| `ip_name` | Nom de l'IP externe réservée | `string` | `"ai-foundation-global-ip"` | Non |
| `domain_name` | Nom de domaine pour le certificat SSL managé | `string` | `""` | Non |
| `ssl_cert_name` | Nom de la ressource certificat SSL managé Google | `string` | `"ai-foundation-ssl-cert"` | Non |
| `admin_email` | Principal IAM autorisé sur IAP (email nu préfixé `user:`, ou préfixe explicite `user:`/`group:`/`serviceAccount:`/`domain:`) | `string` | `""` | Non |
| `enable_cloudrun_lb` | Provisionner la stack External HTTPS LB (Serverless NEG + Backend Service WAF/IAP + URL Map + Proxy/Rule HTTPS) devant Cloud Run | `bool` | `false` | Non |
| `cloudrun_service_name` | Nom du service Cloud Run cible rattaché au Serverless NEG si `enable_cloudrun_lb = true` | `string` | `""` | Non |
| `cloudrun_region` | Région GCP du service Cloud Run et du Serverless NEG | `string` | `"europe-west1"` | Non |
| `enable_cloudrun_iap` | Activer Identity-Aware Proxy (IAP) sur le Backend Service Cloud Run | `bool` | `true` | Non |
| `enable_cloudrun_https_proxy` | Activer explicitement le Target HTTPS Proxy et la Forwarding Rule (`null` = auto si `enable_cloudrun_lb`, `domain_name` non vide et `create_external_ip = true`) | `bool` | `null` | Non |
| `cloudrun_iap_members` | Principaux IAM additionnels autorisés `roles/iap.httpsResourceAccessor` strictement sur le Backend Service Cloud Run | `list(string)` | `[]` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `security_policy_id` | Identifiant de la politique de sécurité Cloud Armor |
| `security_policy_name` | Nom de la politique de sécurité Cloud Armor |
| `security_policy_self_link` | URI self_link de la politique Cloud Armor |
| `security_policy_rules` | Liste des règles configurées sur la politique Cloud Armor |
| `external_ip_address` | Adresse IPv4 externe globale réservée |
| `external_ip_name` | Nom de la ressource IP externe |
| `ssl_certificate_id` | Identifiant du certificat SSL managé Google |
| `ssl_certificate_name` | Nom de la ressource certificat SSL |
| `iap_accessor_member` | Principal IAM normalisé disposant de `roles/iap.httpsResourceAccessor` (ou `null`) |
| `cloudrun_iap_accessor_member` | Principal IAM normalisé scopé au Backend Service Cloud Run (ou `null`) |
| `cloudrun_neg_id` | Identifiant du Serverless NEG Cloud Run (si `enable_cloudrun_lb = true`) |
| `cloudrun_backend_service_id` | Identifiant du Backend Service External HTTPS Cloud Run (exposé en racine sous `cloudrun_lb_backend_service_id`) |
| `cloudrun_backend_service_name` | Nom court du Backend Service Cloud Run |
| `cloudrun_url_map_id` | Identifiant de l'URL Map External HTTPS Cloud Run |
| `cloudrun_https_forwarding_rule_id` | Identifiant de la Global Forwarding Rule HTTPS `:443` Cloud Run |
| `cloudrun_https_url` | URL HTTPS frontale Cloud Run (`https://<domain_name>`) lorsque le proxy HTTPS est actif |

## 💡 Exemple d'Utilisation

```hcl
module "waf" {
  source = "./modules/security-waf"

  project_id                 = "mon-projet-gcp"
  policy_name                = "demo-ai-waf"
  enable_owasp_rules         = true
  enable_rate_limiting       = true
  rate_limit_threshold_count = 100
  domain_name                = "demo.altostrat.com"
  admin_email                = "ingenieur-ia@example.com"
  enable_cloudrun_lb         = true
  cloudrun_service_name      = "ai-base-cloudrun-app"
  cloudrun_region            = "europe-west1"
  cloudrun_iap_members       = ["group:ai-reviewers@example.com"]
}
```
