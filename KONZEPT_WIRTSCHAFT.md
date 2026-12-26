# Konzept: Leute und Papiere im Markt

Stand: 26.12.2026. Eingebaut und mit `tools/postprobe.gd` geprüft, von Hand noch nicht gespielt. Den Markt selbst (Handelsziele, Boote, Preise, Zeitung) rechnet `markt.gd`, siehe [KONZEPT_HANDEL.md](KONZEPT_HANDEL.md). Hier geht es darum, wer dort lebt und schreibt. Namen, Texte und Hintergrund sind Vorschläge, der Autor darf alles ändern.

## Der Grundgedanke

> Man trifft nie jemanden, aber alle waren gerade noch da.

Im Spiel gibt es keine anderen Figuren. Die Leute sind immer unterwegs und schreiben einander Zettel. Der Spieler liest mit und kennt nach einer Weile ihre Namen.

## Hintergrund (Vorschlag, steht noch in keinem Text im Spiel)

**Früher fuhr hier die Linie.** Eine Frachtgesellschaft verband alle Orte nach festem Fahrplan. Eines Tages kam kein neuer mehr, aber auch keine Absage. Auf dem letzten stand „gültig bis auf Weiteres“, und daran halten sich alle. Rechnungen gingen noch eine Weile an die Zentrale, dann quittierte man sich gegenseitig. Das funktionierte besser als vorher.

| Regel im Spiel | Grund in der Welt |
|---|---|
| 1 Cr = 1 kg Treibstoff | Credits waren Tankgutscheine der Linie. Der Tanker löst sie bis heute ein |
| Läden ohne Personal | Wer verkauft, muss auch liefern. Also hängt ein Buch an der Kette |
| Anschreiben statt Diebstahl | Jeder kennt jeden, und weit kommt man mit einem Reaktor unter dem Arm nicht |
| Bergenetz zahlt die Hälfte | Das Netz gehört allen. Die andere Hälfte bezahlt Bojen und Notlampen |
| Begrenzte Kasse, darüber Gutschrift | Es gibt nur so viele Gutscheine, wie die Linie gedruckt hat |

Offen gelassen: warum die Linie aufhörte und was die Händler über die Crew der Anselm Frey wissen.

## Wer schreibt

Man soll sie am Ton erkennen, ohne die Unterschrift zu lesen.

| Wer | Wo | Ton |
|---|---|---|
| F. Quast | Kontor | nummeriert alles |
| O. Pasternak | Krämer | plaudert, liest die Preise vor |
| T. Grabowski | Tauschhof | GROSS UND KURZ, der Kran heißt Gerda |
| N. Sorel | Außenposten | viel Zeit, antwortet auch ungefragt |
| R. Santos | Schmelzmond | entschuldigt sich für den Geruch |
| C. Amaro | Wanderflotte | gelassen, weiß selten, wo die Flotte liegt |
| E. Tamm | Hafenamt, Ozeanplanet | amtlich, glaubt an Formulare |
| B. Thorsen | Containerträger | zählt nach, es fehlt immer eins |
| G. Halvorsen | Eisernte | wortkarg |
| Y. Castell, L. Haas, P. Ziegler, D. Omondi, W. Klee, 2. Schicht | Labor, Tanker, Vermesser, Geologie, Prüfschiff, Bergung | Nebenstimmen |

## Woraus Papiere entstehen

| Quelle | Beispiel | Wirkung im Spiel |
|---|---|---|
| **Ereignis im Markt** | In der Zeitung steht, dass am Außenposten Vorräte fehlen. Beim Krämer liegt Sorels Brief über die Dosen ohne Etikett | erklärt, warum ein Händler mehr zahlt |
| **Alltag** | Inventur, Gerda hat frei, Zwiebelschwemme, Tauschtag, zehn insgesamt. Jedes hat Vorzeichen, Ereignis und Nachspiel | sechs davon ändern einen Ankaufspreis um 12 bis 20 Prozent |
| **Bootsfahrt** | Frachtbrief und Ladeliste mit dem, was wirklich geladen war | zeigt, was gerade billig ankommt |
| **Preise** | Pasternaks Preise, alle neun Tage | nennt, was der Krämer gut bezahlt |
| **Fäden** | Der Becher des Prüfers, Fernschach auf Frachtbriefen (eine echte Partie), Seite 4 des Handbuchs | nur zum Mitlesen |

- **Wo:** Die Papiere schweben auf den drei Händlerschiffen und sieben weiteren Schiffen. Es liegen höchstens die vier neuesten ungelesenen da. Neue kommen beim nächsten Besuch.
- **Lesen:** ansehen und Tab, wie bei den Frachtpapieren. Gelesene bleiben im Katalog.
- **Laufschrift:** Bei manchen Ereignissen sagt sie es auch.
- **Zeit:** Ein Tag ist eine Minute Spielzeit. Antworten kommen so spät, wie die Nachricht unterwegs ist.

## Regeln für neue Texte

1. Alltäglich, nicht düster. Kein Betrug, kein Unheil, niemand stirbt.
2. Zwei, drei Sätze. Der letzte darf kippen.
3. Jeder Text passt zu etwas, das im Spiel stimmt.
4. Höchstens rund 230 Zeichen, sonst wird das Blatt voll.

Neue Texte kommen in `data/post.json`, Code braucht es dafür nicht. Unter `echo` steht als Schlüssel Ziel und Ware, zum Beispiel `station nahrung`.

## Ausprobieren

`godot --headless --path . -s tools/postprobe.gd -- lesen=45 saat=7` druckt 45 Tage Post. Ohne `lesen` prüft es 1.500 Tage.

## Noch offen

1. Die Linie als Hintergrund: passt sie zur Geschichte?
2. Mensch oder Tier: Die Texte legen sich nicht fest.
3. Aufträge aus echtem Mangel und Fracht in ganzen Containern.
