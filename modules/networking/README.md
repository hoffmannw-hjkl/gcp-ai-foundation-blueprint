# Module Networking (`modules/networking`)

Ce module provisionne la colonne vertébrale réseau de la zone d'atterrissage (Landing Zone) pour les architectures IA sur Google Cloud. Il est conçu pour respecter strictement les contraintes de sécurité d'entreprise et les politiques d'organisation **Argolis** (interdiction d'adresses IP externes directes).

## 🌟 Fonctionnalités

- **VPC Custom Mode** : Réseau privé isolé en mode régional.
- **Sous-réseau Principal & Plages Secondaires** :
  - Plage primaire pour les nœuds de calcul, machines virtuelles et connecteurs VPC Serverless (`10.10.0.0/20`).
  - Plage secondaire dédiée aux Pods Kubernetes (`10.20.0.0/16` par défaut, soit 65 536 adresses).
  - Plage secondaire dédiée aux Services Kubernetes (`10.30.0.0/20` par défaut, soit 4 096 adresses).
- **Private Google Access** : Permet aux ressources sans IP publique d'interroger les APIs Google Cloud (Vertex AI, BigQuery, Cloud Storage) via les adresses IP privées virtuelles de Google.
- **Passerelle Cloud Router & Cloud NAT** : Egress Internet entièrement managé et sécurisé avec allocation automatique d'IPs de sortie (`AUTO_ONLY`) et journalisation filtrée par défaut sur `ERRORS_ONLY` (contrôle FinOps ; configurable sur `ALL` ou `TRANSLATIONS_ONLY`).
- **Private Service Access (PSA)** : Réservation optionnelle d'un bloc CIDR interne (`/16`) et peering direct avec `servicenetworking.googleapis.com` pour la connectivité privée vers Cloud SQL, Memorystore ou les Vertex AI Private Endpoints (désactivé automatiquement au niveau racine hors GKE pour éviter des ressources inutiles).
- **Private Cloud DNS & Route `restricted.googleapis.com` (Support VPC-SC)** : Lorsque `enable_restricted_googleapis_dns = true`, active `dns.googleapis.com`, crée la zone Cloud DNS privée `google_dns_managed_zone.restricted_googleapis` (`googleapis.com.`), les enregistrements CNAME `*.googleapis.com.` → `restricted.googleapis.com.` et A (`199.36.153.4`, `199.36.153.5`, `199.36.153.6`, `199.36.153.7`), ainsi que la route VPC personnalisée `199.36.153.4/30` via le backbone privé Google.
- **Cloud Secure Web Proxy (SWP) — Egress L7 Zero-Trust pour Agents IA** : Lorsque `enable_secure_web_proxy = true`, active `networkservices.googleapis.com` et `networksecurity.googleapis.com`, provisionne un sous-réseau proxy-only dédié (`purpose = "REGIONAL_MANAGED_PROXY"`, `role = "ACTIVE"`, `swp_proxy_subnet_cidr = "10.10.240.0/23"`), une passerelle Envoy régionale `SECURE_WEB_GATEWAY` en mode `NEXT_HOP_ROUTING_MODE` (`port 443`, `delete_swg_autogen_router_on_destroy = true`), une liste d'URLs approuvées (`google_network_security_url_lists.agent_egress_allowlist`) et une politique à deux règles : **ALLOW** sur la liste blanche (priorité `1000`) et **DENY** par défaut (priorité `65000`) pour bloquer l'exfiltration de données par prompt injection.
- **Règles de Pare-feu Zero Trust (journalisation `INCLUDE_ALL_METADATA`)** :
  - Ingress IAP (`35.235.240.0/20`, port `22` par défaut) ciblé sur `bastion_service_account_email` (ou tag `allow-iap`), désactivable via `create_iap_firewall_rule = false` lorsque la règle SA-scoped est déléguée à `modules/bastion`.
  - Ingress pour les Health Checks des Load Balancers Google Cloud (`35.191.0.0/16`, `130.211.0.0/22`).
  - Communication interne scopée au sein du VPC sur les ports TCP/UDP autorisés (`internal_allowed_tcp_ports` / `internal_allowed_udp_ports`, excluant SSH 22 contre les mouvements latéraux).

## 📥 Entrées (Inputs)

