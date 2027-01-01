# 4. Zweiter DC und Clients

Ziel: Die Domäne hängt nicht mehr an einem einzelnen Server, und der erste Client ist drin.

## Zusätzlicher Domain Controller

Bei uns war DC2 bereits eingerichtet, wir haben ihn nur geprüft. Der übliche Weg dorthin wäre:

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSDomainController -DomainName "corp.internal" -InstallDns -Credential (Get-Credential)
```

Kontrolle von einem der beiden DCs aus:

```powershell
Get-ADDomainController -Filter * |
  Select-Object HostName, IPv4Address, IsReadOnly, IsGlobalCatalog
repadmin /replsummary
```

Beide Server waren beschreibbar und Global Catalog, die Replikation meldete 0 Fehler.

Auf DC2 sind DC1 und die eigene Loopback-Adresse als DNS-Server eingetragen.

## Der Client muss die Domäne finden

CL1 war eine virtuelle Maschine, die per VPN ins Übungsnetz kam. Statt den gesamten DNS-Verkehr umzubiegen, schickt eine NRPT-Regel nur Anfragen zur Domäne an die DCs:

```powershell
Add-DnsClientNrptRule `
  -Namespace "corp.internal", ".corp.internal" `
  -NameServers "10.10.10.11", "10.10.10.12" -DisplayName "Corp AD"

Clear-DnsClientCache
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.internal
```

Kommen hier beide DCs zurück, kann der Beitritt klappen. Wenn nicht, liegt das Problem beim DNS und nicht bei den Zugangsdaten.

## Beitreten

```powershell
$cred = Get-Credential -UserName "CORP\alice-admin" -Message "Domänenbeitritt"
Add-Computer -DomainName "corp.internal" -NewName "CL1" -Credential $cred -Restart
```

Nach dem Neustart das VPN wieder verbinden und prüfen:

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain, DomainRole
Test-ComputerSecureChannel -Verbose
```

`PartOfDomain` und der Secure Channel müssen `True` sein, `DomainRole` ist `1` (Mitglieds-Workstation).

**Stolperstein:** Wegen eines Namenskonflikts trat der Client zuerst unter einem anderen Namen bei und wurde danach umbenannt.

## Neue Computer automatisch einsortieren

```powershell
redircmp "OU=Computer,OU=Corp,DC=corp,DC=internal"
Get-ADDomain | Select-Object ComputersContainer
```

Das gilt für neue Computer ohne ausdrücklichen Zielpfad. Bestehende Objekte verschiebt `redircmp` nicht.

Weiter mit dem [Ausfalltest](05-ausfalltest.md)
