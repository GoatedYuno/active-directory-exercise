# 5. Ausfalltest

Frage: Merkt ein Benutzer am Linux-Client, wenn DC1 weg ist?

Der Client CL2 war über SSSD an die Domäne angebunden. Statt DC1 wirklich abzuschalten, haben wir ihn nur aus Sicht dieses Clients verschwinden lassen. So bleiben alle anderen unbehelligt.

## Ausfall simulieren

```bash
# DC1 für diesen Client unerreichbar machen
sudo ip route add blackhole 10.10.10.11

# Gecachte SSSD-Einträge als abgelaufen markieren
sudo sss_cache -E
```

`sss_cache -E` gehört dazu, sonst beantwortet SSSD Anfragen womöglich aus noch gültigen Cache-Einträgen.

## Beobachten

Anmeldung mit einem Domänenkonto, danach:

```bash
whoami
sudo sssctl domain-status corp.internal
```

| Prüfung | Ergebnis |
|---|---|
| Anmeldung | erfolgreich |
| Status der Domäne | `Online` |
| Aktiver DC und Global Catalog | DC2 |

Der Status `Online` zusammen mit DC2 als aktivem Server ist der eigentliche Beweis. Eine erfolgreiche Anmeldung allein könnte auch aus dem Offline-Cache kommen.

## Aufräumen

```bash
sudo ip route del blackhole 10.10.10.11
```

## Fazit

Die Domäne bleibt für den Client nutzbar, wenn drei Dinge stimmen: Ein zweiter DC ist erreichbar, der Client kann ihn per DNS finden, und die Replikation ist aktuell.

Getestet wurde nur die Sicht eines Clients. Ein echter Ausfall von DC1 beträfe zusätzlich die FSMO-Rollen, die auf diesem Server liegen.

Zurück zur [Übersicht](../README.md)
