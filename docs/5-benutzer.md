# 5. Benutzerverwaltung

## 5.1 Konzept: zwei Konten pro Person

Jede Person erhielt zwei Konten nach einem festen Namensschema:

| Konto | Verwendung | Domänen-Admin |
|---|---|:---:|
| `alice-user` | E-Mail, Browser, Dokumente | nein |
| `alice-admin` | ausschließlich Verwaltung | ja |

*Tabelle 2: Kontentrennung*

Der Gedanke dahinter: Die meisten Angriffe beginnen mit etwas Alltäglichem, etwa einem Link in einer E-Mail. Passiert das in einer Sitzung ohne Adminrechte, bleibt der Schaden begrenzt. Außerdem lassen sich beide Kontotypen getrennt überwachen und mit unterschiedlich strengen Regeln versehen.

## 5.2 Anlegen der Konten

Bei fünf Personen entstehen zehn Konten. Statt zehnmal denselben Befehl zu tippen, wurde eine Schleife verwendet:

```powershell
$ou = "OU=Benutzer,OU=Corp,DC=corp,DC=internal"

foreach ($person in "alice", "bob", "carol", "dave", "erin") {
    foreach ($typ in "admin", "user") {
        $name = "$person-$typ"
        New-ADUser -Name $name -SamAccountName $name `
          -UserPrincipalName "$name@corp.internal" -Path $ou `
          -AccountPassword (Read-Host "Passwort für $name" -AsSecureString) `
          -Enabled $true
    }
}
```

*Listing 4: Zwei Konten pro Person*

Die Passwörter werden einzeln abgefragt und stehen damit weder im Skript noch in der Befehlshistorie. Die Kontrolle bestätigte, dass alle zehn Konten aktiv sind und in der OU `Benutzer` liegen.

Danach wurden alle Admin-Konten in einem Schritt berechtigt. Der Filter nutzt das Namensschema aus:

```powershell
Get-ADUser -Filter 'SamAccountName -like "*-admin"' -SearchBase $ou |
  ForEach-Object { Add-ADGroupMember -Identity "Domänen-Admins" -Members $_ }
```

Auf einem englischen Server heißt die Gruppe `Domain Admins`.

## 5.3 Absichern des eingebauten Administrators

Das Konto `Administrator` gibt es in jeder Domäne. Ein Angreifer muss den Namen also nicht erraten, und die normale Kontosperrung nach Fehlversuchen greift bei diesem Konto standardmäßig nicht. Deshalb bekam es ein neues Passwort und wurde deaktiviert:

```powershell
Set-ADAccountPassword -Identity "Administrator" -Reset -NewPassword (Read-Host "Neues Passwort" -AsSecureString)
Disable-ADAccount -Identity "Administrator"
```

> [!WARNING]
> Die Reihenfolge ist entscheidend. Zuerst muss ein persönliches Admin-Konto nachweislich funktionieren, erst dann darf der eingebaute Administrator deaktiviert werden. Andernfalls sperrt man sich aus der eigenen Domäne aus.

```text
PS> Get-ADUser Administrator | Select Name, Enabled
Administrator   False
```

*Ausgabe 6: Deaktiviertes Standardkonto*

## 5.4 Nachweis der Rechtetrennung

Ob ein Konzept funktioniert, zeigt erst der Versuch, es zu umgehen. Geprüft wurden daher beide Seiten.

**Das Admin-Konto hat die erwarteten Rechte:**

```text
PS> whoami /groups
Gruppenname                                    SID
CORP\Domänen-Admins                            S-1-5-21-...-512
Verbindliche Beschriftung\Hohe Verbindlichkeitsstufe   S-1-16-12288
```

*Ausgabe 7: Gruppen von `alice-admin`, gekürzt*

Die Endung `-512` kennzeichnet in jeder Domäne die Domänen-Admins, unabhängig von der Sprache. Die hohe Verbindlichkeitsstufe zeigt, dass die PowerShell tatsächlich mit erhöhten Rechten läuft.

**Das Benutzerkonto wird abgewiesen:** Die RDP-Anmeldung am Domain Controller mit `alice-user` endete mit dem Fehlercode `0x2407`. Auf einem DC dürfen sich standardmäßig nur Administratoren per Remotedesktop anmelden. Die Ablehnung war also das gewünschte Ergebnis.

<details>
<summary><b>Verständnisfrage:</b> Warum genügt es nicht, sich die Gruppenliste anzusehen?</summary>

Die Gruppenliste zeigt, was eingestellt ist. Der abgewiesene Anmeldeversuch zeigt, dass die Einstellung auch wirkt. Für einen belastbaren Nachweis braucht es beides.
</details>

---

Zurück: [4. Verzeichnisstruktur und DNS](4-verzeichnis-und-dns.md) · [Übersicht](../README.md) · Weiter: [6. Weitere Teilnehmer und Ausfalltest](6-teilnehmer-und-ausfall.md)
