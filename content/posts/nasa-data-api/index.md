---
title: NASA Data API
slug: nasa-data-api
tags:
- nasa
- api
date: "2015-04-22T11:07:00+02:00"
author: marvin
draft: false
replies:
  - name: "Dirksen"
    date: "2015-04-22"
    text: "Cool! Hatte aber erst NSA gelesen. Wäre auch schön gewesen."
  - name: "marvin"
    date: "2015-04-23"
    text: "haha... das wäre noch besser gewesen. damit hätte man richtig spaß haben können :)"
---

Die NASA hat eine neue [Daten-API](https://data.nasa.gov/developer/) veröffentlicht. Es gibt schon ein paar Endpoints, aber weitere sollen folgen. Gerade fällt mir nicht wirklich was ein was ich damit machen könnte, cool ist es auf jeden Fall und anderen fallen bestimmt gleich tausende von Ideen ein. Hauptsache die Daten sind frei und abrufbar. Ein interessanter [Endpoint](https://data.nasa.gov/developer/external/planetary/#apod) ist der für das [Astronomy Picture of the Day](http://apod.nasa.gov/apod/astropix.html). Hier mal ein Billo-Beispiel:

Das [requests](http://docs.python-requests.org/en/latest/)-Modul kann man nicht genug loben. Es kann auch gleich das JSON parsen.

```
import requests
```

Hier bekommen wir die Daten für das Bild an meinem Hochzeitstag:

```
r = requests.get('https://api.data.gov/nasa/planetary/apod?date=2011-09-10&api_key=DEMO_KEY')
```

```
r.json()
```

    {u'concept_tags': False,
     u'date': u'2011-09-10',
     u'explanation': u"This dramatic time-lapse photo traces a 20 minute long, late evening rollback of the lighted Mobile Service Tower at Cape Canaveral Air Force Station Launch Complex 17. Twin spacecraft are snug inside the 13 story tall Delta 2 rocket poised for launch. The duo will journey to the Moon on NASA's Gravity Recovery and Interior Laboratory mission, GRAIL, using precision formation flying to map the Moon's gravity field. The scene was captured prior to the first launch attempt, canceled due to upper level winds, on September 8. Further launch opportunities for GRAIL begin this morning, September 10.  The GRAIL launch is the last one planned from Complex 17 on Cape Canaveral's oldest still active pad, in use since 1957.",
     u'title': u"Rollback from GRAIL's Rocket",
     u'url': u'http://apod.nasa.gov/apod/image/1109/Delta2_GRAIL_MST_rollback900.jpg'}

Neben der Beschreibung bekommen wir auch die URL für das Bild. Mal anzeigen lassen:

```
from IPython.display import Image
Image(r.json()['url'])
```

    
![jpeg](index_files/index_7_0.jpg)
    

Und siehe da... läuft! Ach ich bin wirklich mal gespannt was da noch so kommt.

([via](https://news.ycombinator.com/item?id=9416490))
