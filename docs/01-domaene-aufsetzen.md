# 1. Domäne aufsetzen

Ziel: Aus einem frischen Windows Server 2022 wird der erste Domain Controller einer neuen Gesamtstruktur.

## Erste Anmeldung

Der Zugriff läuft per Remotedesktop mit dem lokalen Konto `.\Administrator`. Beim ersten Login verlangt Windows ein neues Passwort. Wird es abgelehnt, liegt es meist an den Komplexitätsregeln, an zu viel Ähnlichkeit mit dem alten Passwort oder an der Tastaturbelegung in der RDP-Sitzung.

## Hostname setzen

Der Name kommt zuerst, weil er sich nach dem Hochstufen nur noch umständlich ändern lässt.

```powershell
Rename-Computer -NewName "DC1" -Restart
```

## Netzwerk vorbereiten

Ein DC braucht eine feste IP und fragt beim DNS sich selbst, denn die DNS-Rolle übernimmt er gleich mit.

```powershell
Get-NetIPConfiguration
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
```

Den Interface-Namen aus der ersten Ausgabe übernehmen, er heißt nicht überall `Ethernet`.

## Rolle installieren und hochstufen

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

Install-ADDSForest `
  -DomainName "corp.internal" `
  -DomainNetbiosName "CORP" `
  -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM-Passwort" -AsSecureString)
```

Für die **erste** Domäne ist `Install-ADDSForest` richtig. `Install-ADDSDomainController` kommt erst beim zweiten Server zum Einsatz.

Das DSRM-Passwort wird abgefragt und nicht in den Befehl geschrieben. Sonst stünde es im Klartext in der PowerShell-Historie.

Die Warnung zur fehlenden DNS-Delegierung ist bei einer neuen Gesamtstruktur normal. Danach startet der Server von selbst neu.

Wer lieber klickt: Im Server-Manager führt der Weg über *Verwalten*, *Rollen und Features hinzufügen* und danach *Server zu einem Domänencontroller heraufstufen* zum selben Ergebnis.

## Prüfen

```powershell
Get-Service NTDS, DNS, Netlogon, KDC | Select-Object Name, Status
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, DomainRole
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, PDCEmulator
Get-ADForest | Select-Object Name, ForestMode, SchemaMaster
```

| Prüfung | Erwartet |
|---|---|
| Dienste | alle vier `Running` |
| `DomainRole` | `5`, also Domain Controller mit PDC-Emulator |
| `PDCEmulator`, `SchemaMaster` | `DC1.corp.internal` |

## Was sich beim Anmelden ändert

| | Vorher | Nachher |
|---|---|---|
| Konto | `.\Administrator` | `CORP\Administrator` |
| Gespeichert in | lokaler SAM-Datenbank | Active Directory |
| Geprüft durch | den Server selbst | den Domain Controller (Kerberos) |
| Gültig | nur auf diesem Server | in der ganzen Domäne |

Ein Domain Controller hat keine lokalen Benutzerkonten mehr. Das alte lokale Administratorkonto wird zum Domänenadministrator, das Passwort bleibt gleich.

Domänenkonten lassen sich auf zwei Arten schreiben: `CORP\alice-admin` (NetBIOS) oder `alice-admin@corp.internal` (User Principal Name). Unter welchem Konto die Sitzung läuft, zeigen diese Abfragen:

```powershell
whoami          # corp\alice-admin
whoami /upn     # alice-admin@corp.internal
whoami /fqdn    # voller Pfad im Verzeichnis
$env:USERDOMAIN # CORP
```

Weiter mit [OUs und DNS](02-ous-und-dns.md)
