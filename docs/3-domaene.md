# 3. Domäne erstellen

## 3.1 Vorbereitung des Servers

Die erste Anmeldung erfolgte per Remotedesktop mit dem lokalen Konto `.\Administrator`. Windows verlangte dabei ein neues Passwort. Wird es abgelehnt, liegt das meist an den Komplexitätsregeln, an zu großer Ähnlichkeit mit dem alten Passwort oder an einer falschen Tastaturbelegung in der RDP-Sitzung.

Danach bekam der Server seinen endgültigen Namen. Dieser Schritt steht bewusst am Anfang, weil ein Domain Controller sich später nur noch umständlich umbenennen lässt.

```powershell
Rename-Computer -NewName "DC1" -Restart
```

Ein Domain Controller übernimmt in der Regel auch die DNS-Rolle. Er muss deshalb unter einer festen Adresse erreichbar sein und sich selbst als DNS-Server verwenden:

```powershell
Get-NetIPConfiguration
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
```

## 3.2 Hochstufen zum Domain Controller

Die Hochstufung besteht aus zwei Teilen. Zuerst wird die Rolle installiert, dann die Domäne erzeugt:

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

Install-ADDSForest `
  -DomainName "corp.internal" `
  -DomainNetbiosName "CORP" `
  -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM-Passwort" -AsSecureString)
```

*Listing 1: Erzeugen einer neuen Gesamtstruktur*

`Install-ADDSForest` ist nur für die allererste Domäne richtig. Ein weiterer DC wird mit `Install-ADDSDomainController` aufgenommen. Durch `-InstallDns` entsteht die DNS-Zone gleich mit, und zwar als AD-integrierte Zone, die später automatisch repliziert wird.

Das abgefragte DSRM-Passwort gehört zum Wiederherstellungsmodus des Verzeichnisses. Es wird selten gebraucht, dann aber dringend. Über `Read-Host` landet es nicht im Klartext in der Befehlshistorie.

Während der Installation warnt Windows, dass keine DNS-Delegierung erstellt werden kann. Bei einer neuen Gesamtstruktur ist das normal, denn es gibt keine übergeordnete Zone, die auf sie verweisen könnte. Anschließend startet der Server neu.

Derselbe Weg ist auch grafisch möglich: im Server-Manager über *Rollen und Features hinzufügen* und danach *Server zu einem Domänencontroller heraufstufen*.

## 3.3 Nachweis

Zuerst wurde geprüft, ob Rollen und Dienste vorhanden sind:

```text
PS> Get-WindowsFeature AD-Domain-Services, DNS | Select Name, InstallState
AD-Domain-Services    Installed
DNS                   Installed

PS> Get-Service NTDS, DNS, Netlogon, KDC | Select Name, Status
DNS      Running
KDC      Running
Netlogon Running
NTDS     Running
```

*Ausgabe 1: Installierte Rollen und laufende Dienste*

Hinter den Kürzeln stehen der Verzeichnisdienst (`NTDS`), die Kerberos-Schlüsselverteilung (`KDC`) und der Anmeldedienst (`Netlogon`). Fehlt einer davon, ist der Server kein vollwertiger Domain Controller.

Danach wurde geprüft, welche Rolle der Server in der Domäne hat:

```text
PS> Get-CimInstance Win32_ComputerSystem | Select Name, Domain, DomainRole
DC1  corp.internal  5

PS> Get-ADDomain | Select DNSRoot, NetBIOSName, DomainMode, PDCEmulator
DNSRoot     : corp.internal
NetBIOSName : CORP
DomainMode  : Windows2016Domain
PDCEmulator : DC1.corp.internal

PS> Get-ADDomainController | Select IsGlobalCatalog, OperationMasterRoles
IsGlobalCatalog      : True
OperationMasterRoles : {SchemaMaster, DomainNamingMaster, PDCEmulator, RIDMaster...}
```

*Ausgabe 2: Rolle des Servers*

Der Wert `DomainRole = 5` bezeichnet den DC mit der PDC-Emulator-Rolle. Der Modus `Windows2016Domain` ist trotz Windows Server 2022 korrekt, denn für Server 2019 und 2022 gibt es keine eigene Funktionsebene.

## 3.4 Was sich bei der Anmeldung ändert

| | Vor der Hochstufung | Nach der Hochstufung |
|---|---|---|
| Benutzername | `.\Administrator` | `CORP\Administrator` |
| Kontotyp | lokales Konto (SAM) | Domänenkonto |
| Prüfung durch | den Server selbst | den Domain Controller |
| Gültigkeit | nur dieser Server | gesamte Domäne |

*Tabelle 1: Anmeldung vor und nach der Hochstufung*

Auf einem Domain Controller gibt es keine lokalen Benutzerkonten mehr. Das bisherige Administratorkonto wird zum Domänenadministrator und behält sein Passwort. Später wurde mit persönlichen Konten gearbeitet, was sich so belegen lässt:

```text
PS> whoami
corp\alice-admin
PS> whoami /upn
alice-admin@corp.internal
PS> whoami /fqdn
CN=alice-admin,OU=Benutzer,OU=Corp,DC=corp,DC=internal
```

*Ausgabe 3: Sitzung unter einem Domänenkonto*

`CORP\alice-admin` und `alice-admin@corp.internal` bezeichnen dasselbe Konto. Die erste Form verwendet den NetBIOS-Namen, die zweite ist der User Principal Name.

---

Zurück: [2. Grundlagen](2-grundlagen.md) · [Übersicht](../README.md) · Weiter: [4. Verzeichnisstruktur und DNS](4-verzeichnis-und-dns.md)
