# 7. Ergebnisse und Fazit

## 7.1 Zielerreichung

| Frage aus Kapitel 1 | Antwort |
|---|---|
| Ist die Domäne funktionsfähig, und wer hält welche Rolle? | Ja. DC1 hält die FSMO-Rollen, DC2 ist vollwertiger Partner. |
| Landen neue Objekte dort, wo Richtlinien greifen können? | Ja, durch Pre-Staging und zusätzlich durch `redircmp`. |
| Hat ein Benutzerkonto wirklich keine Adminrechte? | Ja. Die Anmeldung am DC wurde abgewiesen. |
| Bleibt die Anmeldung ohne DC1 möglich? | Ja, am Linux-Client über DC2 nachgewiesen. |

## 7.2 Grenzen der Arbeit

- Der Ausfall wurde nur aus Sicht **eines** Clients simuliert. Fällt DC1 wirklich aus, fehlen auch die FSMO-Rollen, die auf diesem Server liegen.
- Die Umschaltzeit wurde nicht gemessen.
- Alle Admin-Konten sind Domänen-Admins. Für eine größere Umgebung wäre eine feinere Abstufung nötig.
- Die DNS-Timeouts aus [Kapitel 4](4-verzeichnis-und-dns.md) blieben in dieser Übung ungeklärt.

## 7.3 Erkenntnisse

**DNS ist das Fundament.** Fast jeder Schritt hing an der Namensauflösung. Die SRV-Abfrage vor dem Domänenbeitritt war der nützlichste Einzeltest der ganzen Übung.

**Die Reihenfolge ist Teil der Sicherheit.** Den eingebauten Administrator zu deaktivieren ist richtig, zum falschen Zeitpunkt aber ein Totalausfall.

**Ein Nachweis braucht die Gegenprobe.** Aussagekräftig wurden die Tests erst dort, wo etwas absichtlich scheitern sollte oder eine andere Erklärung ausgeschlossen wurde, etwa der Offline-Cache beim Ausfalltest.

## 7.4 Ausblick

Naheliegende nächste Schritte wären eigene Gruppenrichtlinien für `Benutzer` und `Computer`, abgestufte Adminrollen statt durchgehender Domänen-Admins, ein Test mit vollständig abgeschaltetem DC1 und eine erprobte Sicherung des Verzeichnisses.

## 7.5 Glossar

| Begriff | Bedeutung |
|---|---|
| DC | Domain Controller, Server mit dem Verzeichnis |
| DSRM | Wiederherstellungsmodus für das Verzeichnis |
| FSMO | Sonderrollen, die jeweils nur ein DC innehat |
| Global Catalog | Suchindex über die gesamte Gesamtstruktur |
| NRPT | Regeln, welcher DNS-Server für welchen Namensraum gefragt wird |
| OU | Organisationseinheit, gliedert das Verzeichnis |
| SAM | lokale Benutzerdatenbank eines Windows-Rechners |
| SSSD | Linux-Dienst für die Anbindung an zentrale Verzeichnisse |
| UPN | Anmeldename in der Form `name@domain` |

---

Zurück: [6. Weitere Teilnehmer und Ausfalltest](6-teilnehmer-und-ausfall.md) · [Übersicht](../README.md)
