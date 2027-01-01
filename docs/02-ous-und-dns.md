# 2. OUs und DNS

Ziel: Eine Struktur, an die man später Richtlinien und Rechte hängen kann, dazu Namensauflösung in beide Richtungen.

```text
corp.internal
├── Domain Controllers   (Standard, bleibt unverändert)
└── Corp
    ├── Benutzer
    ├── Gruppen
    └── Computer
```

Alles in diesem Schritt steckt auch in [`scripts/setup-directory.ps1`](../scripts/setup-directory.ps1).

## OUs anlegen

```powershell
$baseDN = "DC=corp,DC=internal"

New-ADOrganizationalUnit -Name "Corp" -Path $baseDN
"Benutzer", "Gruppen", "Computer" | ForEach-Object {
    New-ADOrganizationalUnit -Name $_ -Path "OU=Corp,$baseDN"
}

Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
```

## Warum überhaupt eigene OUs?

- **Gruppenrichtlinien:** Auf `CN=Computers` lässt sich keine GPO verknüpfen, auf eine OU schon.
- **Delegation:** Der Support kann zum Beispiel nur Passwörter in `Benutzer` zurücksetzen, ohne Rechte auf die Server zu bekommen.
- **Skripte:** Mit `-SearchBase` wirkt eine Massenänderung nur dort, wo sie soll.

## Computerkonten vorab anlegen

```powershell
$compOU = "OU=Computer,OU=Corp,DC=corp,DC=internal"
New-ADComputer -Name "CL1" -Path $compOU
New-ADComputer -Name "CL2" -Path $compOU
```

Durch dieses Pre-Staging landen die Clients beim Beitritt sofort in der richtigen OU und bekommen ab dem ersten Start ihre Richtlinien.

## DNS-Einträge

```powershell
# Reverse-Zone, falls sie noch nicht existiert
Add-DnsServerPrimaryZone -NetworkId "10.10.10.0/24" -ReplicationScope Domain

# Name zu IP
Add-DnsServerResourceRecordA -ZoneName "corp.internal" -Name "CL1" -IPv4Address 10.10.10.21
Add-DnsServerResourceRecordA -ZoneName "corp.internal" -Name "CL2" -IPv4Address 10.10.10.22

# IP zu Name
Add-DnsServerResourceRecordPtr -ZoneName "10.10.10.in-addr.arpa" -Name "21" -PtrDomainName "CL1.corp.internal"
Add-DnsServerResourceRecordPtr -ZoneName "10.10.10.in-addr.arpa" -Name "22" -PtrDomainName "CL2.corp.internal"
```

## Prüfen

```powershell
nslookup CL1.corp.internal 10.10.10.11
nslookup 10.10.10.21 10.10.10.11
Resolve-DnsName CL2.corp.internal
```

Bei uns zeigte `nslookup` zuerst zwei Timeouts zu je zwei Sekunden und lieferte danach die richtige Antwort. Die Ursache haben wir hier nicht weiter untersucht.

Die PTR-Einträge wirken unwichtig, helfen aber bei der Fehlersuche: In Logs steht dann ein Hostname statt einer nackten IP. Die A-Einträge sind Pflicht, weil Kerberos und Service Principal Names auf saubere Namen angewiesen sind.

Weiter mit [Benutzer und Adminrechte](03-benutzer-und-adminrechte.md)
