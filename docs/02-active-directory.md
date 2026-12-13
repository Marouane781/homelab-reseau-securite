# 02 - Active Directory

> En cours de réalisation.

## Objectif

Centraliser l'identité et l'administration des postes : domaine Active Directory, DNS, structure par service, poste client joint au domaine, puis stratégies de groupe.

## Contrôleur de domaine DC01

- Windows Server 2022 Standard (Expérience de bureau), 2 cœurs, 4 Go de RAM, 60 Go
- Réseau LAN (VMnet2), IP fixe 10.10.10.10/24, passerelle 10.10.10.254
- Rôle AD DS, nouvelle forêt `lab.local`, nom NetBIOS `LAB`, DNS intégré

Installation en PowerShell :

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "lab.local" -DomainNetbiosName "LAB" -InstallDns
```

## DNS

- Le DC est son propre serveur DNS (127.0.0.1)
- Redirecteur vers pfSense (10.10.10.254) pour les noms Internet
- Côté pfSense, domain override `lab.local` vers 10.10.10.10, pour que les postes des autres zones trouvent le domaine

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 127.0.0.1
Set-DnsServerForwarder -IPAddress 10.10.10.254
```

## Structure de l'annuaire

```
lab.local
└── LAB
    ├── Utilisateurs
    │   ├── Direction
    │   ├── Informatique
    │   └── Comptabilite
    ├── Groupes        GG_Direction, GG_Informatique, GG_Comptabilite
    ├── Ordinateurs    (cible par défaut des postes joints, via redircmp)
    └── Serveurs
```

Script de création : [`configs/ad-structure.ps1`](../configs/ad-structure.ps1)

## Poste client PC-USER01

- Windows 11 Entreprise, zone USERS (DHCP 10.10.20.x)
- Jonction au domaine : à documenter

## Stratégies de groupe

À venir.

## Problèmes rencontrés

| Symptôme | Cause | Correction |
|---|---|---|
| `ping google.com` échoue alors que `ping 8.8.8.8` fonctionne | Échec DNS mis en cache par Windows pendant que pfSense était éteint | `ipconfig /flushdns` |
| « Install VMware Tools » échoue | Serveur de mise à jour VMware indisponible depuis le rachat par Broadcom | Tools ignorés, non bloquants |
