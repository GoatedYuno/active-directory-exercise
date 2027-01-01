# 4. Verzeichnisstruktur und DNS

## 4.1 Entwurf der OU-Struktur

Windows legt neue Benutzer und Computer standardmäßig in `CN=Users` und `CN=Computers` ab. Das sind einfache Container, an die sich keine Gruppenrichtlinien hängen lassen. Für die Übung wurde deshalb eine eigene Struktur entworfen:

```text
corp.internal
├── Domain Controllers      (Standard, bleibt unverändert)
└── Corp
    ├── Benutzer
    ├── Gruppen
    └── Computer
```

*Abbildung 2: OU-Struktur*

Die Trennung bringt drei konkrete Vorteile:

- **Richtlinien:** Firewall-Regeln gelten nur für `Computer`, Desktop-Einstellungen nur für `Benutzer`.
- **Delegation:** Der Support kann das Recht bekommen, Passwörter in `Benutzer` zurückzusetzen, ohne Zugriff auf Server zu erhalten.
- **Sichere Skripte:** Mit `-SearchBase` wirkt eine Massenänderung nur auf den gewünschten Teil des Verzeichnisses.

Die Domain Controller bleiben in ihrer Standard-OU, weil dort bereits passende Richtlinien greifen.

## 4.2 Umsetzung

```powershell
$baseDN = "DC=corp,DC=internal"

New-ADOrganizationalUnit -Name "Corp" -Path $baseDN
"Benutzer", "Gruppen", "Computer" | ForEach-Object {
    New-ADOrganizationalUnit -Name $_ -Path "OU=Corp,$baseDN"
}
```

*Listing 2: Anlegen der OUs*

Anschließend wurden die beiden Clients angelegt, noch bevor sie der Domäne beitraten. Dieses Vorgehen heißt **Pre-Staging**. Die Rechner landen damit sofort in der richtigen OU und übernehmen deren Richtlinien ab dem ersten Start.

```powershell
$compOU = "OU=Computer,OU=Corp,DC=corp,DC=internal"
New-ADComputer -Name "CL1" -Path $compOU
New-ADComputer -Name "CL2" -Path $compOU
```

Die Kontrolle zeigt beide Objekte am vorgesehenen Ort:

```text
PS> Get-ADComputer -Filter * -SearchBase $compOU | Select Name, DistinguishedName
CL1  CN=CL1,OU=Computer,OU=Corp,DC=corp,DC=internal
CL2  CN=CL2,OU=Computer,OU=Corp,DC=corp,DC=internal
```

*Ausgabe 4: Vorab angelegte Computerkonten*

## 4.3 Namensauflösung in beide Richtungen

Für jeden Client wurden ein A-Eintrag (Name zu Adresse) und ein PTR-Eintrag (Adresse zu Name) angelegt:

```powershell
Add-DnsServerResourceRecordA -ZoneName "corp.internal" -Name "CL1" -IPv4Address 10.10.10.21
Add-DnsServerResourceRecordPtr -ZoneName "10.10.10.in-addr.arpa" -Name "21" -PtrDomainName "CL1.corp.internal"
```

*Listing 3: DNS-Einträge am Beispiel von CL1, die Reverse-Zone muss bereits bestehen*

A-Einträge sind in einer Domäne unverzichtbar, weil Kerberos mit Namen und nicht mit Adressen arbeitet. PTR-Einträge wirken nebensächlich, helfen aber bei der Fehlersuche: In Protokollen steht dann ein Hostname statt einer nackten IP.

## 4.4 Nachweis und Auffälligkeit

```text
PS> nslookup CL1.corp.internal 10.10.10.11
Server:  DC1.corp.internal
Address:  10.10.10.11

DNS request timed out.
    timeout was 2 seconds.
DNS request timed out.
    timeout was 2 seconds.
Name:    CL1.corp.internal
Address:  10.10.10.21
```

*Ausgabe 5: Erfolgreiche Auflösung nach zwei Timeouts*

Die Antwort stimmt, aber davor läuft die Abfrage zweimal in ein Timeout. Die Ursache wurde in dieser Übung nicht weiter untersucht. Das Beispiel zeigt, dass man eine Ausgabe bis zum Ende lesen sollte: Ein Timeout bedeutet hier nicht, dass die Auflösung gescheitert ist.

<details>
<summary><b>Verständnisfrage:</b> Warum reicht es nicht, alle Rechner einfach in <code>CN=Computers</code> zu lassen?</summary>

Weil sich an diesen Container keine Gruppenrichtlinien verknüpfen lassen. Die Rechner würden nur Richtlinien bekommen, die für die ganze Domäne gelten. Eine eigene Regel für Clients wäre nicht möglich.
</details>

---

Zurück: [3. Domäne erstellen](3-domaene.md) · [Übersicht](../README.md) · Weiter: [5. Benutzerverwaltung](5-benutzer.md)
