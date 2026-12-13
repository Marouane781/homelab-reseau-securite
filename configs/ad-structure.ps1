# Création de la structure Active Directory du lab (lab.local)
# A exécuter sur DC01 dans PowerShell en administrateur.
# Aucun mot de passe n'est stocké : il est demandé à l'exécution.

# --- Unités d'organisation ---
New-ADOrganizationalUnit -Name "LAB" -Path "DC=lab,DC=local"
foreach ($ou in "Utilisateurs","Groupes","Ordinateurs","Serveurs") {
    New-ADOrganizationalUnit -Name $ou -Path "OU=LAB,DC=lab,DC=local"
}
foreach ($svc in "Direction","Informatique","Comptabilite") {
    New-ADOrganizationalUnit -Name $svc -Path "OU=Utilisateurs,OU=LAB,DC=lab,DC=local"
}

# --- Groupes de sécurité par service ---
foreach ($svc in "Direction","Informatique","Comptabilite") {
    New-ADGroup -Name "GG_$svc" -GroupScope Global -GroupCategory Security `
        -Path "OU=Groupes,OU=LAB,DC=lab,DC=local"
}

# --- Utilisateurs fictifs ---
$mdp = Read-Host "Mot de passe initial des utilisateurs" -AsSecureString
$users = @(
    @{Prenom="Alice";  Nom="Martin";  Svc="Direction"},
    @{Prenom="Karim";  Nom="Benali";  Svc="Informatique"},
    @{Prenom="Sophie"; Nom="Durand";  Svc="Comptabilite"},
    @{Prenom="Lucas";  Nom="Petit";   Svc="Comptabilite"}
)
foreach ($u in $users) {
    $login = ($u.Prenom.Substring(0,1) + $u.Nom).ToLower()
    New-ADUser -Name "$($u.Prenom) $($u.Nom)" -GivenName $u.Prenom -Surname $u.Nom `
        -SamAccountName $login -UserPrincipalName "$login@lab.local" `
        -Path "OU=$($u.Svc),OU=Utilisateurs,OU=LAB,DC=lab,DC=local" `
        -AccountPassword $mdp -Enabled $true -ChangePasswordAtLogon $true
    Add-ADGroupMember -Identity "GG_$($u.Svc)" -Members $login
}

# --- Les ordinateurs joints au domaine arrivent dans OU=Ordinateurs ---
redircmp "OU=Ordinateurs,OU=LAB,DC=lab,DC=local"
