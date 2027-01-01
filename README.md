# Active Directory Exercise

![Windows Server 2022](https://img.shields.io/badge/Windows%20Server%202022-0078D4?style=flat-square)
![Active Directory](https://img.shields.io/badge/Active%20Directory-00599C?style=flat-square)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat-square)
![Linux](https://img.shields.io/badge/Linux-1F1F1F?style=flat-square&logo=linux&logoColor=white)

Eine kleine, ausfallsichere Windows-Domäne von Grund auf: zwei Domain Controller, eine saubere OU-Struktur, getrennte Admin- und Benutzerkonten und je ein Windows- und Linux-Client. Fast alles läuft über PowerShell statt über die GUI.

```mermaid
flowchart TB
    subgraph D["Domäne corp.internal (NetBIOS: CORP)"]
        DC1["DC1<br/>10.10.10.11<br/>erster DC, FSMO-Rollen"]
        DC2["DC2<br/>10.10.10.12<br/>zusätzlicher DC"]
        SW(["Übungsnetz 10.10.10.0/24"])
        CL1["CL1<br/>Windows 11"]
        CL2["CL2<br/>Linux mit SSSD"]
    end
    DC1 <-->|Replikation| DC2
    DC1 --- SW
    DC2 --- SW
    SW --- CL1
    SW --- CL2
```

## Schritt für Schritt

| # | Schritt | Ergebnis |
|---|---|---|
| 1 | [Domäne aufsetzen](docs/01-domaene-aufsetzen.md) | Aus einem nackten Server wird der erste Domain Controller |
| 2 | [OUs und DNS](docs/02-ous-und-dns.md) | Struktur für Benutzer, Gruppen und Computer, Auflösung in beide Richtungen |
| 3 | [Benutzer und Adminrechte](docs/03-benutzer-und-adminrechte.md) | Zwei Konten pro Person, eingebauter Administrator deaktiviert |
| 4 | [Zweiter DC und Clients](docs/04-zweiter-dc-und-clients.md) | Replikation geprüft, Windows-Client in der Domäne |
| 5 | [Ausfalltest](docs/05-ausfalltest.md) | Anmeldung klappt auch, wenn DC1 nicht erreichbar ist |

Die wiederholbaren Teile liegen als Skripte in [`scripts/`](scripts).

## Was ich daraus mitnehme

- **DNS ist das Fundament.** Ohne funktionierende SRV-Einträge findet kein Client seinen Domain Controller.
- **Erst Ersatz, dann abschalten.** Der eingebaute Administrator darf erst deaktiviert werden, wenn ein anderes Admin-Konto nachweislich funktioniert.
- **`CN=Computers` ist eine Sackgasse.** Auf den Standardcontainer lassen sich keine GPOs verknüpfen. `redircmp` löst das dauerhaft.
- **Ein zweiter DC hilft nur, wenn die Clients ihn auch finden.** Dafür müssen DNS und Replikation stimmen.

## Umgebung

Windows Server 2022, Windows 11 Pro, Linux mit SSSD, PowerShell.

> Entstanden als Teamarbeit in einer isolierten Übungsumgebung. Domain, Hostnamen, Konten und IP-Adressen sind durch Beispielwerte ersetzt. Die Skripte sind eine aufgeräumte Fassung der verwendeten Befehle und gehören vor dem Einsatz an die eigene Umgebung angepasst.
