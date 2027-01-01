# Aufbau einer redundanten Active-Directory-Domäne

![Windows Server 2022](https://img.shields.io/badge/Windows%20Server%202022-0078D4?style=flat-square)
![Active Directory](https://img.shields.io/badge/Active%20Directory-00599C?style=flat-square)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat-square)
![Linux](https://img.shields.io/badge/Linux-1F1F1F?style=flat-square&logo=linux&logoColor=white)

## Auf einen Blick

| | |
|---|---|
| **Ziel** | Zentrale Benutzer- und Rechteverwaltung, die den Ausfall eines Servers verkraftet |
| **Ergebnis** | Domäne mit zwei Domain Controllern. Die Anmeldung am Linux-Client funktioniert auch ohne DC1. |
| **Technologien** | Windows Server 2022, Active Directory, DNS, PowerShell, Windows 11, Linux mit SSSD |
| **Themen** | Domänenaufbau, Rechtetrennung nach Least Privilege, Automatisierung, Replikation, Failover |
| **Schnell reinlesen** | [Ausfalltest](docs/6-teilnehmer-und-ausfall.md#64-ausfalltest) · [Absicherung der Konten](docs/5-benutzer.md) · [Fazit](docs/7-fazit.md) |

## Kurzfassung

Diese Arbeit dokumentiert den Aufbau einer Windows-Domäne unter Windows Server 2022, vom frisch installierten Server bis zum Ausfalltest. Ein erster Domain Controller stellt Verzeichnisdienst und DNS bereit, ein zweiter sorgt für Redundanz. Darauf bauen eine eigene OU-Struktur, getrennte Benutzer- und Administratorkonten sowie ein Windows- und ein Linux-Client auf. Im abschließenden Test wurde DC1 für den Linux-Client unerreichbar gemacht. Die Anmeldung funktionierte weiterhin, weil der Client selbstständig zu DC2 wechselte.

```mermaid
flowchart TB
    subgraph D["Domäne corp.internal (NetBIOS: CORP)"]
        DC1["DC1<br/>10.10.10.11<br/>erster DC, FSMO-Rollen"]
        DC2["DC2<br/>10.10.10.12<br/>zusätzlicher DC"]
        SW(["Übungsnetz 10.10.10.0/24"])
        CL1["CL1<br/>10.10.10.21<br/>Windows 11"]
        CL2["CL2<br/>10.10.10.22<br/>Linux mit SSSD"]
    end
    DC1 <-->|Replikation| DC2
    DC1 --- SW
    DC2 --- SW
    SW --- CL1
    SW --- CL2
```

*Abbildung 1: Topologie der Übung mit geplantem Adressschema*

## Inhaltsverzeichnis

1. [Einleitung](docs/1-einleitung.md): Aufgabenstellung, Ziele und Umgebung
2. [Grundlagen](docs/2-grundlagen.md): die Begriffe, die man zum Lesen braucht
3. [Domäne erstellen](docs/3-domaene.md): vom Server zum ersten Domain Controller
4. [Verzeichnisstruktur und DNS](docs/4-verzeichnis-und-dns.md): OUs, Computerkonten, Namensauflösung
5. [Benutzerverwaltung](docs/5-benutzer.md): Kontentrennung und Absicherung
6. [Weitere Teilnehmer und Ausfalltest](docs/6-teilnehmer-und-ausfall.md): DC2, Clients, Failover
7. [Ergebnisse und Fazit](docs/7-fazit.md): Zielerreichung, Grenzen, Erkenntnisse

## Ergebnisse

| Ziel | Nachweis | Status |
|---|---|:---:|
| Funktionsfähige Domäne | `DomainRole = 5`, alle AD-Dienste laufen | ✅ |
| Eigene OU-Struktur | vier OUs, Computerkonten am richtigen Ort | ✅ |
| Namensauflösung in beide Richtungen | A- und PTR-Einträge beantwortet | ✅ |
| Trennung von Admin und Benutzer | 10 Konten, Benutzerkonto am DC abgewiesen | ✅ |
| Redundanz | Replikation ohne Fehler, Anmeldung ohne DC1 | ✅ |

## Skripte

| Datei | Zweck |
|---|---|
| [`setup-directory.ps1`](scripts/setup-directory.ps1) | OUs, Computerkonten, DNS-Einträge und `redircmp` in einem Durchlauf |
| [`new-domain-users.ps1`](scripts/new-domain-users.ps1) | Admin- und Benutzerkonto pro Person, inklusive Gruppenzuweisung |

Die Skripte sind eine aufgeräumte Fassung der verwendeten Befehle und gehören vor dem Einsatz an die eigene Umgebung angepasst.

---

> Entstanden als Teamarbeit in einer isolierten Übungsumgebung. Domain, Hostnamen, Konten und IP-Adressen sind durch Beispielwerte ersetzt, auch in den abgedruckten Ausgaben. Diese sind stellenweise gekürzt.
