# 3. Benutzer und Adminrechte

Ziel: Niemand arbeitet im Alltag mit Adminrechten, und das bekannteste Angriffsziel der Domäne ist abgeschaltet.

## Zwei Konten pro Person

| Konto | Zweck | Domänen-Admin |
|---|---|---|
| `alice-user` | Mail, Browser, Dokumente | nein |
| `alice-admin` | nur Verwaltung | ja |

Fängt sich `alice-user` Schadsoftware ein, hat der Angreifer damit noch keine Rechte über die Domäne. Außerdem lassen sich beide Kontotypen getrennt überwachen und mit unterschiedlichen Richtlinien versehen.

```powershell
$ou = "OU=Benutzer,OU=Corp,DC=corp,DC=internal"

foreach ($person in "alice", "bob", "carol") {
    foreach ($typ in "admin", "user") {
        $name = "$person-$typ"
        New-ADUser -Name $name -SamAccountName $name `
          -UserPrincipalName "$name@corp.internal" -Path $ou `
          -AccountPassword (Read-Host "Passwort für $name" -AsSecureString) `
          -Enabled $true
    }
}
```

`Read-Host -AsSecureString` hält die Passwörter aus Skript und Historie heraus. Das fertige Skript: [`scripts/new-domain-users.ps1`](../scripts/new-domain-users.ps1)

## Distinguished Names lesen

```powershell
Get-ADUser -Filter * -SearchBase $ou -Properties PasswordLastSet |
  Select-Object Name, Enabled, PasswordLastSet, DistinguishedName
```

Jedes Objekt hat im Verzeichnis eine eindeutige Adresse. Man liest sie von links nach rechts, vom Objekt zur Wurzel:

```text
CN=alice-admin , OU=Benutzer,OU=Corp , DC=corp,DC=internal
Objekt           Organisationseinheit  Domäne
```

## Admin-Konten berechtigen

```powershell
Get-ADUser -Filter 'SamAccountName -like "*-admin"' -SearchBase $ou |
  ForEach-Object { Add-ADGroupMember -Identity "Domänen-Admins" -Members $_ }

Get-ADGroupMember "Domänen-Admins" | Select-Object Name
```

Auf einem englischen Server heißt die Gruppe `Domain Admins`.

## Eingebauten Administrator absichern

Der Name steht von vornherein fest, und die normale Kontosperrung greift bei ihm standardmäßig nicht. Das macht ihn zum beliebten Ziel.

> [!WARNING]
> Zuerst mit einem eigenen `-admin`-Konto anmelden und die Rechte prüfen. Wer die Reihenfolge umdreht, sperrt sich aus.

```powershell
Set-ADAccountPassword -Identity "Administrator" -Reset -NewPassword (Read-Host "Neues Passwort" -AsSecureString)
Disable-ADAccount -Identity "Administrator"
Get-ADUser "Administrator" | Select-Object Name, Enabled
```

## Prüfen

| Test | Ergebnis |
|---|---|
| `whoami /groups` als `alice-admin` | Gruppe mit SID-Endung `-512` ist aktiv |
| RDP auf DC1 als `alice-user` | abgelehnt (Fehlercode `0x2407`) |
| `Administrator` | `Enabled = False` |

Die Ablehnung im zweiten Test ist gewollt: Auf einem DC dürfen sich standardmäßig nur Administratoren per RDP anmelden.

Weiter mit [Zweiter DC und Clients](04-zweiter-dc-und-clients.md)
