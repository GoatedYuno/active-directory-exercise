# 6. Weitere Teilnehmer und Ausfalltest

## 6.1 Der zweite Domain Controller

DC2 war zu Beginn dieser Aufgabe bereits eingerichtet. Zu zeigen war, dass er ein vollwertiger Partner ist und keine veralteten Daten hält. Als DNS-Server verwendet er DC1 und sich selbst.

Beide Server wurden als beschreibbare Domain Controller und als Global Catalog erkannt. Die Replikation lief in beide Richtungen fehlerfrei:

```text
PS> repadmin /replsummary

Quell-DSA      Größtes Delta    Fehler/gesamt  %%
 DC1                 15m:09s       0 /   5      0
 DC2                 08m:44s       0 /   5      0
```

*Ausgabe 8: Replikationsübersicht, gekürzt*

Das *größte Delta* gibt an, wie lange die letzte Replikation höchstens her ist. Null Fehler bei einem Delta von Tagen wären kein gutes Zeichen.

## 6.2 Domänenbeitritt des Windows-Clients

CL1 war eine virtuelle Maschine, die über ein VPN ins Übungsnetz kam. Ihr normaler DNS-Server wusste nichts von `corp.internal`. Statt den gesamten DNS-Verkehr umzuleiten, wurde eine Regel angelegt, die nur Anfragen zu dieser Domäne an die DCs schickt:

```powershell
Add-DnsClientNrptRule `
  -Namespace "corp.internal", ".corp.internal" `
  -NameServers "10.10.10.11", "10.10.10.12" -DisplayName "Corp AD"
```

*Listing 5: Namensbezogene DNS-Regel (NRPT)*

Vor dem Beitritt wurde geprüft, ob der Client die Domain Controller finden kann:

```text
PS> Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.internal
NameTarget           Priority  Weight  Port
dc1.corp.internal    0         100     389
dc2.corp.internal    0         100     389
```

*Ausgabe 9: Beide DCs werden gefunden*

Dieser Test erspart viel Sucherei. Liefert er nichts, liegt das Problem beim DNS und nicht bei Passwort oder Berechtigung. Da beide Server antworteten, folgte der Beitritt:

```powershell
$cred = Get-Credential -UserName "CORP\alice-admin" -Message "Domänenbeitritt"
Add-Computer -DomainName "corp.internal" -NewName "CL1" -Credential $cred -PassThru -Verbose
```

Wegen eines Namenskonflikts trat der Client zunächst unter einem anderen Namen bei und wurde nach der Behebung in `CL1` umbenannt. Nach dem Neustart bestätigten zwei Abfragen das Ergebnis:

| Prüfung | Ergebnis | Bedeutung |
|---|---|---|
| `PartOfDomain` | `True` | Rechner ist Mitglied |
| `DomainRole` | `1` | Arbeitsstation in einer Domäne |
| `Test-ComputerSecureChannel` | `True` | Vertrauensstellung zum DC ist intakt |

*Tabelle 3: Kontrolle nach dem Beitritt*

## 6.3 Automatische Zuordnung neuer Computer

Pre-Staging funktioniert nur, wenn jemand daran denkt. Damit auch vergessene Rechner richtig landen, wurde das Standardziel umgestellt:

```text
PS> redircmp "OU=Computer,OU=Corp,DC=corp,DC=internal"
Umleitung erfolgreich.
```

*Ausgabe 10: Neuer Standardort für Computerkonten*

Der Namenskonflikt aus Abschnitt 6.2 lieferte dafür einen unfreiwilligen Beweis: Auch das Objekt mit dem falschen Namen lag in der OU `Computer`. Die Umleitung gilt nur für neue Computer ohne ausdrückliches Ziel. Bestehende Objekte werden nicht verschoben.

## 6.4 Ausfalltest

**Frage:** Kann sich ein Benutzer am Linux-Client noch anmelden, wenn DC1 nicht erreichbar ist?

**Aufbau:** DC1 wurde nicht abgeschaltet, sondern nur aus Sicht von CL2 unerreichbar gemacht. Eine Blackhole-Route verwirft alle Pakete zu dieser Adresse. So bleiben andere Teilnehmer unbeeinflusst, und der Test lässt sich sofort rückgängig machen.

```text
$ sudo ip route add blackhole 10.10.10.11
$ sudo sss_cache -E
$ su - alice-admin@corp.internal -c "whoami"
Password:
alice-admin@corp.internal
```

*Ausgabe 11: Anmeldung bei blockiertem DC1*

`sss_cache -E` markiert alle zwischengespeicherten Einträge als abgelaufen. Trotzdem beweist eine erfolgreiche Anmeldung allein noch nicht, dass DC2 geantwortet hat, denn SSSD kann Anmeldungen auch offline zulassen. Deshalb wurde zusätzlich der Status abgefragt:

```text
$ sudo sssctl domain-status corp.internal
Online status: Online

Active servers:
AD Global Catalog: dc2.corp.internal
AD Domain Controller: dc2.corp.internal
```

*Ausgabe 12: DC2 hat übernommen*

Der Status `Online` zusammen mit DC2 als aktivem Server ist der eigentliche Nachweis. Danach wurde die Sperre mit `sudo ip route del blackhole 10.10.10.11` wieder entfernt.

<details>
<summary><b>Verständnisfrage:</b> Welche drei Bedingungen müssen erfüllt sein, damit das Failover klappt?</summary>

1. Ein zweiter DC ist erreichbar.
2. Der Client kann ihn per DNS finden.
3. Die Replikation ist aktuell, sonst fehlen auf DC2 zum Beispiel neue Konten oder Passwörter.
</details>

---

Zurück: [5. Benutzerverwaltung](5-benutzer.md) · [Übersicht](../README.md) · Weiter: [7. Ergebnisse und Fazit](7-fazit.md)
