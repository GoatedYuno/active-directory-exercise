# 2. Grundlagen

Dieses Kapitel erklärt nur, was für das Verständnis der Umsetzung nötig ist.

## 2.1 Domäne, Gesamtstruktur und Domain Controller

Eine **Domäne** ist ein Verwaltungsbereich mit gemeinsamen Benutzern, Computern und Regeln. Eine oder mehrere Domänen bilden eine **Gesamtstruktur** (Forest). Wer die allererste Domäne anlegt, erzeugt damit automatisch auch eine neue Gesamtstruktur.

Ein **Domain Controller** (DC) speichert das Verzeichnis und prüft Anmeldungen. Gibt es mehrere, gleichen sie ihre Daten laufend ab. Diesen Vorgang nennt man **Replikation**. Änderungen sind auf jedem beschreibbaren DC möglich.

Einige wenige Aufgaben darf nur ein einzelner DC übernehmen, zum Beispiel Änderungen am Schema. Diese Sonderrollen heißen **FSMO-Rollen**. Bei einer neuen Gesamtstruktur liegen alle auf dem ersten DC.

## 2.2 Warum ohne DNS nichts geht

Ein Client kennt seinen Domain Controller nicht von vornherein, er fragt danach. Dafür stehen im DNS **SRV-Einträge**, die einen Dienst mit Servername und Port verknüpfen:

```text
_ldap._tcp.dc._msdcs.corp.internal  →  dc1.corp.internal : 389
                                    →  dc2.corp.internal : 389
```

Fehlen diese Einträge oder fragt der Client den falschen DNS-Server, scheitern Domänenbeitritt und Anmeldung, auch wenn das Netzwerk einwandfrei funktioniert.

## 2.3 Organisationseinheiten und Distinguished Names

**Organisationseinheiten** (OUs) gliedern das Verzeichnis ähnlich wie Ordner. Der entscheidende Unterschied zu einem gewöhnlichen Container: An eine OU lassen sich Gruppenrichtlinien und Verwaltungsrechte hängen.

Die genaue Position eines Objekts beschreibt sein **Distinguished Name**. Man liest ihn von links nach rechts, vom Objekt bis zur Wurzel:

```text
CN=alice-admin , OU=Benutzer,OU=Corp , DC=corp,DC=internal
Objekt           Organisationseinheit  Domäne
```

## 2.4 Kerberos und geringste Rechte

In einer Domäne prüft nicht mehr der einzelne Rechner das Passwort, sondern der DC. Das übliche Protokoll dafür ist **Kerberos**.

Das **Least-Privilege-Prinzip** besagt, dass jedes Konto nur die Rechte bekommt, die es für seine Aufgabe braucht. Praktisch bedeutet das hier: Wer Administrator ist, besitzt zwei Konten und verwendet das mächtige nur, wenn es nötig ist.

---

Zurück: [1. Einleitung](1-einleitung.md) · [Übersicht](../README.md) · Weiter: [3. Domäne erstellen](3-domaene.md)
