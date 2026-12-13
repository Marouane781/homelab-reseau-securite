# Homelab réseau & sécurité

Infrastructure d'entreprise simulée en machines virtuelles, construite de A à Z pour mettre en pratique l'administration réseau/système et la cybersécurité : segmentation, pare-feu, Active Directory, supervision, puis attaque et défense de l'ensemble.

Projet personnel réalisé en parallèle de ma formation d'ingénieur Réseaux & Sécurité (Efrei, en apprentissage).

## Architecture

```
                    Internet (NAT VMware)
                            │
                     ┌──────┴──────┐
                     │   pfSense   │  pare-feu / routeur / DNS / DHCP
                     └─┬───┬───┬───┬┘
        ┌──────────────┘   │   │   └───────────────┐
   LAN 10.10.10.0/24   USERS 10.10.20.0/24   DMZ 10.10.30.0/24   ATTAQUE 10.10.99.0/24
   DC01 (AD DS, DNS)   PC-USER01 (Win 11)    Serveur web          Kali Linux
```

| Zone | Réseau | Rôle |
|---|---|---|
| WAN | NAT VMware (DHCP) | Accès Internet |
| LAN | 10.10.10.0/24 | Serveurs (contrôleur de domaine) et poste d'administration |
| USERS | 10.10.20.0/24 | Postes utilisateurs joints au domaine |
| DMZ | 10.10.30.0/24 | Services exposés, isolés du réseau interne |
| ATTAQUE | 10.10.99.0/24 | Machine d'attaque pour les tests d'intrusion |

## Environnement

- Hyperviseur : VMware Workstation Pro
- Hôte : Windows, 16 Go de RAM, CPU 10 cœurs / 16 threads
- Pare-feu : pfSense CE 2.9.2
- Annuaire : Windows Server 2022 (Active Directory, domaine `lab.local`)
- Postes : Windows 11 Entreprise

## Avancement

| Phase | Contenu | Statut |
|---|---|---|
| 0 | Préparation (hyperviseur, ISO, organisation) | Terminé |
| 1 | pfSense : segmentation, DHCP, règles de pare-feu | Terminé |
| 2 | Active Directory : domaine, OU, groupes, utilisateurs, GPO, poste client | En cours |
| 3 | DMZ : serveur web Debian en HTTPS | À venir |
| 4 | VPN d'accès distant | À venir |
| 5 | Supervision et SIEM (Wazuh) | À venir |
| 6 | Sauvegardes et test de restauration | À venir |
| 7 | Attaque / détection / remédiation | À venir |

## Documentation

- [00 - Préparation](docs/00-preparation.md)
- [01 - pfSense](docs/01-pfsense.md)
- [02 - Active Directory](docs/02-active-directory.md)

## Compétences mises en œuvre

Virtualisation, adressage IP et segmentation, routage et filtrage (pfSense), DHCP, DNS (résolveur, redirection, domain override), Active Directory, PowerShell, durcissement, supervision, tests d'intrusion, documentation technique.

## Sécurité du dépôt

Aucun mot de passe, hash ou clé privée n'est publié. Les exports de configuration sont nettoyés avant publication.
