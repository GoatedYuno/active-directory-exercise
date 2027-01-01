# 1. Einleitung

## 1.1 Ausgangslage

Ohne zentrale Verwaltung hat jeder Windows-Rechner seine eigenen Benutzer, Passwörter und Einstellungen. Bei drei Geräten ist das lästig, bei dreihundert nicht mehr beherrschbar. Active Directory löst das mit einem gemeinsamen Verzeichnis: Ein Konto gilt überall, und Regeln werden an einer Stelle festgelegt.

Damit entsteht aber auch eine neue Abhängigkeit. Fällt der einzige Server mit diesem Verzeichnis aus, kann sich im schlimmsten Fall niemand mehr anmelden. Außerdem wird das Administratorkonto der Domäne zum lohnendsten Ziel im ganzen Netz. Beide Punkte waren deshalb von Anfang an Teil der Aufgabe.

## 1.2 Aufgabenstellung

Die Übung bestand aus vier aufeinander aufbauenden Aufgaben:

1. **Domäne erstellen:** einen Server konfigurieren und zum ersten Domain Controller hochstufen.
2. **Verzeichnisstruktur anlegen:** eigene Organisationseinheiten, Computerkonten und DNS-Einträge.
3. **Benutzer verwalten:** getrennte Konten für Alltag und Administration, Absicherung des eingebauten Administrators.
4. **Domäne erweitern:** zweiten Domain Controller prüfen, Clients aufnehmen und einen Ausfall simulieren.

## 1.3 Ziele

Am Ende sollte sich jede dieser Fragen mit einer Ausgabe oder einem Test beantworten lassen:

- Ist die Domäne funktionsfähig, und wer hält welche Rolle?
- Landen neue Objekte dort, wo Richtlinien greifen können?
- Hat ein normales Benutzerkonto wirklich keine Adminrechte?
- Bleibt die Anmeldung möglich, wenn DC1 nicht erreichbar ist?

**Nicht** Teil der Arbeit waren Gruppenrichtlinien, Backup und Wiederherstellung sowie die Härtung der Betriebssysteme.

## 1.4 Umgebung

| System | Rolle | Betriebssystem | Adresse |
|---|---|---|---|
| DC1 | erster Domain Controller, DNS | Windows Server 2022 | 10.10.10.11 |
| DC2 | zusätzlicher Domain Controller, DNS | Windows Server 2022 | 10.10.10.12 |
| CL1 | Windows-Client | Windows 11 Pro (VM) | 10.10.10.21 geplant, im Test über VPN |
| CL2 | Linux-Client | Linux mit SSSD | 10.10.10.22 geplant |

Gearbeitet wurde fast durchgehend mit PowerShell. Befehle lassen sich dokumentieren, wiederholen und überprüfen, Mausklicks nicht.

---

[Übersicht](../README.md) · Weiter: [2. Grundlagen](2-grundlagen.md)
