# 01 - pfSense : segmentation et filtrage

## Objectif

Installer pfSense comme pare-feu central et découper le réseau en zones isolées, avec un filtrage explicite entre elles.

## Machine virtuelle

- 2 cœurs, 2 Go de RAM, disque de 20 Go
- 5 cartes réseau, une par zone

| Carte VMware | Interface pfSense | Branchement | Zone |
|---|---|---|---|
| 1 | em0 | NAT | WAN |
| 2 | em1 | VMnet2 (host-only) | LAN |
| 3 | em2 | LAN Segment `LAN_USERS` | USERS |
| 4 | em3 | LAN Segment `DMZ` | DMZ |
| 5 | em4 | LAN Segment `LAN_ATTAQUE` | ATTAQUE |

La correspondance carte VMware / interface pfSense a été vérifiée par les adresses MAC.

## Adressage

| Interface | Adresse | DHCP |
|---|---|---|
| WAN | DHCP (NAT VMware) | - |
| LAN | 10.10.10.254/24 | 10.10.10.100 - 10.10.10.200 |
| USERS | 10.10.20.254/24 | 10.10.20.100 - 10.10.20.200 |
| DMZ | 10.10.30.254/24 | Non (adresses fixes) |
| ATTAQUE | 10.10.99.254/24 | 10.10.99.100 - 10.10.99.200 |

## Configuration générale

- Hostname `fw01`, domaine `lab.local`, fuseau Europe/Paris
- Mot de passe administrateur par défaut remplacé
- WAN : options « Block RFC1918 » et « Block bogon » désactivées, car le WAN du lab est lui-même une adresse privée derrière le NAT VMware. Sur un pare-feu directement exposé à Internet, elles resteraient activées.
- Résolveur DNS (Unbound) actif sur toutes les interfaces
- Domain override : les requêtes `lab.local` sont envoyées au contrôleur de domaine (10.10.10.10)

## Règles de pare-feu

Principe : tout est bloqué par défaut sur les nouvelles interfaces, seuls les flux nécessaires sont ouverts. Un alias `RFC1918` (10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16) permet d'autoriser « Internet uniquement » en inversant la destination.

### USERS

| # | Action | Source | Destination | Port | Rôle |
|---|---|---|---|---|---|
| 1 | Pass | USERS subnets | USERS address | 53 TCP/UDP | DNS vers pfSense |
| 2 | Pass | USERS subnets | LAN subnets | tous | Accès aux serveurs (à restreindre aux ports AD) |
| 3 | Block | USERS subnets | DMZ subnets | tous | Pas d'accès direct à la DMZ |
| 4 | Block | USERS subnets | ATTAQUE subnets | tous | Isolation de la zone d'attaque |
| 5 | Pass | USERS subnets | ! RFC1918 | tous | Internet uniquement |

### DMZ

| # | Action | Source | Destination | Port | Rôle |
|---|---|---|---|---|---|
| 1 | Pass | DMZ subnets | DMZ address | 53 TCP/UDP | DNS vers pfSense |
| 2 | Pass | DMZ subnets | ! RFC1918 | tous | Internet uniquement |

Aucun accès de la DMZ vers les réseaux internes : un serveur compromis ne peut pas servir de rebond.

### ATTAQUE

| # | Action | Source | Destination | Rôle |
|---|---|---|---|---|
| 1 | Pass | ATTAQUE subnets | DMZ subnets | Cible des tests |
| 2 | Pass | ATTAQUE subnets | USERS subnets | Cible des tests |

Pas d'accès au LAN ni à Internet.

### LAN

Règles par défaut (anti-lockout et « allow LAN to any »).

## Vérifications

- Ping de l'hôte vers 10.10.10.254 : OK
- Ping de pfSense vers 8.8.8.8 : OK
- Résolution DNS depuis pfSense : OK
- Résolution de `dc01.lab.local` via le domain override : OK

## Problèmes rencontrés

| Symptôme | Cause | Correction |
|---|---|---|
| L'installeur ne joint pas les serveurs Netgate | WAN laissé en mode STATIC sans adresse | Passage du WAN en DHCP |
| L'hôte ne joint pas 10.10.10.254 | Cartes 2 et 3 inversées dans VMware (em1 sur un LAN Segment) | Carte 2 rebranchée sur VMnet2 |
| Les serveurs ne joignent plus rien | VM pfSense éteinte | pfSense doit démarrer en premier et s'arrêter en dernier |

## Sauvegarde

- Snapshot VMware après configuration
- Export XML de la configuration conservé hors du dépôt (contient le hash du mot de passe admin et la clé privée du certificat web)