| Nom | Description | Type | Défaut | Requis |
| :--- | :--- | :--- | :--- | :---: |
| `project_id` | ID du projet Google Cloud cible | `string` | - | **Oui** |
| `region` | Région GCP pour le sous-réseau et Cloud NAT | `string` | `"europe-west1"` | Non |
| `network_name` | Nom du réseau VPC | `string` | `"ai-foundation-vpc"` | Non |
| `subnet_name` | Nom du sous-réseau principal | `string` | `"ai-foundation-subnet"` | Non |
| `subnet_cidr` | Plage CIDR primaire pour les nœuds/VMs | `string` | `"10.10.0.0/20"` | Non |
| `pods_cidr_name` | Nom de la plage secondaire pour les Pods GKE | `string` | `"gke-pods"` | Non |
| `pods_cidr` | Plage CIDR secondaire pour les Pods GKE | `string` | `"10.20.0.0/16"` | Non |
| `services_cidr_name` | Nom de la plage secondaire pour les Services GKE | `string` | `"gke-services"` | Non |
| `services_cidr` | Plage CIDR secondaire pour les Services GKE | `string` | `"10.30.0.0/20"` | Non |
| `enable_flow_logs` | Activer les VPC Flow Logs pour l'audit de sécurité | `bool` | `true` | Non |
| `enable_private_service_access` | Allouer et appairer la plage Private Service Access | `bool` | `true` | Non |
| `psa_prefix_length` | Longueur du masque de sous-réseau pour PSA | `number` | `16` | Non |
| `enable_firewall_logs` | Activer la télémétrie Cloud Logging (`INCLUDE_ALL_METADATA`) sur les règles pare-feu VPC | `bool` | `true` | Non |
| `nat_log_filter` | Filtre de logs Cloud NAT (`ERRORS_ONLY`, `ALL` ou `TRANSLATIONS_ONLY`) | `string` | `"ERRORS_ONLY"` | Non |
| `create_iap_firewall_rule` | Créer la règle pare-feu IAP dans ce module (`false` si déléguée à `modules/bastion`) | `bool` | `true` | Non |
| `iap_allowed_ports` | Ports TCP autorisés depuis la plage IAP (`35.235.240.0/20`) | `list(string)` | `["22"]` | Non |
| `bastion_service_account_email` | Service Account du Bastion ciblé par la règle `allow_iap` (repli sur tag `allow-iap` si vide) | `string` | `""` | Non |
| `internal_allowed_tcp_ports` | Ports TCP internes autorisés entre plages VPC primaire/Pods/Services (exclut SSH 22) | `list(string)` | `["80", "443", "8080", "8443", "5432", "6379", "10250"]` | Non |
| `internal_allowed_udp_ports` | Ports UDP internes autorisés entre plages VPC primaire/Pods/Services | `list(string)` | `["53"]` | Non |
| `enable_restricted_googleapis_dns` | Créer la zone Cloud DNS privée `googleapis.com.` → `restricted.googleapis.com` (`199.36.153.4/30`) et la route VPC pour VPC-SC | `bool` | `false` | Non |
| `enable_secure_web_proxy` | Déployer Cloud Secure Web Proxy (SWP) en `NEXT_HOP_ROUTING_MODE` avec liste blanche L7 et règle DENY par défaut | `bool` | `false` | Non |
| `swp_proxy_subnet_cidr` | Plage CIDR `/23` dédiée au sous-réseau proxy-only SWP (`REGIONAL_MANAGED_PROXY`) | `string` | `"10.10.240.0/23"` | Non |
| `swp_allowed_urls` | Motifs URL/FQDN sortants approuvés pour les agents IA et outils MCP via SWP | `list(string)` | `["googleapis.com/*", "*.googleapis.com/*", "pypi.org/*", "files.pythonhosted.org/*", "github.com/*"]` | Non |
| `labels` | Labels FinOps appliqués aux ressources compatibles (ex. passerelle SWP) | `map(string)` | `{}` | Non |

## 📤 Sorties (Outputs)

| Nom | Description |
| :--- | :--- |
| `network_id` | Identifiant du réseau VPC |
| `network_name` | Nom du réseau VPC |
| `network_self_link` | URI self_link du réseau VPC |
| `subnet_id` | Identifiant du sous-réseau primaire |
| `subnet_name` | Nom du sous-réseau primaire |
| `subnet_self_link` | URI self_link du sous-réseau primaire |
| `subnet_cidr` | Plage CIDR primaire |
| `pods_secondary_range_name` | Nom de la plage secondaire des Pods GKE |
| `services_secondary_range_name` | Nom de la plage secondaire des Services GKE |
| `router_name` | Nom du Cloud Router |
| `nat_name` | Nom de la passerelle Cloud NAT |
| `nat_log_filter` | Niveau actif du filtre de logs Cloud NAT |
| `private_service_access_enabled` | Indique si Private Service Access (`/16` + peering) est provisionné |
| `restricted_dns_zone_name` | Nom de la zone Cloud DNS privée `restricted.googleapis.com` (si activée) |
| `restricted_googleapis_cname_rrdatas` | Cibles CNAME pour `*.googleapis.com.` dans la zone DNS privée restreinte |
| `restricted_googleapis_a_rrdatas` | VIPs A (`199.36.153.4`–`.7`) pour `restricted.googleapis.com.` |
| `restricted_googleapis_route_dest_range` | Plage CIDR destination (`199.36.153.4/30`) de la route VPC personnalisée |
| `swp_gateway_id` | Identifiant de la passerelle Cloud Secure Web Proxy (ou `null` si inactive) |
| `swp_gateway_addresses` | Adresses IP internes allouées à la passerelle SWP |
| `swp_policy_id` | Identifiant de la politique de sécurité SWP |
| `swp_url_list_id` | Identifiant de la liste blanche URLs L7 SWP |
| `swp_proxy_subnet_id` | Identifiant du sous-réseau `REGIONAL_MANAGED_PROXY` dédié à SWP |
| `swp_config` | Vue structurée d'inspection de la configuration SWP (mode, priorités ALLOW/DENY, URLs autorisées, ou `null`) |

## 💡 Exemple d'Utilisation

```hcl
module "networking" {
  source = "./modules/networking"

  project_id                       = "mon-projet-gcp"
  region                           = "europe-west1"
  network_name                     = "ai-demo-vpc"
  subnet_name                      = "ai-demo-subnet"
  nat_log_filter                   = "ERRORS_ONLY"
  enable_private_service_access    = true
  enable_restricted_googleapis_dns = true
}
```
