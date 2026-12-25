# Konzept: Fühler, Regeln und Anzeigen

Stand: 25.12.2026. Gebaut und auf den drei Händlerschiffen geprüft (`ort=kontor`, `kraemer`, `tauschhof`).

## Worum es geht

Der Zentralcomputer verstellt Module von Hand. Die Automatik nimmt einem das ab: Fühler melden, was im Schiff geschieht, und ein Rechner schaltet danach. Man schreibt die Regeln selbst.

> **Wenn** Leckfühler Maschine meldet, **dann** Warnleuchte ein, **danach** zurück.

## Die Teile

| Teil | Aufgabe | Fällt es aus |
|---|---|---|
| Bewegungsfühler | meldet Bewegung in seinem Raum, auch treibende Teile | die Regel ruht |
| Wärmefühler | meldet heiße Geräte und Feuer | die Regel ruht |
| Leckfühler | meldet auslaufenden Treibstoff und Wasser | die Regel ruht |
| Automatikrechner | sechs Regeln, dazu der Text der Laufschrift | nichts schaltet mehr, alles bleibt, wie es ist |
| Großanzeige | Meldungen, Strom, Schiffsplan, Fühler oder Angebot | dunkel |
| Laufschrift | Meldungen, Angebot oder eigener Text | dunkel |
| Warnleuchte | dreht sich, wenn sie geschaltet wird | dunkel |

Ohne Fühler kennt der Rechner vier Messwerte: Stromreserve, Reaktorwärme, Treibstoff und Akkuladung.

## Die Regeln dahinter

1. **Alles hängt am Kabel.** Ein Fühler zählt nur mit Strom und Signal, und eine Regel wirkt nur, wohin das Kabel des Automatikrechners reicht. Wer eine Automatik ausschalten will, sucht ihr Kabel.
2. **Geschaltet wird beim Wechsel,** nicht dauernd. Wer danach von Hand verstellt, behält recht.
3. **Danach zurück oder bleibt so:** Das legt jede Regel selbst fest.
4. **Fünf Sekunden Ruhe** zwischen zwei Schaltungen derselben Regel, damit nichts flattert.
5. **Programme sind Einstellungen.** Deshalb kann eine Regel auch bestimmen, was auf der großen Anzeige steht.
6. **Neue Regeln sind aus,** bis man sie einschaltet.

## Was man damit anfangen kann

| Regel | Nutzen |
|---|---|
| Wärmefühler meldet: Reaktor gedrosselt | überhitzt nicht mehr, auch wenn niemand da ist |
| Stromreserve unter 10 kW: Schwerkraftplatte aus | kein plötzlicher Ausfall anderer Geräte |
| Treibstoff unter 20 %: Triebwerk aus | Rest für den Heimweg |
| Bewegung in der Halle: Anzeige auf Angebot | der Laden begrüßt Kunden |

Auf fremden Schiffen dreht es sich um: Dort gelten Regeln, die jemand anders geschrieben hat. Man kann sie am Rechner lesen, umschreiben oder dem Fühler das Kabel nehmen.

## Automatik im Level

`automatikraum.gd` setzt Rechner, Fühler, Warnleuchte und Tür an jeden Ort, auch ins alte Wrack ohne Zentralcomputer. Die Kabel verlegt `world/zusatznetz.gd`. Ein Beispiel steht oben in der Datei. Stand 25.12.2026: gebaut, noch nicht im Spiel geprüft.

**Ort E: Die Tür schließt bei Bewegung.** Wege hindurch:

| Weg | Was passiert |
|---|---|
| Regel umschreiben | am Rechner löschen, ausschalten oder umdrehen |
| Datenkabel des Fühlers kappen | die Regel ruht, die Tür bleibt offen |
| Stromkabel der Tür kappen | sie bleibt stehen, wie sie gerade ist |
| Tür zerschneiden | geht immer |
| ganz langsam treiben | unter 0,3 m/s meldet der Fühler nichts |

## Offene Ideen

- **Fallen und Rätsel im Wrack:** eine Tür, die auf Bewegung schließt, solange ihr Fühler Strom hat.
- **Weitere Fühler:** Druck im Rohr, Licht, Gewicht in einem Containergestell.
- **Mehrere Bedingungen je Regel:** erst, wenn sechs einfache Regeln nicht mehr reichen.
- **Tore:** Der Tormotor lässt sich schon schalten, ist aber auf keinem Schiff mit Automatik verbaut.
