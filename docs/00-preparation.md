# 00 - Préparation

## Objectif

Mettre en place l'environnement de virtualisation et l'organisation du lab.

## Matériel

- Hôte Windows, 16 Go de RAM, CPU 10 cœurs / 16 threads, virtualisation matérielle activée
- Lab stocké sur un disque secondaire (D:) pour ne pas saturer le disque système

## Logiciels et images

| Élément | Usage |
|---|---|
| VMware Workstation Pro | Hyperviseur (gratuit pour usage personnel) |
| Netgate Installer (pfSense CE) | Pare-feu / routeur |
| Windows Server 2022 (évaluation) | Contrôleur de domaine |
| Windows 11 Entreprise (évaluation) | Poste utilisateur |
| Debian 13 netinst | Serveur web de la DMZ |

## Organisation des fichiers

```
D:\Homelab\
├── ISO\       images d'installation
├── VM\        un sous-dossier par machine virtuelle
└── configs\   exports de configuration (non publiés bruts)
```

## Choix techniques

- **Réseaux internes** : un réseau host-only (VMnet2) pour le LAN, afin que l'hôte puisse administrer pfSense ; des LAN Segments VMware (réseaux totalement internes) pour USERS, DMZ et ATTAQUE.
- **Disques à allocation dynamique** : l'espace n'est consommé qu'au fur et à mesure.
- **Snapshots** avant chaque étape importante, pour pouvoir revenir en arrière.

## Remarque

Depuis le rachat par Broadcom, le bouton « Install VMware Tools » de Workstation peut échouer (« Could not find component on update server ») : le serveur de mise à jour n'est plus disponible. Les VMware Tools peuvent être installés manuellement à partir de l'ISO fournie avec Workstation ou du portail Broadcom ; ils ne sont pas indispensables au fonctionnement du lab.
