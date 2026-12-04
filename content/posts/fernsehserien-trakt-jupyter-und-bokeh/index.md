---
title: Fernsehserien, Trakt, Jupyter und Bokeh
slug: fernsehserien-trakt-jupyter-und-bokeh
tags:
- jupyter
- python
- trakt
- tv
date: "2016-02-05T15:48:00+01:00"
author: marvin
draft: false
---

Datenvisualisierung hat mich schon immer fasziniert. Leider hatte ich nie einen wirklichen Grund dafür es einzusetzen. Und doch wollte ich es mal ausprobieren. Ich habe mich sehr von [Jemus](http://blog.jemu.name/tvshows/2015/04/so-cougar-town-ended/) inspirieren lassen. Da passiert natürlich viel viel mehr und ausführlicher. Ich habe erstmal das gemacht was ich auch verstehe :). Und zwar die Episoden Ratings darzustellen.

Als erstes importiere ich ein paar Sachen. Erstmal `choice` um per Zufall Farben aus einer Palette auszuwählen. Dann `pandas` für die `DataFrames`. Um die Daten aus der Trakt-API zu bekommen benutze ich [trakt.py](https://github.com/fuzeman/trakt.py). Wieso alles selber bauen wenn es dieses schöne Modul gibt? Dann benutze ich [Bokeh](http://bokeh.pydata.org/en/latest/) um das ganze darzustellen.

```python
from random import choice

import pandas as pd
from trakt.tv import TVShow
from bokeh.plotting import figure, ColumnDataSource, output_notebook, show
from bokeh.models import HoverTool
from bokeh.palettes import Spectral9
```

Wir starten die Bokeh Ausgabe in einem jupyter-Notebook.

```python
output_notebook()
```

<div>
    <a href="http://bokeh.pydata.org" target="_blank" class="bk-logo bk-logo-small bk-logo-notebook"></a>
    <span>BokehJS successfully loaded.</span>
</div>

Hier ist die Funktion die die Daten besorgt, verarbeitet und darstellt.

```python
def ratings(show_name):
    
    # Es wird die Show definiert
    tv_show = TVShow(show_name)
    
    # Um die Staffeln ausseinander zu halten, soll jede Episode eine unterschiedliche 
    # Staffelfarbe haben. Bokeh hat ein paar Farbpaletten dabei. Ich benutze Spectral9.
    # Dazu brauchen wir noch eine liste um alle Episoden-Staffel-Farben zu speichern
    colormap = Spectral9
    colors = []
    
    # Wir brauchen eine Episoden Liste
    episodes = []
    
    # Damit die Episoden hintereinander auf der X-Achse dargestellt werden, brauchen sie
    # eine fortlaufende Nummer
    episode_number = 1
    
    # Dann arbeiten wir uns mal durch die Staffeln
    for season in tv_show.seasons:
        
        # Season 0 beinhaltet die Specials. Die werden ingnoriert
        if season.season == 0:
            continue
        
        # Eine Staffel-Farbe wird per Zufall ausgewaehlt. Wir schmeissen immer die letzte Farbe
        # aus einer Kopie der Farbenliste damit sie nicht nochmal gewaehlt wird
        if colors:
            new_colormap = colormap[:]
            new_colormap.remove(colors[-1])
            color = choice(new_colormap)
            
        else:
            color = choice(colormap)
        
        # Die Episoden 
        for episode in season.episodes:
            
            # Wenn es eine Ausstrahlungsdatum gibt, wird der Zeit-Teil weggeschnitten
            if episode.first_aired:
                aired = episode.first_aired.split('T')[0]
            else:
                aired = None
            
            # Nun werden die gesammelten Daten als Tupel der Episodenliste angehangen
            episodes.append((episode_number,
                             episode.season,
                             '{}.{}'.format(episode.season,
                                            episode.number), 
                              episode.title, 
                              aired, 
                              episode.rating))
            
            # Die Episoden-Staffel-Farbe wird der Farbenliste angehangen
            colors.append(color)
            
            # Die Episodennummer wird erhoeht
            episode_number += 1
                
    # Es wird ein DataFrame erstellt
    df = pd.DataFrame(
        episodes, 
        columns=['episode_number', 'season', 'episode', 'title', 'aired', 'rating'])

    # Es wird ein source-Objekt gebraucht damit die tooltips funktionieren.
    # Der DataFrame genuegt nicht um die Daten fuer die tooltips zu benutzen
    source = ColumnDataSource(data=df)
    
    # Wir erstellen in figure und belabeln die Achsen
    fig = figure(title=show_name)
    fig.xaxis.axis_label = 'Episodes'
    fig.yaxis.axis_label = 'Rating'
    
    # Hier bauen wir den Scatter-Plot. Wir uebergeben X und Y plus unser source-Objekt
    # und Style Geschichten. Unter anderem unsere Episoden-Farbenliste
    fig.scatter(df['episode_number'], df['rating'], 
                source=source, name='main', 
                fill_alpha=0.8, line_color='#000000', size=10, color=colors)
    
    # Ein HoverTool-Object in dem wir das Layout fuer die Tooltips festlegen
    hover = HoverTool(tooltips=[('Episode', '@episode'),
                                ('Title', '@title'),
                                ('Rating', '@rating'),
                                ('Aired', '@aired')])
    
    # Das Tool wird hinzugefuegt
    fig.add_tools(hover)
    
    # Und nun angezeigt
    show(fig)
```

Ich gebe eigentlich nicht viel auf die Ratings. Ich selber habe über Trakt noch nie etwas bewertet. Trotzdem handelt es sich um gute Daten um ein paar Sachen auszuprobieren.

Hier ein paar Ratings von Serien die mit entweder viel bedeuten oder die ich gerade schaue.

## Roswell

```python
ratings('Roswell')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Roswell">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.0</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.5</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.0</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.5</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.1</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">61</text>
<polyline points="42.0,125.1 51.8,175.2 61.5,144.1 71.3,119.0 81.1,167.7 90.8,97.2 100.6,110.0 110.4,106.6 120.1,87.9 129.9,144.1 139.7,149.4 149.4,128.2 159.2,155.2 169.0,111.3 178.7,127.5 188.5,88.3 198.3,127.5 208.0,91.9 217.8,103.5 227.6,83.2 237.3,103.5 247.1,59.4 256.9,156.9 266.6,93.9 276.4,98.4 286.2,156.9 295.9,96.4 305.7,93.9 315.5,166.9 325.2,156.3 335.0,152.8 344.8,144.1 354.5,165.6 364.3,136.9 374.1,151.7 383.8,151.7 393.6,110.2 403.4,137.3 413.1,129.8 422.9,121.2 432.7,100.6 442.4,134.7 452.2,87.9 462.0,205.0 471.7,162.8 481.5,133.0 491.3,130.5 501.0,103.5 510.8,119.7 520.6,123.8 530.3,157.6 540.1,184.7 549.9,123.8 559.6,77.6 569.4,131.9 579.2,88.7 588.9,252.3 598.7,156.3 608.5,98.4 618.2,83.2 628.0,31.7" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="125.1" r="2" fill="#000000"/>
<circle cx="51.8" cy="175.2" r="2" fill="#000000"/>
<circle cx="61.5" cy="144.1" r="2" fill="#000000"/>
<circle cx="71.3" cy="119.0" r="2" fill="#000000"/>
<circle cx="81.1" cy="167.7" r="2" fill="#000000"/>
<circle cx="90.8" cy="97.2" r="2" fill="#000000"/>
<circle cx="100.6" cy="110.0" r="2" fill="#000000"/>
<circle cx="110.4" cy="106.6" r="2" fill="#000000"/>
<circle cx="120.1" cy="87.9" r="2" fill="#000000"/>
<circle cx="129.9" cy="144.1" r="2" fill="#000000"/>
<circle cx="139.7" cy="149.4" r="2" fill="#000000"/>
<circle cx="149.4" cy="128.2" r="2" fill="#000000"/>
<circle cx="159.2" cy="155.2" r="2" fill="#000000"/>
<circle cx="169.0" cy="111.3" r="2" fill="#000000"/>
<circle cx="178.7" cy="127.5" r="2" fill="#000000"/>
<circle cx="188.5" cy="88.3" r="2" fill="#000000"/>
<circle cx="198.3" cy="127.5" r="2" fill="#000000"/>
<circle cx="208.0" cy="91.9" r="2" fill="#000000"/>
<circle cx="217.8" cy="103.5" r="2" fill="#000000"/>
<circle cx="227.6" cy="83.2" r="2" fill="#000000"/>
<circle cx="237.3" cy="103.5" r="2" fill="#000000"/>
<circle cx="247.1" cy="59.4" r="2" fill="#000000"/>
<circle cx="256.9" cy="156.9" r="2" fill="#000000"/>
<circle cx="266.6" cy="93.9" r="2" fill="#000000"/>
<circle cx="276.4" cy="98.4" r="2" fill="#000000"/>
<circle cx="286.2" cy="156.9" r="2" fill="#000000"/>
<circle cx="295.9" cy="96.4" r="2" fill="#000000"/>
<circle cx="305.7" cy="93.9" r="2" fill="#000000"/>
<circle cx="315.5" cy="166.9" r="2" fill="#000000"/>
<circle cx="325.2" cy="156.3" r="2" fill="#000000"/>
<circle cx="335.0" cy="152.8" r="2" fill="#000000"/>
<circle cx="344.8" cy="144.1" r="2" fill="#000000"/>
<circle cx="354.5" cy="165.6" r="2" fill="#000000"/>
<circle cx="364.3" cy="136.9" r="2" fill="#000000"/>
<circle cx="374.1" cy="151.7" r="2" fill="#000000"/>
<circle cx="383.8" cy="151.7" r="2" fill="#000000"/>
<circle cx="393.6" cy="110.2" r="2" fill="#000000"/>
<circle cx="403.4" cy="137.3" r="2" fill="#000000"/>
<circle cx="413.1" cy="129.8" r="2" fill="#000000"/>
<circle cx="422.9" cy="121.2" r="2" fill="#000000"/>
<circle cx="432.7" cy="100.6" r="2" fill="#000000"/>
<circle cx="442.4" cy="134.7" r="2" fill="#000000"/>
<circle cx="452.2" cy="87.9" r="2" fill="#000000"/>
<circle cx="462.0" cy="205.0" r="2" fill="#000000"/>
<circle cx="471.7" cy="162.8" r="2" fill="#000000"/>
<circle cx="481.5" cy="133.0" r="2" fill="#000000"/>
<circle cx="491.3" cy="130.5" r="2" fill="#000000"/>
<circle cx="501.0" cy="103.5" r="2" fill="#000000"/>
<circle cx="510.8" cy="119.7" r="2" fill="#000000"/>
<circle cx="520.6" cy="123.8" r="2" fill="#000000"/>
<circle cx="530.3" cy="157.6" r="2" fill="#000000"/>
<circle cx="540.1" cy="184.7" r="2" fill="#000000"/>
<circle cx="549.9" cy="123.8" r="2" fill="#000000"/>
<circle cx="559.6" cy="77.6" r="2" fill="#000000"/>
<circle cx="569.4" cy="131.9" r="2" fill="#000000"/>
<circle cx="579.2" cy="88.7" r="2" fill="#000000"/>
<circle cx="588.9" cy="252.3" r="2" fill="#000000"/>
<circle cx="598.7" cy="156.3" r="2" fill="#000000"/>
<circle cx="608.5" cy="98.4" r="2" fill="#000000"/>
<circle cx="618.2" cy="83.2" r="2" fill="#000000"/>
<circle cx="628.0" cy="31.7" r="2" fill="#000000"/>
</svg>

Die erste Serie bei der ich von einem persönlichen Fandom sprechen kann. Noch bevor ich wusste das es das Wort gibt. Ich habe damals sogar alle Bücher gelesen. Kurz hatte ich nachgedacht sie wegzuschmeissen. Leicht peinlich berührt meiner Serienliebe von damals. Habe mich doch dagegen entschieden. Die erste Staffel war grossartig. Der perfekte Mix aus Highschool und SciFi/Mystery. Danach nahm es für mich drastisch ab. Die dritte Staffel habe ich noch nicht einmal schauen können. Zu gross war die Angst vor dem Zerstören meiner Liebe zur Serie.

## Veronica Mars

```python
ratings('Veronica Mars')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Veronica Mars">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.8</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.2</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.5</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.9</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.2</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">64</text>
<polyline points="42.0,201.4 51.3,252.3 60.6,236.4 69.9,192.2 79.2,227.0 88.5,203.0 97.8,233.7 107.1,192.4 116.4,225.9 125.7,182.1 135.0,181.2 144.3,188.4 153.6,230.8 162.9,192.2 172.2,191.3 181.5,209.6 190.8,197.3 200.1,162.7 209.4,189.6 218.7,183.7 228.0,125.3 237.3,31.7 246.6,196.8 255.9,220.7 265.2,180.2 274.5,232.3 283.8,229.0 293.1,225.9 302.4,199.2 311.7,209.7 321.0,197.8 330.3,200.1 339.7,170.0 349.0,247.3 358.3,210.4 367.6,230.7 376.9,228.3 386.2,206.5 395.5,181.9 404.8,218.1 414.1,208.9 423.4,184.2 432.7,195.9 442.0,85.7 451.3,217.5 460.6,214.7 469.9,244.1 479.2,224.4 488.5,193.0 497.8,189.4 507.1,193.7 516.4,193.7 525.7,87.7 535.0,203.5 544.3,202.1 553.6,238.3 562.9,172.4 572.2,174.0 581.5,158.7 590.8,238.3 600.1,233.0 609.4,204.8 618.7,168.4 628.0,169.1" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="201.4" r="2" fill="#000000"/>
<circle cx="51.3" cy="252.3" r="2" fill="#000000"/>
<circle cx="60.6" cy="236.4" r="2" fill="#000000"/>
<circle cx="69.9" cy="192.2" r="2" fill="#000000"/>
<circle cx="79.2" cy="227.0" r="2" fill="#000000"/>
<circle cx="88.5" cy="203.0" r="2" fill="#000000"/>
<circle cx="97.8" cy="233.7" r="2" fill="#000000"/>
<circle cx="107.1" cy="192.4" r="2" fill="#000000"/>
<circle cx="116.4" cy="225.9" r="2" fill="#000000"/>
<circle cx="125.7" cy="182.1" r="2" fill="#000000"/>
<circle cx="135.0" cy="181.2" r="2" fill="#000000"/>
<circle cx="144.3" cy="188.4" r="2" fill="#000000"/>
<circle cx="153.6" cy="230.8" r="2" fill="#000000"/>
<circle cx="162.9" cy="192.2" r="2" fill="#000000"/>
<circle cx="172.2" cy="191.3" r="2" fill="#000000"/>
<circle cx="181.5" cy="209.6" r="2" fill="#000000"/>
<circle cx="190.8" cy="197.3" r="2" fill="#000000"/>
<circle cx="200.1" cy="162.7" r="2" fill="#000000"/>
<circle cx="209.4" cy="189.6" r="2" fill="#000000"/>
<circle cx="218.7" cy="183.7" r="2" fill="#000000"/>
<circle cx="228.0" cy="125.3" r="2" fill="#000000"/>
<circle cx="237.3" cy="31.7" r="2" fill="#000000"/>
<circle cx="246.6" cy="196.8" r="2" fill="#000000"/>
<circle cx="255.9" cy="220.7" r="2" fill="#000000"/>
<circle cx="265.2" cy="180.2" r="2" fill="#000000"/>
<circle cx="274.5" cy="232.3" r="2" fill="#000000"/>
<circle cx="283.8" cy="229.0" r="2" fill="#000000"/>
<circle cx="293.1" cy="225.9" r="2" fill="#000000"/>
<circle cx="302.4" cy="199.2" r="2" fill="#000000"/>
<circle cx="311.7" cy="209.7" r="2" fill="#000000"/>
<circle cx="321.0" cy="197.8" r="2" fill="#000000"/>
<circle cx="330.3" cy="200.1" r="2" fill="#000000"/>
<circle cx="339.7" cy="170.0" r="2" fill="#000000"/>
<circle cx="349.0" cy="247.3" r="2" fill="#000000"/>
<circle cx="358.3" cy="210.4" r="2" fill="#000000"/>
<circle cx="367.6" cy="230.7" r="2" fill="#000000"/>
<circle cx="376.9" cy="228.3" r="2" fill="#000000"/>
<circle cx="386.2" cy="206.5" r="2" fill="#000000"/>
<circle cx="395.5" cy="181.9" r="2" fill="#000000"/>
<circle cx="404.8" cy="218.1" r="2" fill="#000000"/>
<circle cx="414.1" cy="208.9" r="2" fill="#000000"/>
<circle cx="423.4" cy="184.2" r="2" fill="#000000"/>
<circle cx="432.7" cy="195.9" r="2" fill="#000000"/>
<circle cx="442.0" cy="85.7" r="2" fill="#000000"/>
<circle cx="451.3" cy="217.5" r="2" fill="#000000"/>
<circle cx="460.6" cy="214.7" r="2" fill="#000000"/>
<circle cx="469.9" cy="244.1" r="2" fill="#000000"/>
<circle cx="479.2" cy="224.4" r="2" fill="#000000"/>
<circle cx="488.5" cy="193.0" r="2" fill="#000000"/>
<circle cx="497.8" cy="189.4" r="2" fill="#000000"/>
<circle cx="507.1" cy="193.7" r="2" fill="#000000"/>
<circle cx="516.4" cy="193.7" r="2" fill="#000000"/>
<circle cx="525.7" cy="87.7" r="2" fill="#000000"/>
<circle cx="535.0" cy="203.5" r="2" fill="#000000"/>
<circle cx="544.3" cy="202.1" r="2" fill="#000000"/>
<circle cx="553.6" cy="238.3" r="2" fill="#000000"/>
<circle cx="562.9" cy="172.4" r="2" fill="#000000"/>
<circle cx="572.2" cy="174.0" r="2" fill="#000000"/>
<circle cx="581.5" cy="158.7" r="2" fill="#000000"/>
<circle cx="590.8" cy="238.3" r="2" fill="#000000"/>
<circle cx="600.1" cy="233.0" r="2" fill="#000000"/>
<circle cx="609.4" cy="204.8" r="2" fill="#000000"/>
<circle cx="618.7" cy="168.4" r="2" fill="#000000"/>
<circle cx="628.0" cy="169.1" r="2" fill="#000000"/>
</svg>

Vielleicht meine absolute Lieblingsserie. Veronica Mars habe ich vielleicht 4 oder 5 mal durchgeschaut. Und ich glaube dabei wird es nicht bleiben. Es so eine Serie die immer herhalten muss wenn es mir mal nicht so gut geht. Ein paar Folgen Veronica Mars sind immer eine gute Ablenkung. Alle drei Staffeln haben ungefähr die gleiche Bewertung. Dies deckt sich auch mit meiner Meinung. Drei gleich starke Staffeln. Wieso nur wurde die Serie abgesetzt? Das College-Szenario hätte noch soviel zu bieten gehabt. 

## Akte X

```python
ratings('The X-Files')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="The X-Files">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">6.6</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.5</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.4</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.3</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">10.3</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">208</text>
<polyline points="42.0,164.1 44.8,180.8 47.7,179.1 50.5,200.2 53.3,218.3 56.2,205.0 59.0,214.7 61.8,162.0 64.6,238.3 67.5,182.2 70.3,179.3 73.1,199.6 76.0,177.5 78.8,207.9 81.6,215.3 84.5,199.1 87.3,160.4 90.1,221.3 93.0,217.7 95.8,173.4 98.6,168.6 101.4,203.2 104.3,201.6 107.1,131.6 109.9,159.1 112.8,171.7 115.6,199.8 118.4,181.3 121.3,138.2 124.1,143.6 126.9,237.4 129.8,166.2 132.6,198.9 135.4,196.5 138.3,223.7 141.1,205.2 143.9,192.1 146.7,173.4 149.6,199.8 152.4,143.8 155.2,139.8 158.1,220.8 160.9,185.1 163.7,162.4 166.6,196.1 169.4,192.8 172.2,191.5 175.1,188.3 177.9,123.1 180.7,144.2 183.5,138.5 186.4,189.0 189.2,136.6 192.0,226.6 194.9,204.9 197.7,216.2 200.5,199.9 203.4,159.9 206.2,154.1 209.0,216.2 211.9,159.8 214.7,190.5 217.5,220.5 220.3,168.9 223.2,159.3 226.0,165.6 228.8,248.1 231.7,225.4 234.5,162.7 237.3,196.8 240.2,182.4 243.0,163.3 245.8,150.1 248.7,134.2 251.5,171.1 254.3,240.3 257.1,170.5 260.0,227.7 262.8,201.2 265.6,138.5 268.5,161.9 271.3,170.9 274.1,158.9 277.0,225.8 279.8,165.0 282.6,200.0 285.5,149.2 288.3,229.0 291.1,204.3 294.0,149.5 296.8,150.8 299.6,185.1 302.4,142.6 305.3,175.1 308.1,176.9 310.9,188.2 313.8,141.5 316.6,136.3 319.4,125.3 322.3,146.6 325.1,190.8 327.9,172.4 330.8,183.6 333.6,185.3 336.4,190.2 339.2,223.6 342.1,194.5 344.9,187.9 347.7,125.4 350.6,173.7 353.4,152.7 356.2,196.6 359.1,174.2 361.9,205.0 364.7,171.5 367.6,163.7 370.4,130.6 373.2,161.1 376.0,161.2 378.9,153.5 381.7,143.2 384.5,153.7 387.4,161.5 390.2,191.9 393.0,207.9 395.9,189.0 398.7,167.0 401.5,139.0 404.4,131.9 407.2,192.8 410.0,154.2 412.9,168.4 415.7,245.8 418.5,215.1 421.3,201.1 424.2,166.0 427.0,192.0 429.8,166.7 432.7,157.7 435.5,167.3 438.3,170.0 441.2,206.7 444.0,181.1 446.8,212.5 449.7,156.0 452.5,198.5 455.3,165.8 458.1,246.5 461.0,165.7 463.8,147.5 466.6,161.7 469.5,247.0 472.3,213.4 475.1,171.0 478.0,206.4 480.8,211.6 483.6,196.0 486.5,209.7 489.3,252.3 492.1,151.5 494.9,148.5 497.8,159.5 500.6,144.0 503.4,204.0 506.3,179.2 509.1,183.9 511.9,176.5 514.8,197.3 517.6,239.3 520.4,225.1 523.3,227.8 526.1,194.1 528.9,203.9 531.7,179.6 534.6,149.3 537.4,161.6 540.2,174.7 543.1,200.4 545.9,178.0 548.7,181.2 551.6,139.2 554.4,118.4 557.2,190.3 560.1,180.9 562.9,223.2 565.7,175.0 568.6,214.7 571.4,188.6 574.2,205.2 577.0,212.3 579.9,165.6 582.7,188.0 585.5,198.8 588.4,223.7 591.2,188.5 594.0,205.6 596.9,215.0 599.7,186.3 602.5,178.9 605.4,180.2 608.2,161.8 611.0,148.5 613.8,171.4 616.7,176.9 619.5,209.2 622.3,133.1 625.2,31.7 628.0,120.9" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="164.1" r="2" fill="#000000"/>
<circle cx="44.8" cy="180.8" r="2" fill="#000000"/>
<circle cx="47.7" cy="179.1" r="2" fill="#000000"/>
<circle cx="50.5" cy="200.2" r="2" fill="#000000"/>
<circle cx="53.3" cy="218.3" r="2" fill="#000000"/>
<circle cx="56.2" cy="205.0" r="2" fill="#000000"/>
<circle cx="59.0" cy="214.7" r="2" fill="#000000"/>
<circle cx="61.8" cy="162.0" r="2" fill="#000000"/>
<circle cx="64.6" cy="238.3" r="2" fill="#000000"/>
<circle cx="67.5" cy="182.2" r="2" fill="#000000"/>
<circle cx="70.3" cy="179.3" r="2" fill="#000000"/>
<circle cx="73.1" cy="199.6" r="2" fill="#000000"/>
<circle cx="76.0" cy="177.5" r="2" fill="#000000"/>
<circle cx="78.8" cy="207.9" r="2" fill="#000000"/>
<circle cx="81.6" cy="215.3" r="2" fill="#000000"/>
<circle cx="84.5" cy="199.1" r="2" fill="#000000"/>
<circle cx="87.3" cy="160.4" r="2" fill="#000000"/>
<circle cx="90.1" cy="221.3" r="2" fill="#000000"/>
<circle cx="93.0" cy="217.7" r="2" fill="#000000"/>
<circle cx="95.8" cy="173.4" r="2" fill="#000000"/>
<circle cx="98.6" cy="168.6" r="2" fill="#000000"/>
<circle cx="101.4" cy="203.2" r="2" fill="#000000"/>
<circle cx="104.3" cy="201.6" r="2" fill="#000000"/>
<circle cx="107.1" cy="131.6" r="2" fill="#000000"/>
<circle cx="109.9" cy="159.1" r="2" fill="#000000"/>
<circle cx="112.8" cy="171.7" r="2" fill="#000000"/>
<circle cx="115.6" cy="199.8" r="2" fill="#000000"/>
<circle cx="118.4" cy="181.3" r="2" fill="#000000"/>
<circle cx="121.3" cy="138.2" r="2" fill="#000000"/>
<circle cx="124.1" cy="143.6" r="2" fill="#000000"/>
<circle cx="126.9" cy="237.4" r="2" fill="#000000"/>
<circle cx="129.8" cy="166.2" r="2" fill="#000000"/>
<circle cx="132.6" cy="198.9" r="2" fill="#000000"/>
<circle cx="135.4" cy="196.5" r="2" fill="#000000"/>
<circle cx="138.3" cy="223.7" r="2" fill="#000000"/>
<circle cx="141.1" cy="205.2" r="2" fill="#000000"/>
<circle cx="143.9" cy="192.1" r="2" fill="#000000"/>
<circle cx="146.7" cy="173.4" r="2" fill="#000000"/>
<circle cx="149.6" cy="199.8" r="2" fill="#000000"/>
<circle cx="152.4" cy="143.8" r="2" fill="#000000"/>
<circle cx="155.2" cy="139.8" r="2" fill="#000000"/>
<circle cx="158.1" cy="220.8" r="2" fill="#000000"/>
<circle cx="160.9" cy="185.1" r="2" fill="#000000"/>
<circle cx="163.7" cy="162.4" r="2" fill="#000000"/>
<circle cx="166.6" cy="196.1" r="2" fill="#000000"/>
<circle cx="169.4" cy="192.8" r="2" fill="#000000"/>
<circle cx="172.2" cy="191.5" r="2" fill="#000000"/>
<circle cx="175.1" cy="188.3" r="2" fill="#000000"/>
<circle cx="177.9" cy="123.1" r="2" fill="#000000"/>
<circle cx="180.7" cy="144.2" r="2" fill="#000000"/>
<circle cx="183.5" cy="138.5" r="2" fill="#000000"/>
<circle cx="186.4" cy="189.0" r="2" fill="#000000"/>
<circle cx="189.2" cy="136.6" r="2" fill="#000000"/>
<circle cx="192.0" cy="226.6" r="2" fill="#000000"/>
<circle cx="194.9" cy="204.9" r="2" fill="#000000"/>
<circle cx="197.7" cy="216.2" r="2" fill="#000000"/>
<circle cx="200.5" cy="199.9" r="2" fill="#000000"/>
<circle cx="203.4" cy="159.9" r="2" fill="#000000"/>
<circle cx="206.2" cy="154.1" r="2" fill="#000000"/>
<circle cx="209.0" cy="216.2" r="2" fill="#000000"/>
<circle cx="211.9" cy="159.8" r="2" fill="#000000"/>
<circle cx="214.7" cy="190.5" r="2" fill="#000000"/>
<circle cx="217.5" cy="220.5" r="2" fill="#000000"/>
<circle cx="220.3" cy="168.9" r="2" fill="#000000"/>
<circle cx="223.2" cy="159.3" r="2" fill="#000000"/>
<circle cx="226.0" cy="165.6" r="2" fill="#000000"/>
<circle cx="228.8" cy="248.1" r="2" fill="#000000"/>
<circle cx="231.7" cy="225.4" r="2" fill="#000000"/>
<circle cx="234.5" cy="162.7" r="2" fill="#000000"/>
<circle cx="237.3" cy="196.8" r="2" fill="#000000"/>
<circle cx="240.2" cy="182.4" r="2" fill="#000000"/>
<circle cx="243.0" cy="163.3" r="2" fill="#000000"/>
<circle cx="245.8" cy="150.1" r="2" fill="#000000"/>
<circle cx="248.7" cy="134.2" r="2" fill="#000000"/>
<circle cx="251.5" cy="171.1" r="2" fill="#000000"/>
<circle cx="254.3" cy="240.3" r="2" fill="#000000"/>
<circle cx="257.1" cy="170.5" r="2" fill="#000000"/>
<circle cx="260.0" cy="227.7" r="2" fill="#000000"/>
<circle cx="262.8" cy="201.2" r="2" fill="#000000"/>
<circle cx="265.6" cy="138.5" r="2" fill="#000000"/>
<circle cx="268.5" cy="161.9" r="2" fill="#000000"/>
<circle cx="271.3" cy="170.9" r="2" fill="#000000"/>
<circle cx="274.1" cy="158.9" r="2" fill="#000000"/>
<circle cx="277.0" cy="225.8" r="2" fill="#000000"/>
<circle cx="279.8" cy="165.0" r="2" fill="#000000"/>
<circle cx="282.6" cy="200.0" r="2" fill="#000000"/>
<circle cx="285.5" cy="149.2" r="2" fill="#000000"/>
<circle cx="288.3" cy="229.0" r="2" fill="#000000"/>
<circle cx="291.1" cy="204.3" r="2" fill="#000000"/>
<circle cx="294.0" cy="149.5" r="2" fill="#000000"/>
<circle cx="296.8" cy="150.8" r="2" fill="#000000"/>
<circle cx="299.6" cy="185.1" r="2" fill="#000000"/>
<circle cx="302.4" cy="142.6" r="2" fill="#000000"/>
<circle cx="305.3" cy="175.1" r="2" fill="#000000"/>
<circle cx="308.1" cy="176.9" r="2" fill="#000000"/>
<circle cx="310.9" cy="188.2" r="2" fill="#000000"/>
<circle cx="313.8" cy="141.5" r="2" fill="#000000"/>
<circle cx="316.6" cy="136.3" r="2" fill="#000000"/>
<circle cx="319.4" cy="125.3" r="2" fill="#000000"/>
<circle cx="322.3" cy="146.6" r="2" fill="#000000"/>
<circle cx="325.1" cy="190.8" r="2" fill="#000000"/>
<circle cx="327.9" cy="172.4" r="2" fill="#000000"/>
<circle cx="330.8" cy="183.6" r="2" fill="#000000"/>
<circle cx="333.6" cy="185.3" r="2" fill="#000000"/>
<circle cx="336.4" cy="190.2" r="2" fill="#000000"/>
<circle cx="339.2" cy="223.6" r="2" fill="#000000"/>
<circle cx="342.1" cy="194.5" r="2" fill="#000000"/>
<circle cx="344.9" cy="187.9" r="2" fill="#000000"/>
<circle cx="347.7" cy="125.4" r="2" fill="#000000"/>
<circle cx="350.6" cy="173.7" r="2" fill="#000000"/>
<circle cx="353.4" cy="152.7" r="2" fill="#000000"/>
<circle cx="356.2" cy="196.6" r="2" fill="#000000"/>
<circle cx="359.1" cy="174.2" r="2" fill="#000000"/>
<circle cx="361.9" cy="205.0" r="2" fill="#000000"/>
<circle cx="364.7" cy="171.5" r="2" fill="#000000"/>
<circle cx="367.6" cy="163.7" r="2" fill="#000000"/>
<circle cx="370.4" cy="130.6" r="2" fill="#000000"/>
<circle cx="373.2" cy="161.1" r="2" fill="#000000"/>
<circle cx="376.0" cy="161.2" r="2" fill="#000000"/>
<circle cx="378.9" cy="153.5" r="2" fill="#000000"/>
<circle cx="381.7" cy="143.2" r="2" fill="#000000"/>
<circle cx="384.5" cy="153.7" r="2" fill="#000000"/>
<circle cx="387.4" cy="161.5" r="2" fill="#000000"/>
<circle cx="390.2" cy="191.9" r="2" fill="#000000"/>
<circle cx="393.0" cy="207.9" r="2" fill="#000000"/>
<circle cx="395.9" cy="189.0" r="2" fill="#000000"/>
<circle cx="398.7" cy="167.0" r="2" fill="#000000"/>
<circle cx="401.5" cy="139.0" r="2" fill="#000000"/>
<circle cx="404.4" cy="131.9" r="2" fill="#000000"/>
<circle cx="407.2" cy="192.8" r="2" fill="#000000"/>
<circle cx="410.0" cy="154.2" r="2" fill="#000000"/>
<circle cx="412.9" cy="168.4" r="2" fill="#000000"/>
<circle cx="415.7" cy="245.8" r="2" fill="#000000"/>
<circle cx="418.5" cy="215.1" r="2" fill="#000000"/>
<circle cx="421.3" cy="201.1" r="2" fill="#000000"/>
<circle cx="424.2" cy="166.0" r="2" fill="#000000"/>
<circle cx="427.0" cy="192.0" r="2" fill="#000000"/>
<circle cx="429.8" cy="166.7" r="2" fill="#000000"/>
<circle cx="432.7" cy="157.7" r="2" fill="#000000"/>
<circle cx="435.5" cy="167.3" r="2" fill="#000000"/>
<circle cx="438.3" cy="170.0" r="2" fill="#000000"/>
<circle cx="441.2" cy="206.7" r="2" fill="#000000"/>
<circle cx="444.0" cy="181.1" r="2" fill="#000000"/>
<circle cx="446.8" cy="212.5" r="2" fill="#000000"/>
<circle cx="449.7" cy="156.0" r="2" fill="#000000"/>
<circle cx="452.5" cy="198.5" r="2" fill="#000000"/>
<circle cx="455.3" cy="165.8" r="2" fill="#000000"/>
<circle cx="458.1" cy="246.5" r="2" fill="#000000"/>
<circle cx="461.0" cy="165.7" r="2" fill="#000000"/>
<circle cx="463.8" cy="147.5" r="2" fill="#000000"/>
<circle cx="466.6" cy="161.7" r="2" fill="#000000"/>
<circle cx="469.5" cy="247.0" r="2" fill="#000000"/>
<circle cx="472.3" cy="213.4" r="2" fill="#000000"/>
<circle cx="475.1" cy="171.0" r="2" fill="#000000"/>
<circle cx="478.0" cy="206.4" r="2" fill="#000000"/>
<circle cx="480.8" cy="211.6" r="2" fill="#000000"/>
<circle cx="483.6" cy="196.0" r="2" fill="#000000"/>
<circle cx="486.5" cy="209.7" r="2" fill="#000000"/>
<circle cx="489.3" cy="252.3" r="2" fill="#000000"/>
<circle cx="492.1" cy="151.5" r="2" fill="#000000"/>
<circle cx="494.9" cy="148.5" r="2" fill="#000000"/>
<circle cx="497.8" cy="159.5" r="2" fill="#000000"/>
<circle cx="500.6" cy="144.0" r="2" fill="#000000"/>
<circle cx="503.4" cy="204.0" r="2" fill="#000000"/>
<circle cx="506.3" cy="179.2" r="2" fill="#000000"/>
<circle cx="509.1" cy="183.9" r="2" fill="#000000"/>
<circle cx="511.9" cy="176.5" r="2" fill="#000000"/>
<circle cx="514.8" cy="197.3" r="2" fill="#000000"/>
<circle cx="517.6" cy="239.3" r="2" fill="#000000"/>
<circle cx="520.4" cy="225.1" r="2" fill="#000000"/>
<circle cx="523.3" cy="227.8" r="2" fill="#000000"/>
<circle cx="526.1" cy="194.1" r="2" fill="#000000"/>
<circle cx="528.9" cy="203.9" r="2" fill="#000000"/>
<circle cx="531.7" cy="179.6" r="2" fill="#000000"/>
<circle cx="534.6" cy="149.3" r="2" fill="#000000"/>
<circle cx="537.4" cy="161.6" r="2" fill="#000000"/>
<circle cx="540.2" cy="174.7" r="2" fill="#000000"/>
<circle cx="543.1" cy="200.4" r="2" fill="#000000"/>
<circle cx="545.9" cy="178.0" r="2" fill="#000000"/>
<circle cx="548.7" cy="181.2" r="2" fill="#000000"/>
<circle cx="551.6" cy="139.2" r="2" fill="#000000"/>
<circle cx="554.4" cy="118.4" r="2" fill="#000000"/>
<circle cx="557.2" cy="190.3" r="2" fill="#000000"/>
<circle cx="560.1" cy="180.9" r="2" fill="#000000"/>
<circle cx="562.9" cy="223.2" r="2" fill="#000000"/>
<circle cx="565.7" cy="175.0" r="2" fill="#000000"/>
<circle cx="568.6" cy="214.7" r="2" fill="#000000"/>
<circle cx="571.4" cy="188.6" r="2" fill="#000000"/>
<circle cx="574.2" cy="205.2" r="2" fill="#000000"/>
<circle cx="577.0" cy="212.3" r="2" fill="#000000"/>
<circle cx="579.9" cy="165.6" r="2" fill="#000000"/>
<circle cx="582.7" cy="188.0" r="2" fill="#000000"/>
<circle cx="585.5" cy="198.8" r="2" fill="#000000"/>
<circle cx="588.4" cy="223.7" r="2" fill="#000000"/>
<circle cx="591.2" cy="188.5" r="2" fill="#000000"/>
<circle cx="594.0" cy="205.6" r="2" fill="#000000"/>
<circle cx="596.9" cy="215.0" r="2" fill="#000000"/>
<circle cx="599.7" cy="186.3" r="2" fill="#000000"/>
<circle cx="602.5" cy="178.9" r="2" fill="#000000"/>
<circle cx="605.4" cy="180.2" r="2" fill="#000000"/>
<circle cx="608.2" cy="161.8" r="2" fill="#000000"/>
<circle cx="611.0" cy="148.5" r="2" fill="#000000"/>
<circle cx="613.8" cy="171.4" r="2" fill="#000000"/>
<circle cx="616.7" cy="176.9" r="2" fill="#000000"/>
<circle cx="619.5" cy="209.2" r="2" fill="#000000"/>
<circle cx="622.3" cy="133.1" r="2" fill="#000000"/>
<circle cx="625.2" cy="31.7" r="2" fill="#000000"/>
<circle cx="628.0" cy="120.9" r="2" fill="#000000"/>
</svg>

Mit einem Knall wurde auf einmal eine zehnte Staffel angekündigt und gestern lief davon die dritte Folge. Auch wenn ich nur ein wenig mit Akte X vertraut bin, die drei Episoden haben mir bis jetzt sehr gefallen. Anscheinend alle Staffeln mit gleichen Höhen und Tiefen.

## Downton Abbey

```python
ratings('Downton Abbey')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Downton Abbey">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.6</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.0</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.4</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.7</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.1</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">48</text>
<polyline points="42.0,157.1 54.5,136.7 66.9,147.7 79.4,153.0 91.9,109.8 104.3,121.1 116.8,74.2 129.3,111.6 141.7,145.8 154.2,145.9 166.7,126.5 179.1,125.6 191.6,136.8 204.1,131.4 216.6,116.4 229.0,130.1 241.5,170.5 254.0,139.4 266.4,167.6 278.9,113.4 291.4,168.8 303.8,155.8 316.3,118.0 328.8,156.6 341.2,191.0 353.7,184.3 366.2,197.8 378.6,171.3 391.1,163.5 403.6,148.5 416.0,166.4 428.5,192.3 441.0,199.7 453.4,192.4 465.9,216.3 478.4,204.9 490.9,187.1 503.3,176.6 515.8,133.8 528.3,217.5 540.7,252.3 553.2,199.5 565.7,210.6 578.1,185.3 590.6,224.5 603.1,202.8 615.5,146.7 628.0,31.7" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="157.1" r="2" fill="#000000"/>
<circle cx="54.5" cy="136.7" r="2" fill="#000000"/>
<circle cx="66.9" cy="147.7" r="2" fill="#000000"/>
<circle cx="79.4" cy="153.0" r="2" fill="#000000"/>
<circle cx="91.9" cy="109.8" r="2" fill="#000000"/>
<circle cx="104.3" cy="121.1" r="2" fill="#000000"/>
<circle cx="116.8" cy="74.2" r="2" fill="#000000"/>
<circle cx="129.3" cy="111.6" r="2" fill="#000000"/>
<circle cx="141.7" cy="145.8" r="2" fill="#000000"/>
<circle cx="154.2" cy="145.9" r="2" fill="#000000"/>
<circle cx="166.7" cy="126.5" r="2" fill="#000000"/>
<circle cx="179.1" cy="125.6" r="2" fill="#000000"/>
<circle cx="191.6" cy="136.8" r="2" fill="#000000"/>
<circle cx="204.1" cy="131.4" r="2" fill="#000000"/>
<circle cx="216.6" cy="116.4" r="2" fill="#000000"/>
<circle cx="229.0" cy="130.1" r="2" fill="#000000"/>
<circle cx="241.5" cy="170.5" r="2" fill="#000000"/>
<circle cx="254.0" cy="139.4" r="2" fill="#000000"/>
<circle cx="266.4" cy="167.6" r="2" fill="#000000"/>
<circle cx="278.9" cy="113.4" r="2" fill="#000000"/>
<circle cx="291.4" cy="168.8" r="2" fill="#000000"/>
<circle cx="303.8" cy="155.8" r="2" fill="#000000"/>
<circle cx="316.3" cy="118.0" r="2" fill="#000000"/>
<circle cx="328.8" cy="156.6" r="2" fill="#000000"/>
<circle cx="341.2" cy="191.0" r="2" fill="#000000"/>
<circle cx="353.7" cy="184.3" r="2" fill="#000000"/>
<circle cx="366.2" cy="197.8" r="2" fill="#000000"/>
<circle cx="378.6" cy="171.3" r="2" fill="#000000"/>
<circle cx="391.1" cy="163.5" r="2" fill="#000000"/>
<circle cx="403.6" cy="148.5" r="2" fill="#000000"/>
<circle cx="416.0" cy="166.4" r="2" fill="#000000"/>
<circle cx="428.5" cy="192.3" r="2" fill="#000000"/>
<circle cx="441.0" cy="199.7" r="2" fill="#000000"/>
<circle cx="453.4" cy="192.4" r="2" fill="#000000"/>
<circle cx="465.9" cy="216.3" r="2" fill="#000000"/>
<circle cx="478.4" cy="204.9" r="2" fill="#000000"/>
<circle cx="490.9" cy="187.1" r="2" fill="#000000"/>
<circle cx="503.3" cy="176.6" r="2" fill="#000000"/>
<circle cx="515.8" cy="133.8" r="2" fill="#000000"/>
<circle cx="528.3" cy="217.5" r="2" fill="#000000"/>
<circle cx="540.7" cy="252.3" r="2" fill="#000000"/>
<circle cx="553.2" cy="199.5" r="2" fill="#000000"/>
<circle cx="565.7" cy="210.6" r="2" fill="#000000"/>
<circle cx="578.1" cy="185.3" r="2" fill="#000000"/>
<circle cx="590.6" cy="224.5" r="2" fill="#000000"/>
<circle cx="603.1" cy="202.8" r="2" fill="#000000"/>
<circle cx="615.5" cy="146.7" r="2" fill="#000000"/>
<circle cx="628.0" cy="31.7" r="2" fill="#000000"/>
</svg>

Ich hätte nicht gedacht das mich diese Geschichte so packt und emotional macht. Doch Downton Abbey wurde für mich zu einer Herzensangelegenheit. Jeden Staffeln mit viel Tränen. Den Abfall der Ratings nach hinten decken sich nicht mit meiner Meinung. Ich fand alle 6 ziemlich stark.

## Californication

```python
ratings('Californication')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Californication">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.4</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.7</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.1</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.5</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.8</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">84</text>
<polyline points="42.0,74.4 49.1,118.0 56.1,118.0 63.2,94.5 70.2,122.7 77.3,119.2 84.4,132.2 91.4,123.2 98.5,99.1 105.5,89.6 112.6,117.3 119.7,41.5 126.7,119.8 133.8,116.1 140.8,156.3 147.9,106.4 155.0,142.7 162.0,110.5 169.1,115.4 176.1,130.7 183.2,141.5 190.3,131.2 197.3,114.5 204.4,85.6 211.4,151.4 218.5,166.1 225.6,132.2 232.6,78.3 239.7,137.1 246.7,168.3 253.8,157.1 260.9,31.7 267.9,172.5 275.0,162.7 282.0,157.0 289.1,63.7 296.2,73.3 303.2,121.8 310.3,141.9 317.3,100.5 324.4,121.5 331.5,101.6 338.5,133.8 345.6,111.3 352.7,134.1 359.7,117.7 366.8,144.3 373.8,56.6 380.9,88.8 388.0,89.4 395.0,99.7 402.1,101.8 409.1,71.8 416.2,117.4 423.3,88.2 430.3,93.8 437.4,91.0 444.4,82.1 451.5,53.2 458.6,57.6 465.6,180.8 472.7,148.3 479.7,146.1 486.8,152.0 493.9,154.7 500.9,121.8 508.0,149.1 515.0,164.5 522.1,142.3 529.2,161.5 536.2,130.2 543.3,103.6 550.3,170.1 557.4,157.1 564.5,176.4 571.5,189.7 578.6,155.7 585.6,198.2 592.7,181.3 599.8,163.0 606.8,252.3 613.9,183.9 620.9,210.3 628.0,133.4" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="74.4" r="2" fill="#000000"/>
<circle cx="49.1" cy="118.0" r="2" fill="#000000"/>
<circle cx="56.1" cy="118.0" r="2" fill="#000000"/>
<circle cx="63.2" cy="94.5" r="2" fill="#000000"/>
<circle cx="70.2" cy="122.7" r="2" fill="#000000"/>
<circle cx="77.3" cy="119.2" r="2" fill="#000000"/>
<circle cx="84.4" cy="132.2" r="2" fill="#000000"/>
<circle cx="91.4" cy="123.2" r="2" fill="#000000"/>
<circle cx="98.5" cy="99.1" r="2" fill="#000000"/>
<circle cx="105.5" cy="89.6" r="2" fill="#000000"/>
<circle cx="112.6" cy="117.3" r="2" fill="#000000"/>
<circle cx="119.7" cy="41.5" r="2" fill="#000000"/>
<circle cx="126.7" cy="119.8" r="2" fill="#000000"/>
<circle cx="133.8" cy="116.1" r="2" fill="#000000"/>
<circle cx="140.8" cy="156.3" r="2" fill="#000000"/>
<circle cx="147.9" cy="106.4" r="2" fill="#000000"/>
<circle cx="155.0" cy="142.7" r="2" fill="#000000"/>
<circle cx="162.0" cy="110.5" r="2" fill="#000000"/>
<circle cx="169.1" cy="115.4" r="2" fill="#000000"/>
<circle cx="176.1" cy="130.7" r="2" fill="#000000"/>
<circle cx="183.2" cy="141.5" r="2" fill="#000000"/>
<circle cx="190.3" cy="131.2" r="2" fill="#000000"/>
<circle cx="197.3" cy="114.5" r="2" fill="#000000"/>
<circle cx="204.4" cy="85.6" r="2" fill="#000000"/>
<circle cx="211.4" cy="151.4" r="2" fill="#000000"/>
<circle cx="218.5" cy="166.1" r="2" fill="#000000"/>
<circle cx="225.6" cy="132.2" r="2" fill="#000000"/>
<circle cx="232.6" cy="78.3" r="2" fill="#000000"/>
<circle cx="239.7" cy="137.1" r="2" fill="#000000"/>
<circle cx="246.7" cy="168.3" r="2" fill="#000000"/>
<circle cx="253.8" cy="157.1" r="2" fill="#000000"/>
<circle cx="260.9" cy="31.7" r="2" fill="#000000"/>
<circle cx="267.9" cy="172.5" r="2" fill="#000000"/>
<circle cx="275.0" cy="162.7" r="2" fill="#000000"/>
<circle cx="282.0" cy="157.0" r="2" fill="#000000"/>
<circle cx="289.1" cy="63.7" r="2" fill="#000000"/>
<circle cx="296.2" cy="73.3" r="2" fill="#000000"/>
<circle cx="303.2" cy="121.8" r="2" fill="#000000"/>
<circle cx="310.3" cy="141.9" r="2" fill="#000000"/>
<circle cx="317.3" cy="100.5" r="2" fill="#000000"/>
<circle cx="324.4" cy="121.5" r="2" fill="#000000"/>
<circle cx="331.5" cy="101.6" r="2" fill="#000000"/>
<circle cx="338.5" cy="133.8" r="2" fill="#000000"/>
<circle cx="345.6" cy="111.3" r="2" fill="#000000"/>
<circle cx="352.7" cy="134.1" r="2" fill="#000000"/>
<circle cx="359.7" cy="117.7" r="2" fill="#000000"/>
<circle cx="366.8" cy="144.3" r="2" fill="#000000"/>
<circle cx="373.8" cy="56.6" r="2" fill="#000000"/>
<circle cx="380.9" cy="88.8" r="2" fill="#000000"/>
<circle cx="388.0" cy="89.4" r="2" fill="#000000"/>
<circle cx="395.0" cy="99.7" r="2" fill="#000000"/>
<circle cx="402.1" cy="101.8" r="2" fill="#000000"/>
<circle cx="409.1" cy="71.8" r="2" fill="#000000"/>
<circle cx="416.2" cy="117.4" r="2" fill="#000000"/>
<circle cx="423.3" cy="88.2" r="2" fill="#000000"/>
<circle cx="430.3" cy="93.8" r="2" fill="#000000"/>
<circle cx="437.4" cy="91.0" r="2" fill="#000000"/>
<circle cx="444.4" cy="82.1" r="2" fill="#000000"/>
<circle cx="451.5" cy="53.2" r="2" fill="#000000"/>
<circle cx="458.6" cy="57.6" r="2" fill="#000000"/>
<circle cx="465.6" cy="180.8" r="2" fill="#000000"/>
<circle cx="472.7" cy="148.3" r="2" fill="#000000"/>
<circle cx="479.7" cy="146.1" r="2" fill="#000000"/>
<circle cx="486.8" cy="152.0" r="2" fill="#000000"/>
<circle cx="493.9" cy="154.7" r="2" fill="#000000"/>
<circle cx="500.9" cy="121.8" r="2" fill="#000000"/>
<circle cx="508.0" cy="149.1" r="2" fill="#000000"/>
<circle cx="515.0" cy="164.5" r="2" fill="#000000"/>
<circle cx="522.1" cy="142.3" r="2" fill="#000000"/>
<circle cx="529.2" cy="161.5" r="2" fill="#000000"/>
<circle cx="536.2" cy="130.2" r="2" fill="#000000"/>
<circle cx="543.3" cy="103.6" r="2" fill="#000000"/>
<circle cx="550.3" cy="170.1" r="2" fill="#000000"/>
<circle cx="557.4" cy="157.1" r="2" fill="#000000"/>
<circle cx="564.5" cy="176.4" r="2" fill="#000000"/>
<circle cx="571.5" cy="189.7" r="2" fill="#000000"/>
<circle cx="578.6" cy="155.7" r="2" fill="#000000"/>
<circle cx="585.6" cy="198.2" r="2" fill="#000000"/>
<circle cx="592.7" cy="181.3" r="2" fill="#000000"/>
<circle cx="599.8" cy="163.0" r="2" fill="#000000"/>
<circle cx="606.8" cy="252.3" r="2" fill="#000000"/>
<circle cx="613.9" cy="183.9" r="2" fill="#000000"/>
<circle cx="620.9" cy="210.3" r="2" fill="#000000"/>
<circle cx="628.0" cy="133.4" r="2" fill="#000000"/>
</svg>

Eher so mal reingeschnuppert weil auf Netflix. Teilweise sehr unterhaltsam. Sonst kann ich nicht viel darüber sagen. Bin auch erst bei Staffel 4. Danach war ich wieder gesund und hatte keine Zeit mehr ;-).

## Modern Family

```python
ratings('Modern Family')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Modern Family">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">-0.8</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">2.1</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">5.0</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.9</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">10.8</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">159</text>
<polyline points="42.0,73.5 45.7,73.9 49.4,73.8 53.1,70.7 56.8,71.4 60.5,72.3 64.3,71.1 68.0,77.8 71.7,68.8 75.4,70.3 79.1,72.7 82.8,72.6 86.5,72.3 90.2,73.2 93.9,65.0 97.6,72.1 101.3,71.8 105.1,70.5 108.8,70.3 112.5,75.7 116.2,73.8 119.9,70.6 123.6,66.5 127.3,66.1 131.0,73.3 134.7,71.6 138.4,74.8 142.1,73.6 145.8,71.9 149.6,70.6 153.3,74.4 157.0,69.2 160.7,78.4 164.4,74.8 168.1,70.6 171.8,72.5 175.5,65.0 179.2,72.7 182.9,74.6 186.6,71.8 190.4,76.3 194.1,70.3 197.8,72.7 201.5,72.2 205.2,71.3 208.9,70.4 212.6,70.2 216.3,71.1 220.0,72.9 223.7,70.1 227.4,71.9 231.2,72.0 234.9,73.0 238.6,73.8 242.3,67.6 246.0,70.3 249.7,71.1 253.4,70.4 257.1,73.2 260.8,72.6 264.5,66.6 268.2,70.0 271.9,68.0 275.7,70.0 279.4,68.2 283.1,71.7 286.8,69.4 290.5,72.4 294.2,72.9 297.9,66.4 301.6,72.7 305.3,65.0 309.0,69.9 312.7,68.3 316.5,73.1 320.2,76.2 323.9,74.9 327.6,74.8 331.3,71.0 335.0,71.0 338.7,75.2 342.4,74.9 346.1,72.6 349.8,69.3 353.5,68.0 357.3,77.5 361.0,76.0 364.7,80.3 368.4,72.2 372.1,70.7 375.8,70.5 379.5,73.3 383.2,75.1 386.9,72.4 390.6,72.6 394.3,70.7 398.1,70.8 401.8,72.3 405.5,74.7 409.2,71.9 412.9,70.2 416.6,74.5 420.3,74.5 424.0,75.1 427.7,75.3 431.4,73.9 435.1,75.2 438.8,71.5 442.6,74.0 446.3,72.5 450.0,74.6 453.7,75.0 457.4,73.9 461.1,65.9 464.8,74.7 468.5,74.8 472.2,76.3 475.9,72.4 479.6,73.4 483.4,68.4 487.1,75.0 490.8,77.3 494.5,78.6 498.2,78.6 501.9,78.7 505.6,78.0 509.3,73.6 513.0,75.0 516.7,82.4 520.4,74.8 524.2,83.9 527.9,88.6 531.6,86.9 535.3,85.1 539.0,86.3 542.7,68.3 546.4,85.1 550.1,89.7 553.8,86.9 557.5,84.7 561.2,87.0 564.9,84.3 568.7,84.6 572.4,78.0 576.1,85.6 579.8,87.4 583.5,86.0 587.2,85.1 590.9,88.6 594.6,86.1 598.3,80.4 602.0,83.7 605.7,79.4 609.5,87.1 613.2,84.4 616.9,91.8 620.6,53.7 624.3,31.7 628.0,252.3" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="73.5" r="2" fill="#000000"/>
<circle cx="45.7" cy="73.9" r="2" fill="#000000"/>
<circle cx="49.4" cy="73.8" r="2" fill="#000000"/>
<circle cx="53.1" cy="70.7" r="2" fill="#000000"/>
<circle cx="56.8" cy="71.4" r="2" fill="#000000"/>
<circle cx="60.5" cy="72.3" r="2" fill="#000000"/>
<circle cx="64.3" cy="71.1" r="2" fill="#000000"/>
<circle cx="68.0" cy="77.8" r="2" fill="#000000"/>
<circle cx="71.7" cy="68.8" r="2" fill="#000000"/>
<circle cx="75.4" cy="70.3" r="2" fill="#000000"/>
<circle cx="79.1" cy="72.7" r="2" fill="#000000"/>
<circle cx="82.8" cy="72.6" r="2" fill="#000000"/>
<circle cx="86.5" cy="72.3" r="2" fill="#000000"/>
<circle cx="90.2" cy="73.2" r="2" fill="#000000"/>
<circle cx="93.9" cy="65.0" r="2" fill="#000000"/>
<circle cx="97.6" cy="72.1" r="2" fill="#000000"/>
<circle cx="101.3" cy="71.8" r="2" fill="#000000"/>
<circle cx="105.1" cy="70.5" r="2" fill="#000000"/>
<circle cx="108.8" cy="70.3" r="2" fill="#000000"/>
<circle cx="112.5" cy="75.7" r="2" fill="#000000"/>
<circle cx="116.2" cy="73.8" r="2" fill="#000000"/>
<circle cx="119.9" cy="70.6" r="2" fill="#000000"/>
<circle cx="123.6" cy="66.5" r="2" fill="#000000"/>
<circle cx="127.3" cy="66.1" r="2" fill="#000000"/>
<circle cx="131.0" cy="73.3" r="2" fill="#000000"/>
<circle cx="134.7" cy="71.6" r="2" fill="#000000"/>
<circle cx="138.4" cy="74.8" r="2" fill="#000000"/>
<circle cx="142.1" cy="73.6" r="2" fill="#000000"/>
<circle cx="145.8" cy="71.9" r="2" fill="#000000"/>
<circle cx="149.6" cy="70.6" r="2" fill="#000000"/>
<circle cx="153.3" cy="74.4" r="2" fill="#000000"/>
<circle cx="157.0" cy="69.2" r="2" fill="#000000"/>
<circle cx="160.7" cy="78.4" r="2" fill="#000000"/>
<circle cx="164.4" cy="74.8" r="2" fill="#000000"/>
<circle cx="168.1" cy="70.6" r="2" fill="#000000"/>
<circle cx="171.8" cy="72.5" r="2" fill="#000000"/>
<circle cx="175.5" cy="65.0" r="2" fill="#000000"/>
<circle cx="179.2" cy="72.7" r="2" fill="#000000"/>
<circle cx="182.9" cy="74.6" r="2" fill="#000000"/>
<circle cx="186.6" cy="71.8" r="2" fill="#000000"/>
<circle cx="190.4" cy="76.3" r="2" fill="#000000"/>
<circle cx="194.1" cy="70.3" r="2" fill="#000000"/>
<circle cx="197.8" cy="72.7" r="2" fill="#000000"/>
<circle cx="201.5" cy="72.2" r="2" fill="#000000"/>
<circle cx="205.2" cy="71.3" r="2" fill="#000000"/>
<circle cx="208.9" cy="70.4" r="2" fill="#000000"/>
<circle cx="212.6" cy="70.2" r="2" fill="#000000"/>
<circle cx="216.3" cy="71.1" r="2" fill="#000000"/>
<circle cx="220.0" cy="72.9" r="2" fill="#000000"/>
<circle cx="223.7" cy="70.1" r="2" fill="#000000"/>
<circle cx="227.4" cy="71.9" r="2" fill="#000000"/>
<circle cx="231.2" cy="72.0" r="2" fill="#000000"/>
<circle cx="234.9" cy="73.0" r="2" fill="#000000"/>
<circle cx="238.6" cy="73.8" r="2" fill="#000000"/>
<circle cx="242.3" cy="67.6" r="2" fill="#000000"/>
<circle cx="246.0" cy="70.3" r="2" fill="#000000"/>
<circle cx="249.7" cy="71.1" r="2" fill="#000000"/>
<circle cx="253.4" cy="70.4" r="2" fill="#000000"/>
<circle cx="257.1" cy="73.2" r="2" fill="#000000"/>
<circle cx="260.8" cy="72.6" r="2" fill="#000000"/>
<circle cx="264.5" cy="66.6" r="2" fill="#000000"/>
<circle cx="268.2" cy="70.0" r="2" fill="#000000"/>
<circle cx="271.9" cy="68.0" r="2" fill="#000000"/>
<circle cx="275.7" cy="70.0" r="2" fill="#000000"/>
<circle cx="279.4" cy="68.2" r="2" fill="#000000"/>
<circle cx="283.1" cy="71.7" r="2" fill="#000000"/>
<circle cx="286.8" cy="69.4" r="2" fill="#000000"/>
<circle cx="290.5" cy="72.4" r="2" fill="#000000"/>
<circle cx="294.2" cy="72.9" r="2" fill="#000000"/>
<circle cx="297.9" cy="66.4" r="2" fill="#000000"/>
<circle cx="301.6" cy="72.7" r="2" fill="#000000"/>
<circle cx="305.3" cy="65.0" r="2" fill="#000000"/>
<circle cx="309.0" cy="69.9" r="2" fill="#000000"/>
<circle cx="312.7" cy="68.3" r="2" fill="#000000"/>
<circle cx="316.5" cy="73.1" r="2" fill="#000000"/>
<circle cx="320.2" cy="76.2" r="2" fill="#000000"/>
<circle cx="323.9" cy="74.9" r="2" fill="#000000"/>
<circle cx="327.6" cy="74.8" r="2" fill="#000000"/>
<circle cx="331.3" cy="71.0" r="2" fill="#000000"/>
<circle cx="335.0" cy="71.0" r="2" fill="#000000"/>
<circle cx="338.7" cy="75.2" r="2" fill="#000000"/>
<circle cx="342.4" cy="74.9" r="2" fill="#000000"/>
<circle cx="346.1" cy="72.6" r="2" fill="#000000"/>
<circle cx="349.8" cy="69.3" r="2" fill="#000000"/>
<circle cx="353.5" cy="68.0" r="2" fill="#000000"/>
<circle cx="357.3" cy="77.5" r="2" fill="#000000"/>
<circle cx="361.0" cy="76.0" r="2" fill="#000000"/>
<circle cx="364.7" cy="80.3" r="2" fill="#000000"/>
<circle cx="368.4" cy="72.2" r="2" fill="#000000"/>
<circle cx="372.1" cy="70.7" r="2" fill="#000000"/>
<circle cx="375.8" cy="70.5" r="2" fill="#000000"/>
<circle cx="379.5" cy="73.3" r="2" fill="#000000"/>
<circle cx="383.2" cy="75.1" r="2" fill="#000000"/>
<circle cx="386.9" cy="72.4" r="2" fill="#000000"/>
<circle cx="390.6" cy="72.6" r="2" fill="#000000"/>
<circle cx="394.3" cy="70.7" r="2" fill="#000000"/>
<circle cx="398.1" cy="70.8" r="2" fill="#000000"/>
<circle cx="401.8" cy="72.3" r="2" fill="#000000"/>
<circle cx="405.5" cy="74.7" r="2" fill="#000000"/>
<circle cx="409.2" cy="71.9" r="2" fill="#000000"/>
<circle cx="412.9" cy="70.2" r="2" fill="#000000"/>
<circle cx="416.6" cy="74.5" r="2" fill="#000000"/>
<circle cx="420.3" cy="74.5" r="2" fill="#000000"/>
<circle cx="424.0" cy="75.1" r="2" fill="#000000"/>
<circle cx="427.7" cy="75.3" r="2" fill="#000000"/>
<circle cx="431.4" cy="73.9" r="2" fill="#000000"/>
<circle cx="435.1" cy="75.2" r="2" fill="#000000"/>
<circle cx="438.8" cy="71.5" r="2" fill="#000000"/>
<circle cx="442.6" cy="74.0" r="2" fill="#000000"/>
<circle cx="446.3" cy="72.5" r="2" fill="#000000"/>
<circle cx="450.0" cy="74.6" r="2" fill="#000000"/>
<circle cx="453.7" cy="75.0" r="2" fill="#000000"/>
<circle cx="457.4" cy="73.9" r="2" fill="#000000"/>
<circle cx="461.1" cy="65.9" r="2" fill="#000000"/>
<circle cx="464.8" cy="74.7" r="2" fill="#000000"/>
<circle cx="468.5" cy="74.8" r="2" fill="#000000"/>
<circle cx="472.2" cy="76.3" r="2" fill="#000000"/>
<circle cx="475.9" cy="72.4" r="2" fill="#000000"/>
<circle cx="479.6" cy="73.4" r="2" fill="#000000"/>
<circle cx="483.4" cy="68.4" r="2" fill="#000000"/>
<circle cx="487.1" cy="75.0" r="2" fill="#000000"/>
<circle cx="490.8" cy="77.3" r="2" fill="#000000"/>
<circle cx="494.5" cy="78.6" r="2" fill="#000000"/>
<circle cx="498.2" cy="78.6" r="2" fill="#000000"/>
<circle cx="501.9" cy="78.7" r="2" fill="#000000"/>
<circle cx="505.6" cy="78.0" r="2" fill="#000000"/>
<circle cx="509.3" cy="73.6" r="2" fill="#000000"/>
<circle cx="513.0" cy="75.0" r="2" fill="#000000"/>
<circle cx="516.7" cy="82.4" r="2" fill="#000000"/>
<circle cx="520.4" cy="74.8" r="2" fill="#000000"/>
<circle cx="524.2" cy="83.9" r="2" fill="#000000"/>
<circle cx="527.9" cy="88.6" r="2" fill="#000000"/>
<circle cx="531.6" cy="86.9" r="2" fill="#000000"/>
<circle cx="535.3" cy="85.1" r="2" fill="#000000"/>
<circle cx="539.0" cy="86.3" r="2" fill="#000000"/>
<circle cx="542.7" cy="68.3" r="2" fill="#000000"/>
<circle cx="546.4" cy="85.1" r="2" fill="#000000"/>
<circle cx="550.1" cy="89.7" r="2" fill="#000000"/>
<circle cx="553.8" cy="86.9" r="2" fill="#000000"/>
<circle cx="557.5" cy="84.7" r="2" fill="#000000"/>
<circle cx="561.2" cy="87.0" r="2" fill="#000000"/>
<circle cx="564.9" cy="84.3" r="2" fill="#000000"/>
<circle cx="568.7" cy="84.6" r="2" fill="#000000"/>
<circle cx="572.4" cy="78.0" r="2" fill="#000000"/>
<circle cx="576.1" cy="85.6" r="2" fill="#000000"/>
<circle cx="579.8" cy="87.4" r="2" fill="#000000"/>
<circle cx="583.5" cy="86.0" r="2" fill="#000000"/>
<circle cx="587.2" cy="85.1" r="2" fill="#000000"/>
<circle cx="590.9" cy="88.6" r="2" fill="#000000"/>
<circle cx="594.6" cy="86.1" r="2" fill="#000000"/>
<circle cx="598.3" cy="80.4" r="2" fill="#000000"/>
<circle cx="602.0" cy="83.7" r="2" fill="#000000"/>
<circle cx="605.7" cy="79.4" r="2" fill="#000000"/>
<circle cx="609.5" cy="87.1" r="2" fill="#000000"/>
<circle cx="613.2" cy="84.4" r="2" fill="#000000"/>
<circle cx="616.9" cy="91.8" r="2" fill="#000000"/>
<circle cx="620.6" cy="53.7" r="2" fill="#000000"/>
<circle cx="624.3" cy="31.7" r="2" fill="#000000"/>
<circle cx="628.0" cy="252.3" r="2" fill="#000000"/>
</svg>

Oft sage ich "Alles was ich über Familie weiss habe ich aus Modern Family". Viele Probleme kennt man selber und kann sie so doch mit sehr viel Humor von aussen betrachten. Mit das Beste was ich die letzten Jahre gesehen habe.

## Simpsons

```python
ratings('The Simpsons')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="The Simpsons">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">-0.8</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">2.1</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">5.0</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.9</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">10.8</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">589</text>
<polyline points="42.0,76.8 43.0,83.4 44.0,87.3 45.0,80.0 46.0,82.4 47.0,79.4 48.0,83.4 49.0,85.6 50.0,84.1 51.0,82.0 52.0,78.3 53.0,77.1 54.0,85.5 55.0,77.3 56.0,73.8 56.9,75.9 57.9,75.5 58.9,82.9 59.9,76.1 60.9,78.3 61.9,67.7 62.9,75.9 63.9,77.3 64.9,73.1 65.9,74.7 66.9,78.3 67.9,83.7 68.9,71.9 69.9,79.2 70.9,82.3 71.9,73.7 72.9,71.1 73.9,77.3 74.9,80.0 75.9,78.9 76.9,69.2 77.9,77.0 78.9,73.3 79.9,71.3 80.9,71.2 81.9,83.7 82.9,72.4 83.9,81.1 84.9,73.6 85.9,65.3 86.8,69.7 87.8,76.1 88.8,71.7 89.8,75.1 90.8,72.8 91.8,74.6 92.8,71.2 93.8,72.3 94.8,78.6 95.8,76.9 96.8,76.1 97.8,82.7 98.8,79.5 99.8,68.3 100.8,72.1 101.8,78.5 102.8,66.1 103.8,76.3 104.8,71.4 105.8,73.0 106.8,74.5 107.8,75.3 108.8,62.9 109.8,69.3 110.8,71.5 111.8,65.1 112.8,80.0 113.8,75.4 114.8,76.2 115.7,77.8 116.7,69.2 117.7,90.8 118.7,80.4 119.7,74.5 120.7,79.5 121.7,84.2 122.7,72.8 123.7,65.3 124.7,72.8 125.7,69.5 126.7,71.2 127.7,71.2 128.7,76.4 129.7,69.2 130.7,68.9 131.7,74.3 132.7,74.0 133.7,73.7 134.7,75.2 135.7,74.1 136.7,68.9 137.7,71.1 138.7,72.8 139.7,68.6 140.7,67.5 141.7,66.8 142.7,82.3 143.7,65.1 144.6,65.5 145.6,72.4 146.6,95.3 147.6,67.2 148.6,71.5 149.6,64.5 150.6,72.3 151.6,66.8 152.6,59.5 153.6,67.9 154.6,74.0 155.6,59.1 156.6,66.7 157.6,68.4 158.6,63.5 159.6,69.2 160.6,72.0 161.6,70.3 162.6,72.5 163.6,72.1 164.6,77.8 165.6,74.8 166.6,70.1 167.6,65.1 168.6,62.9 169.6,61.8 170.6,72.2 171.6,71.6 172.6,65.2 173.6,65.8 174.5,65.5 175.5,62.0 176.5,71.1 177.5,74.0 178.5,83.0 179.5,64.1 180.5,69.6 181.5,72.3 182.5,70.4 183.5,74.1 184.5,71.3 185.5,69.6 186.5,72.4 187.5,71.7 188.5,68.6 189.5,71.8 190.5,60.1 191.5,73.4 192.5,69.1 193.5,65.3 194.5,74.5 195.5,64.1 196.5,69.8 197.5,84.3 198.5,75.1 199.5,73.4 200.5,77.9 201.5,69.1 202.5,70.0 203.4,64.6 204.4,80.7 205.4,70.0 206.4,84.2 207.4,76.2 208.4,69.5 209.4,72.0 210.4,79.1 211.4,64.3 212.4,77.4 213.4,76.2 214.4,74.0 215.4,73.1 216.4,65.9 217.4,94.5 218.4,75.0 219.4,64.7 220.4,82.1 221.4,70.5 222.4,74.6 223.4,73.8 224.4,76.7 225.4,81.3 226.4,70.6 227.4,74.2 228.4,76.6 229.4,124.7 230.4,83.6 231.4,69.2 232.4,70.2 233.3,80.0 234.3,81.4 235.3,71.1 236.3,78.3 237.3,75.4 238.3,73.7 239.3,76.6 240.3,76.4 241.3,72.4 242.3,71.7 243.3,77.0 244.3,79.7 245.3,74.7 246.3,76.2 247.3,75.1 248.3,76.4 249.3,80.6 250.3,74.5 251.3,78.0 252.3,69.7 253.3,75.4 254.3,75.8 255.3,88.8 256.3,75.1 257.3,79.7 258.3,75.6 259.3,75.0 260.3,73.0 261.3,77.4 262.2,76.6 263.2,82.1 264.2,78.0 265.2,80.6 266.2,72.4 267.2,83.1 268.2,75.1 269.2,77.0 270.2,73.7 271.2,71.4 272.2,75.0 273.2,75.8 274.2,78.3 275.2,85.5 276.2,79.3 277.2,76.2 278.2,79.6 279.2,87.6 280.2,78.0 281.2,77.1 282.2,76.2 283.2,76.5 284.2,78.5 285.2,83.1 286.2,81.7 287.2,75.8 288.2,72.4 289.2,80.8 290.2,76.7 291.1,79.2 292.1,79.4 293.1,83.4 294.1,74.1 295.1,74.3 296.1,72.1 297.1,69.2 298.1,84.6 299.1,75.8 300.1,78.9 301.1,85.5 302.1,80.8 303.1,74.7 304.1,81.6 305.1,82.0 306.1,61.7 307.1,84.4 308.1,80.0 309.1,85.0 310.1,74.5 311.1,82.0 312.1,79.0 313.1,81.2 314.1,79.1 315.1,77.6 316.1,80.0 317.1,82.5 318.1,77.0 319.1,79.7 320.1,79.1 321.0,78.8 322.0,82.1 323.0,81.3 324.0,84.1 325.0,72.0 326.0,97.6 327.0,72.1 328.0,78.9 329.0,78.0 330.0,82.4 331.0,72.3 332.0,74.9 333.0,68.3 334.0,80.7 335.0,71.3 336.0,81.2 337.0,72.7 338.0,78.0 339.0,75.0 340.0,77.3 341.0,74.5 342.0,71.5 343.0,78.2 344.0,76.3 345.0,75.8 346.0,74.9 347.0,77.7 348.0,71.5 349.0,75.3 349.9,80.5 350.9,81.5 351.9,80.7 352.9,77.7 353.9,75.3 354.9,74.5 355.9,82.5 356.9,73.2 357.9,79.6 358.9,87.0 359.9,78.7 360.9,77.4 361.9,70.7 362.9,78.0 363.9,71.8 364.9,70.0 365.9,76.9 366.9,83.8 367.9,79.1 368.9,79.5 369.9,76.0 370.9,74.9 371.9,75.0 372.9,72.7 373.9,76.3 374.9,74.8 375.9,78.7 376.9,79.3 377.9,72.6 378.9,76.0 379.8,75.6 380.8,73.9 381.8,77.3 382.8,83.3 383.8,82.1 384.8,72.6 385.8,74.1 386.8,79.6 387.8,85.3 388.8,83.2 389.8,76.7 390.8,77.5 391.8,75.3 392.8,76.6 393.8,79.3 394.8,74.7 395.8,74.2 396.8,79.1 397.8,75.8 398.8,80.1 399.8,76.8 400.8,70.2 401.8,77.3 402.8,75.3 403.8,81.3 404.8,79.0 405.8,78.4 406.8,74.7 407.8,76.9 408.7,70.8 409.7,74.1 410.7,73.0 411.7,79.8 412.7,79.1 413.7,78.6 414.7,81.2 415.7,78.1 416.7,76.2 417.7,86.5 418.7,73.8 419.7,82.4 420.7,78.0 421.7,80.8 422.7,80.8 423.7,78.8 424.7,82.4 425.7,82.0 426.7,85.6 427.7,78.3 428.7,82.6 429.7,89.4 430.7,77.0 431.7,88.6 432.7,83.1 433.7,77.1 434.7,70.0 435.7,86.3 436.7,84.0 437.6,80.6 438.6,70.8 439.6,83.9 440.6,81.4 441.6,82.9 442.6,77.8 443.6,86.1 444.6,78.3 445.6,82.8 446.6,82.6 447.6,79.5 448.6,74.4 449.6,83.0 450.6,73.4 451.6,87.7 452.6,83.6 453.6,86.0 454.6,83.1 455.6,87.8 456.6,82.9 457.6,89.7 458.6,85.1 459.6,83.3 460.6,77.8 461.6,81.9 462.6,84.4 463.6,78.8 464.6,78.0 465.6,76.9 466.6,74.3 467.5,76.8 468.5,80.6 469.5,80.3 470.5,80.4 471.5,81.6 472.5,72.0 473.5,81.4 474.5,78.5 475.5,73.6 476.5,76.6 477.5,79.4 478.5,85.9 479.5,80.2 480.5,79.1 481.5,80.8 482.5,81.0 483.5,77.2 484.5,81.1 485.5,79.5 486.5,86.3 487.5,82.0 488.5,76.8 489.5,79.9 490.5,84.7 491.5,79.5 492.5,80.6 493.5,75.5 494.5,73.3 495.5,77.8 496.4,80.4 497.4,85.1 498.4,83.2 499.4,80.4 500.4,77.3 501.4,78.9 502.4,77.6 503.4,80.7 504.4,88.4 505.4,76.1 506.4,80.5 507.4,80.4 508.4,78.9 509.4,86.8 510.4,86.5 511.4,81.5 512.4,79.4 513.4,87.9 514.4,83.0 515.4,82.0 516.4,85.1 517.4,82.3 518.4,87.4 519.4,94.3 520.4,85.1 521.4,75.8 522.4,79.2 523.4,80.1 524.4,78.4 525.4,77.2 526.3,75.5 527.3,77.0 528.3,76.5 529.3,76.3 530.3,77.6 531.3,72.6 532.3,77.9 533.3,88.8 534.3,62.6 535.3,89.4 536.3,81.5 537.3,94.4 538.3,81.8 539.3,75.9 540.3,70.7 541.3,73.2 542.3,78.9 543.3,73.1 544.3,70.6 545.3,76.9 546.3,74.8 547.3,87.8 548.3,84.9 549.3,75.8 550.3,80.7 551.3,81.0 552.3,87.8 553.3,84.6 554.3,77.6 555.2,79.4 556.2,81.3 557.2,78.2 558.2,84.2 559.2,87.8 560.2,81.0 561.2,87.2 562.2,76.9 563.2,76.9 564.2,79.7 565.2,80.0 566.2,80.9 567.2,80.8 568.2,77.4 569.2,76.1 570.2,79.2 571.2,84.7 572.2,83.8 573.2,80.4 574.2,79.4 575.2,84.4 576.2,84.3 577.2,86.8 578.2,71.8 579.2,77.6 580.2,76.2 581.2,83.4 582.2,80.1 583.2,82.6 584.1,81.5 585.1,79.4 586.1,81.7 587.1,76.2 588.1,84.0 589.1,71.8 590.1,82.0 591.1,79.2 592.1,94.9 593.1,86.3 594.1,84.1 595.1,80.1 596.1,85.2 597.1,73.4 598.1,80.0 599.1,86.1 600.1,86.3 601.1,91.4 602.1,87.9 603.1,93.4 604.1,96.2 605.1,95.0 606.1,95.6 607.1,94.7 608.1,91.1 609.1,91.1 610.1,94.2 611.1,95.2 612.1,95.8 613.1,90.8 614.0,95.6 615.0,90.4 616.0,90.7 617.0,87.6 618.0,96.1 619.0,88.6 620.0,96.9 621.0,91.6 622.0,80.8 623.0,87.1 624.0,90.9 625.0,91.4 626.0,81.3 627.0,31.7 628.0,252.3" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="76.8" r="2" fill="#000000"/>
<circle cx="43.0" cy="83.4" r="2" fill="#000000"/>
<circle cx="44.0" cy="87.3" r="2" fill="#000000"/>
<circle cx="45.0" cy="80.0" r="2" fill="#000000"/>
<circle cx="46.0" cy="82.4" r="2" fill="#000000"/>
<circle cx="47.0" cy="79.4" r="2" fill="#000000"/>
<circle cx="48.0" cy="83.4" r="2" fill="#000000"/>
<circle cx="49.0" cy="85.6" r="2" fill="#000000"/>
<circle cx="50.0" cy="84.1" r="2" fill="#000000"/>
<circle cx="51.0" cy="82.0" r="2" fill="#000000"/>
<circle cx="52.0" cy="78.3" r="2" fill="#000000"/>
<circle cx="53.0" cy="77.1" r="2" fill="#000000"/>
<circle cx="54.0" cy="85.5" r="2" fill="#000000"/>
<circle cx="55.0" cy="77.3" r="2" fill="#000000"/>
<circle cx="56.0" cy="73.8" r="2" fill="#000000"/>
<circle cx="56.9" cy="75.9" r="2" fill="#000000"/>
<circle cx="57.9" cy="75.5" r="2" fill="#000000"/>
<circle cx="58.9" cy="82.9" r="2" fill="#000000"/>
<circle cx="59.9" cy="76.1" r="2" fill="#000000"/>
<circle cx="60.9" cy="78.3" r="2" fill="#000000"/>
<circle cx="61.9" cy="67.7" r="2" fill="#000000"/>
<circle cx="62.9" cy="75.9" r="2" fill="#000000"/>
<circle cx="63.9" cy="77.3" r="2" fill="#000000"/>
<circle cx="64.9" cy="73.1" r="2" fill="#000000"/>
<circle cx="65.9" cy="74.7" r="2" fill="#000000"/>
<circle cx="66.9" cy="78.3" r="2" fill="#000000"/>
<circle cx="67.9" cy="83.7" r="2" fill="#000000"/>
<circle cx="68.9" cy="71.9" r="2" fill="#000000"/>
<circle cx="69.9" cy="79.2" r="2" fill="#000000"/>
<circle cx="70.9" cy="82.3" r="2" fill="#000000"/>
<circle cx="71.9" cy="73.7" r="2" fill="#000000"/>
<circle cx="72.9" cy="71.1" r="2" fill="#000000"/>
<circle cx="73.9" cy="77.3" r="2" fill="#000000"/>
<circle cx="74.9" cy="80.0" r="2" fill="#000000"/>
<circle cx="75.9" cy="78.9" r="2" fill="#000000"/>
<circle cx="76.9" cy="69.2" r="2" fill="#000000"/>
<circle cx="77.9" cy="77.0" r="2" fill="#000000"/>
<circle cx="78.9" cy="73.3" r="2" fill="#000000"/>
<circle cx="79.9" cy="71.3" r="2" fill="#000000"/>
<circle cx="80.9" cy="71.2" r="2" fill="#000000"/>
<circle cx="81.9" cy="83.7" r="2" fill="#000000"/>
<circle cx="82.9" cy="72.4" r="2" fill="#000000"/>
<circle cx="83.9" cy="81.1" r="2" fill="#000000"/>
<circle cx="84.9" cy="73.6" r="2" fill="#000000"/>
<circle cx="85.9" cy="65.3" r="2" fill="#000000"/>
<circle cx="86.8" cy="69.7" r="2" fill="#000000"/>
<circle cx="87.8" cy="76.1" r="2" fill="#000000"/>
<circle cx="88.8" cy="71.7" r="2" fill="#000000"/>
<circle cx="89.8" cy="75.1" r="2" fill="#000000"/>
<circle cx="90.8" cy="72.8" r="2" fill="#000000"/>
<circle cx="91.8" cy="74.6" r="2" fill="#000000"/>
<circle cx="92.8" cy="71.2" r="2" fill="#000000"/>
<circle cx="93.8" cy="72.3" r="2" fill="#000000"/>
<circle cx="94.8" cy="78.6" r="2" fill="#000000"/>
<circle cx="95.8" cy="76.9" r="2" fill="#000000"/>
<circle cx="96.8" cy="76.1" r="2" fill="#000000"/>
<circle cx="97.8" cy="82.7" r="2" fill="#000000"/>
<circle cx="98.8" cy="79.5" r="2" fill="#000000"/>
<circle cx="99.8" cy="68.3" r="2" fill="#000000"/>
<circle cx="100.8" cy="72.1" r="2" fill="#000000"/>
<circle cx="101.8" cy="78.5" r="2" fill="#000000"/>
<circle cx="102.8" cy="66.1" r="2" fill="#000000"/>
<circle cx="103.8" cy="76.3" r="2" fill="#000000"/>
<circle cx="104.8" cy="71.4" r="2" fill="#000000"/>
<circle cx="105.8" cy="73.0" r="2" fill="#000000"/>
<circle cx="106.8" cy="74.5" r="2" fill="#000000"/>
<circle cx="107.8" cy="75.3" r="2" fill="#000000"/>
<circle cx="108.8" cy="62.9" r="2" fill="#000000"/>
<circle cx="109.8" cy="69.3" r="2" fill="#000000"/>
<circle cx="110.8" cy="71.5" r="2" fill="#000000"/>
<circle cx="111.8" cy="65.1" r="2" fill="#000000"/>
<circle cx="112.8" cy="80.0" r="2" fill="#000000"/>
<circle cx="113.8" cy="75.4" r="2" fill="#000000"/>
<circle cx="114.8" cy="76.2" r="2" fill="#000000"/>
<circle cx="115.7" cy="77.8" r="2" fill="#000000"/>
<circle cx="116.7" cy="69.2" r="2" fill="#000000"/>
<circle cx="117.7" cy="90.8" r="2" fill="#000000"/>
<circle cx="118.7" cy="80.4" r="2" fill="#000000"/>
<circle cx="119.7" cy="74.5" r="2" fill="#000000"/>
<circle cx="120.7" cy="79.5" r="2" fill="#000000"/>
<circle cx="121.7" cy="84.2" r="2" fill="#000000"/>
<circle cx="122.7" cy="72.8" r="2" fill="#000000"/>
<circle cx="123.7" cy="65.3" r="2" fill="#000000"/>
<circle cx="124.7" cy="72.8" r="2" fill="#000000"/>
<circle cx="125.7" cy="69.5" r="2" fill="#000000"/>
<circle cx="126.7" cy="71.2" r="2" fill="#000000"/>
<circle cx="127.7" cy="71.2" r="2" fill="#000000"/>
<circle cx="128.7" cy="76.4" r="2" fill="#000000"/>
<circle cx="129.7" cy="69.2" r="2" fill="#000000"/>
<circle cx="130.7" cy="68.9" r="2" fill="#000000"/>
<circle cx="131.7" cy="74.3" r="2" fill="#000000"/>
<circle cx="132.7" cy="74.0" r="2" fill="#000000"/>
<circle cx="133.7" cy="73.7" r="2" fill="#000000"/>
<circle cx="134.7" cy="75.2" r="2" fill="#000000"/>
<circle cx="135.7" cy="74.1" r="2" fill="#000000"/>
<circle cx="136.7" cy="68.9" r="2" fill="#000000"/>
<circle cx="137.7" cy="71.1" r="2" fill="#000000"/>
<circle cx="138.7" cy="72.8" r="2" fill="#000000"/>
<circle cx="139.7" cy="68.6" r="2" fill="#000000"/>
<circle cx="140.7" cy="67.5" r="2" fill="#000000"/>
<circle cx="141.7" cy="66.8" r="2" fill="#000000"/>
<circle cx="142.7" cy="82.3" r="2" fill="#000000"/>
<circle cx="143.7" cy="65.1" r="2" fill="#000000"/>
<circle cx="144.6" cy="65.5" r="2" fill="#000000"/>
<circle cx="145.6" cy="72.4" r="2" fill="#000000"/>
<circle cx="146.6" cy="95.3" r="2" fill="#000000"/>
<circle cx="147.6" cy="67.2" r="2" fill="#000000"/>
<circle cx="148.6" cy="71.5" r="2" fill="#000000"/>
<circle cx="149.6" cy="64.5" r="2" fill="#000000"/>
<circle cx="150.6" cy="72.3" r="2" fill="#000000"/>
<circle cx="151.6" cy="66.8" r="2" fill="#000000"/>
<circle cx="152.6" cy="59.5" r="2" fill="#000000"/>
<circle cx="153.6" cy="67.9" r="2" fill="#000000"/>
<circle cx="154.6" cy="74.0" r="2" fill="#000000"/>
<circle cx="155.6" cy="59.1" r="2" fill="#000000"/>
<circle cx="156.6" cy="66.7" r="2" fill="#000000"/>
<circle cx="157.6" cy="68.4" r="2" fill="#000000"/>
<circle cx="158.6" cy="63.5" r="2" fill="#000000"/>
<circle cx="159.6" cy="69.2" r="2" fill="#000000"/>
<circle cx="160.6" cy="72.0" r="2" fill="#000000"/>
<circle cx="161.6" cy="70.3" r="2" fill="#000000"/>
<circle cx="162.6" cy="72.5" r="2" fill="#000000"/>
<circle cx="163.6" cy="72.1" r="2" fill="#000000"/>
<circle cx="164.6" cy="77.8" r="2" fill="#000000"/>
<circle cx="165.6" cy="74.8" r="2" fill="#000000"/>
<circle cx="166.6" cy="70.1" r="2" fill="#000000"/>
<circle cx="167.6" cy="65.1" r="2" fill="#000000"/>
<circle cx="168.6" cy="62.9" r="2" fill="#000000"/>
<circle cx="169.6" cy="61.8" r="2" fill="#000000"/>
<circle cx="170.6" cy="72.2" r="2" fill="#000000"/>
<circle cx="171.6" cy="71.6" r="2" fill="#000000"/>
<circle cx="172.6" cy="65.2" r="2" fill="#000000"/>
<circle cx="173.6" cy="65.8" r="2" fill="#000000"/>
<circle cx="174.5" cy="65.5" r="2" fill="#000000"/>
<circle cx="175.5" cy="62.0" r="2" fill="#000000"/>
<circle cx="176.5" cy="71.1" r="2" fill="#000000"/>
<circle cx="177.5" cy="74.0" r="2" fill="#000000"/>
<circle cx="178.5" cy="83.0" r="2" fill="#000000"/>
<circle cx="179.5" cy="64.1" r="2" fill="#000000"/>
<circle cx="180.5" cy="69.6" r="2" fill="#000000"/>
<circle cx="181.5" cy="72.3" r="2" fill="#000000"/>
<circle cx="182.5" cy="70.4" r="2" fill="#000000"/>
<circle cx="183.5" cy="74.1" r="2" fill="#000000"/>
<circle cx="184.5" cy="71.3" r="2" fill="#000000"/>
<circle cx="185.5" cy="69.6" r="2" fill="#000000"/>
<circle cx="186.5" cy="72.4" r="2" fill="#000000"/>
<circle cx="187.5" cy="71.7" r="2" fill="#000000"/>
<circle cx="188.5" cy="68.6" r="2" fill="#000000"/>
<circle cx="189.5" cy="71.8" r="2" fill="#000000"/>
<circle cx="190.5" cy="60.1" r="2" fill="#000000"/>
<circle cx="191.5" cy="73.4" r="2" fill="#000000"/>
<circle cx="192.5" cy="69.1" r="2" fill="#000000"/>
<circle cx="193.5" cy="65.3" r="2" fill="#000000"/>
<circle cx="194.5" cy="74.5" r="2" fill="#000000"/>
<circle cx="195.5" cy="64.1" r="2" fill="#000000"/>
<circle cx="196.5" cy="69.8" r="2" fill="#000000"/>
<circle cx="197.5" cy="84.3" r="2" fill="#000000"/>
<circle cx="198.5" cy="75.1" r="2" fill="#000000"/>
<circle cx="199.5" cy="73.4" r="2" fill="#000000"/>
<circle cx="200.5" cy="77.9" r="2" fill="#000000"/>
<circle cx="201.5" cy="69.1" r="2" fill="#000000"/>
<circle cx="202.5" cy="70.0" r="2" fill="#000000"/>
<circle cx="203.4" cy="64.6" r="2" fill="#000000"/>
<circle cx="204.4" cy="80.7" r="2" fill="#000000"/>
<circle cx="205.4" cy="70.0" r="2" fill="#000000"/>
<circle cx="206.4" cy="84.2" r="2" fill="#000000"/>
<circle cx="207.4" cy="76.2" r="2" fill="#000000"/>
<circle cx="208.4" cy="69.5" r="2" fill="#000000"/>
<circle cx="209.4" cy="72.0" r="2" fill="#000000"/>
<circle cx="210.4" cy="79.1" r="2" fill="#000000"/>
<circle cx="211.4" cy="64.3" r="2" fill="#000000"/>
<circle cx="212.4" cy="77.4" r="2" fill="#000000"/>
<circle cx="213.4" cy="76.2" r="2" fill="#000000"/>
<circle cx="214.4" cy="74.0" r="2" fill="#000000"/>
<circle cx="215.4" cy="73.1" r="2" fill="#000000"/>
<circle cx="216.4" cy="65.9" r="2" fill="#000000"/>
<circle cx="217.4" cy="94.5" r="2" fill="#000000"/>
<circle cx="218.4" cy="75.0" r="2" fill="#000000"/>
<circle cx="219.4" cy="64.7" r="2" fill="#000000"/>
<circle cx="220.4" cy="82.1" r="2" fill="#000000"/>
<circle cx="221.4" cy="70.5" r="2" fill="#000000"/>
<circle cx="222.4" cy="74.6" r="2" fill="#000000"/>
<circle cx="223.4" cy="73.8" r="2" fill="#000000"/>
<circle cx="224.4" cy="76.7" r="2" fill="#000000"/>
<circle cx="225.4" cy="81.3" r="2" fill="#000000"/>
<circle cx="226.4" cy="70.6" r="2" fill="#000000"/>
<circle cx="227.4" cy="74.2" r="2" fill="#000000"/>
<circle cx="228.4" cy="76.6" r="2" fill="#000000"/>
<circle cx="229.4" cy="124.7" r="2" fill="#000000"/>
<circle cx="230.4" cy="83.6" r="2" fill="#000000"/>
<circle cx="231.4" cy="69.2" r="2" fill="#000000"/>
<circle cx="232.4" cy="70.2" r="2" fill="#000000"/>
<circle cx="233.3" cy="80.0" r="2" fill="#000000"/>
<circle cx="234.3" cy="81.4" r="2" fill="#000000"/>
<circle cx="235.3" cy="71.1" r="2" fill="#000000"/>
<circle cx="236.3" cy="78.3" r="2" fill="#000000"/>
<circle cx="237.3" cy="75.4" r="2" fill="#000000"/>
<circle cx="238.3" cy="73.7" r="2" fill="#000000"/>
<circle cx="239.3" cy="76.6" r="2" fill="#000000"/>
<circle cx="240.3" cy="76.4" r="2" fill="#000000"/>
<circle cx="241.3" cy="72.4" r="2" fill="#000000"/>
<circle cx="242.3" cy="71.7" r="2" fill="#000000"/>
<circle cx="243.3" cy="77.0" r="2" fill="#000000"/>
<circle cx="244.3" cy="79.7" r="2" fill="#000000"/>
<circle cx="245.3" cy="74.7" r="2" fill="#000000"/>
<circle cx="246.3" cy="76.2" r="2" fill="#000000"/>
<circle cx="247.3" cy="75.1" r="2" fill="#000000"/>
<circle cx="248.3" cy="76.4" r="2" fill="#000000"/>
<circle cx="249.3" cy="80.6" r="2" fill="#000000"/>
<circle cx="250.3" cy="74.5" r="2" fill="#000000"/>
<circle cx="251.3" cy="78.0" r="2" fill="#000000"/>
<circle cx="252.3" cy="69.7" r="2" fill="#000000"/>
<circle cx="253.3" cy="75.4" r="2" fill="#000000"/>
<circle cx="254.3" cy="75.8" r="2" fill="#000000"/>
<circle cx="255.3" cy="88.8" r="2" fill="#000000"/>
<circle cx="256.3" cy="75.1" r="2" fill="#000000"/>
<circle cx="257.3" cy="79.7" r="2" fill="#000000"/>
<circle cx="258.3" cy="75.6" r="2" fill="#000000"/>
<circle cx="259.3" cy="75.0" r="2" fill="#000000"/>
<circle cx="260.3" cy="73.0" r="2" fill="#000000"/>
<circle cx="261.3" cy="77.4" r="2" fill="#000000"/>
<circle cx="262.2" cy="76.6" r="2" fill="#000000"/>
<circle cx="263.2" cy="82.1" r="2" fill="#000000"/>
<circle cx="264.2" cy="78.0" r="2" fill="#000000"/>
<circle cx="265.2" cy="80.6" r="2" fill="#000000"/>
<circle cx="266.2" cy="72.4" r="2" fill="#000000"/>
<circle cx="267.2" cy="83.1" r="2" fill="#000000"/>
<circle cx="268.2" cy="75.1" r="2" fill="#000000"/>
<circle cx="269.2" cy="77.0" r="2" fill="#000000"/>
<circle cx="270.2" cy="73.7" r="2" fill="#000000"/>
<circle cx="271.2" cy="71.4" r="2" fill="#000000"/>
<circle cx="272.2" cy="75.0" r="2" fill="#000000"/>
<circle cx="273.2" cy="75.8" r="2" fill="#000000"/>
<circle cx="274.2" cy="78.3" r="2" fill="#000000"/>
<circle cx="275.2" cy="85.5" r="2" fill="#000000"/>
<circle cx="276.2" cy="79.3" r="2" fill="#000000"/>
<circle cx="277.2" cy="76.2" r="2" fill="#000000"/>
<circle cx="278.2" cy="79.6" r="2" fill="#000000"/>
<circle cx="279.2" cy="87.6" r="2" fill="#000000"/>
<circle cx="280.2" cy="78.0" r="2" fill="#000000"/>
<circle cx="281.2" cy="77.1" r="2" fill="#000000"/>
<circle cx="282.2" cy="76.2" r="2" fill="#000000"/>
<circle cx="283.2" cy="76.5" r="2" fill="#000000"/>
<circle cx="284.2" cy="78.5" r="2" fill="#000000"/>
<circle cx="285.2" cy="83.1" r="2" fill="#000000"/>
<circle cx="286.2" cy="81.7" r="2" fill="#000000"/>
<circle cx="287.2" cy="75.8" r="2" fill="#000000"/>
<circle cx="288.2" cy="72.4" r="2" fill="#000000"/>
<circle cx="289.2" cy="80.8" r="2" fill="#000000"/>
<circle cx="290.2" cy="76.7" r="2" fill="#000000"/>
<circle cx="291.1" cy="79.2" r="2" fill="#000000"/>
<circle cx="292.1" cy="79.4" r="2" fill="#000000"/>
<circle cx="293.1" cy="83.4" r="2" fill="#000000"/>
<circle cx="294.1" cy="74.1" r="2" fill="#000000"/>
<circle cx="295.1" cy="74.3" r="2" fill="#000000"/>
<circle cx="296.1" cy="72.1" r="2" fill="#000000"/>
<circle cx="297.1" cy="69.2" r="2" fill="#000000"/>
<circle cx="298.1" cy="84.6" r="2" fill="#000000"/>
<circle cx="299.1" cy="75.8" r="2" fill="#000000"/>
<circle cx="300.1" cy="78.9" r="2" fill="#000000"/>
<circle cx="301.1" cy="85.5" r="2" fill="#000000"/>
<circle cx="302.1" cy="80.8" r="2" fill="#000000"/>
<circle cx="303.1" cy="74.7" r="2" fill="#000000"/>
<circle cx="304.1" cy="81.6" r="2" fill="#000000"/>
<circle cx="305.1" cy="82.0" r="2" fill="#000000"/>
<circle cx="306.1" cy="61.7" r="2" fill="#000000"/>
<circle cx="307.1" cy="84.4" r="2" fill="#000000"/>
<circle cx="308.1" cy="80.0" r="2" fill="#000000"/>
<circle cx="309.1" cy="85.0" r="2" fill="#000000"/>
<circle cx="310.1" cy="74.5" r="2" fill="#000000"/>
<circle cx="311.1" cy="82.0" r="2" fill="#000000"/>
<circle cx="312.1" cy="79.0" r="2" fill="#000000"/>
<circle cx="313.1" cy="81.2" r="2" fill="#000000"/>
<circle cx="314.1" cy="79.1" r="2" fill="#000000"/>
<circle cx="315.1" cy="77.6" r="2" fill="#000000"/>
<circle cx="316.1" cy="80.0" r="2" fill="#000000"/>
<circle cx="317.1" cy="82.5" r="2" fill="#000000"/>
<circle cx="318.1" cy="77.0" r="2" fill="#000000"/>
<circle cx="319.1" cy="79.7" r="2" fill="#000000"/>
<circle cx="320.1" cy="79.1" r="2" fill="#000000"/>
<circle cx="321.0" cy="78.8" r="2" fill="#000000"/>
<circle cx="322.0" cy="82.1" r="2" fill="#000000"/>
<circle cx="323.0" cy="81.3" r="2" fill="#000000"/>
<circle cx="324.0" cy="84.1" r="2" fill="#000000"/>
<circle cx="325.0" cy="72.0" r="2" fill="#000000"/>
<circle cx="326.0" cy="97.6" r="2" fill="#000000"/>
<circle cx="327.0" cy="72.1" r="2" fill="#000000"/>
<circle cx="328.0" cy="78.9" r="2" fill="#000000"/>
<circle cx="329.0" cy="78.0" r="2" fill="#000000"/>
<circle cx="330.0" cy="82.4" r="2" fill="#000000"/>
<circle cx="331.0" cy="72.3" r="2" fill="#000000"/>
<circle cx="332.0" cy="74.9" r="2" fill="#000000"/>
<circle cx="333.0" cy="68.3" r="2" fill="#000000"/>
<circle cx="334.0" cy="80.7" r="2" fill="#000000"/>
<circle cx="335.0" cy="71.3" r="2" fill="#000000"/>
<circle cx="336.0" cy="81.2" r="2" fill="#000000"/>
<circle cx="337.0" cy="72.7" r="2" fill="#000000"/>
<circle cx="338.0" cy="78.0" r="2" fill="#000000"/>
<circle cx="339.0" cy="75.0" r="2" fill="#000000"/>
<circle cx="340.0" cy="77.3" r="2" fill="#000000"/>
<circle cx="341.0" cy="74.5" r="2" fill="#000000"/>
<circle cx="342.0" cy="71.5" r="2" fill="#000000"/>
<circle cx="343.0" cy="78.2" r="2" fill="#000000"/>
<circle cx="344.0" cy="76.3" r="2" fill="#000000"/>
<circle cx="345.0" cy="75.8" r="2" fill="#000000"/>
<circle cx="346.0" cy="74.9" r="2" fill="#000000"/>
<circle cx="347.0" cy="77.7" r="2" fill="#000000"/>
<circle cx="348.0" cy="71.5" r="2" fill="#000000"/>
<circle cx="349.0" cy="75.3" r="2" fill="#000000"/>
<circle cx="349.9" cy="80.5" r="2" fill="#000000"/>
<circle cx="350.9" cy="81.5" r="2" fill="#000000"/>
<circle cx="351.9" cy="80.7" r="2" fill="#000000"/>
<circle cx="352.9" cy="77.7" r="2" fill="#000000"/>
<circle cx="353.9" cy="75.3" r="2" fill="#000000"/>
<circle cx="354.9" cy="74.5" r="2" fill="#000000"/>
<circle cx="355.9" cy="82.5" r="2" fill="#000000"/>
<circle cx="356.9" cy="73.2" r="2" fill="#000000"/>
<circle cx="357.9" cy="79.6" r="2" fill="#000000"/>
<circle cx="358.9" cy="87.0" r="2" fill="#000000"/>
<circle cx="359.9" cy="78.7" r="2" fill="#000000"/>
<circle cx="360.9" cy="77.4" r="2" fill="#000000"/>
<circle cx="361.9" cy="70.7" r="2" fill="#000000"/>
<circle cx="362.9" cy="78.0" r="2" fill="#000000"/>
<circle cx="363.9" cy="71.8" r="2" fill="#000000"/>
<circle cx="364.9" cy="70.0" r="2" fill="#000000"/>
<circle cx="365.9" cy="76.9" r="2" fill="#000000"/>
<circle cx="366.9" cy="83.8" r="2" fill="#000000"/>
<circle cx="367.9" cy="79.1" r="2" fill="#000000"/>
<circle cx="368.9" cy="79.5" r="2" fill="#000000"/>
<circle cx="369.9" cy="76.0" r="2" fill="#000000"/>
<circle cx="370.9" cy="74.9" r="2" fill="#000000"/>
<circle cx="371.9" cy="75.0" r="2" fill="#000000"/>
<circle cx="372.9" cy="72.7" r="2" fill="#000000"/>
<circle cx="373.9" cy="76.3" r="2" fill="#000000"/>
<circle cx="374.9" cy="74.8" r="2" fill="#000000"/>
<circle cx="375.9" cy="78.7" r="2" fill="#000000"/>
<circle cx="376.9" cy="79.3" r="2" fill="#000000"/>
<circle cx="377.9" cy="72.6" r="2" fill="#000000"/>
<circle cx="378.9" cy="76.0" r="2" fill="#000000"/>
<circle cx="379.8" cy="75.6" r="2" fill="#000000"/>
<circle cx="380.8" cy="73.9" r="2" fill="#000000"/>
<circle cx="381.8" cy="77.3" r="2" fill="#000000"/>
<circle cx="382.8" cy="83.3" r="2" fill="#000000"/>
<circle cx="383.8" cy="82.1" r="2" fill="#000000"/>
<circle cx="384.8" cy="72.6" r="2" fill="#000000"/>
<circle cx="385.8" cy="74.1" r="2" fill="#000000"/>
<circle cx="386.8" cy="79.6" r="2" fill="#000000"/>
<circle cx="387.8" cy="85.3" r="2" fill="#000000"/>
<circle cx="388.8" cy="83.2" r="2" fill="#000000"/>
<circle cx="389.8" cy="76.7" r="2" fill="#000000"/>
<circle cx="390.8" cy="77.5" r="2" fill="#000000"/>
<circle cx="391.8" cy="75.3" r="2" fill="#000000"/>
<circle cx="392.8" cy="76.6" r="2" fill="#000000"/>
<circle cx="393.8" cy="79.3" r="2" fill="#000000"/>
<circle cx="394.8" cy="74.7" r="2" fill="#000000"/>
<circle cx="395.8" cy="74.2" r="2" fill="#000000"/>
<circle cx="396.8" cy="79.1" r="2" fill="#000000"/>
<circle cx="397.8" cy="75.8" r="2" fill="#000000"/>
<circle cx="398.8" cy="80.1" r="2" fill="#000000"/>
<circle cx="399.8" cy="76.8" r="2" fill="#000000"/>
<circle cx="400.8" cy="70.2" r="2" fill="#000000"/>
<circle cx="401.8" cy="77.3" r="2" fill="#000000"/>
<circle cx="402.8" cy="75.3" r="2" fill="#000000"/>
<circle cx="403.8" cy="81.3" r="2" fill="#000000"/>
<circle cx="404.8" cy="79.0" r="2" fill="#000000"/>
<circle cx="405.8" cy="78.4" r="2" fill="#000000"/>
<circle cx="406.8" cy="74.7" r="2" fill="#000000"/>
<circle cx="407.8" cy="76.9" r="2" fill="#000000"/>
<circle cx="408.7" cy="70.8" r="2" fill="#000000"/>
<circle cx="409.7" cy="74.1" r="2" fill="#000000"/>
<circle cx="410.7" cy="73.0" r="2" fill="#000000"/>
<circle cx="411.7" cy="79.8" r="2" fill="#000000"/>
<circle cx="412.7" cy="79.1" r="2" fill="#000000"/>
<circle cx="413.7" cy="78.6" r="2" fill="#000000"/>
<circle cx="414.7" cy="81.2" r="2" fill="#000000"/>
<circle cx="415.7" cy="78.1" r="2" fill="#000000"/>
<circle cx="416.7" cy="76.2" r="2" fill="#000000"/>
<circle cx="417.7" cy="86.5" r="2" fill="#000000"/>
<circle cx="418.7" cy="73.8" r="2" fill="#000000"/>
<circle cx="419.7" cy="82.4" r="2" fill="#000000"/>
<circle cx="420.7" cy="78.0" r="2" fill="#000000"/>
<circle cx="421.7" cy="80.8" r="2" fill="#000000"/>
<circle cx="422.7" cy="80.8" r="2" fill="#000000"/>
<circle cx="423.7" cy="78.8" r="2" fill="#000000"/>
<circle cx="424.7" cy="82.4" r="2" fill="#000000"/>
<circle cx="425.7" cy="82.0" r="2" fill="#000000"/>
<circle cx="426.7" cy="85.6" r="2" fill="#000000"/>
<circle cx="427.7" cy="78.3" r="2" fill="#000000"/>
<circle cx="428.7" cy="82.6" r="2" fill="#000000"/>
<circle cx="429.7" cy="89.4" r="2" fill="#000000"/>
<circle cx="430.7" cy="77.0" r="2" fill="#000000"/>
<circle cx="431.7" cy="88.6" r="2" fill="#000000"/>
<circle cx="432.7" cy="83.1" r="2" fill="#000000"/>
<circle cx="433.7" cy="77.1" r="2" fill="#000000"/>
<circle cx="434.7" cy="70.0" r="2" fill="#000000"/>
<circle cx="435.7" cy="86.3" r="2" fill="#000000"/>
<circle cx="436.7" cy="84.0" r="2" fill="#000000"/>
<circle cx="437.6" cy="80.6" r="2" fill="#000000"/>
<circle cx="438.6" cy="70.8" r="2" fill="#000000"/>
<circle cx="439.6" cy="83.9" r="2" fill="#000000"/>
<circle cx="440.6" cy="81.4" r="2" fill="#000000"/>
<circle cx="441.6" cy="82.9" r="2" fill="#000000"/>
<circle cx="442.6" cy="77.8" r="2" fill="#000000"/>
<circle cx="443.6" cy="86.1" r="2" fill="#000000"/>
<circle cx="444.6" cy="78.3" r="2" fill="#000000"/>
<circle cx="445.6" cy="82.8" r="2" fill="#000000"/>
<circle cx="446.6" cy="82.6" r="2" fill="#000000"/>
<circle cx="447.6" cy="79.5" r="2" fill="#000000"/>
<circle cx="448.6" cy="74.4" r="2" fill="#000000"/>
<circle cx="449.6" cy="83.0" r="2" fill="#000000"/>
<circle cx="450.6" cy="73.4" r="2" fill="#000000"/>
<circle cx="451.6" cy="87.7" r="2" fill="#000000"/>
<circle cx="452.6" cy="83.6" r="2" fill="#000000"/>
<circle cx="453.6" cy="86.0" r="2" fill="#000000"/>
<circle cx="454.6" cy="83.1" r="2" fill="#000000"/>
<circle cx="455.6" cy="87.8" r="2" fill="#000000"/>
<circle cx="456.6" cy="82.9" r="2" fill="#000000"/>
<circle cx="457.6" cy="89.7" r="2" fill="#000000"/>
<circle cx="458.6" cy="85.1" r="2" fill="#000000"/>
<circle cx="459.6" cy="83.3" r="2" fill="#000000"/>
<circle cx="460.6" cy="77.8" r="2" fill="#000000"/>
<circle cx="461.6" cy="81.9" r="2" fill="#000000"/>
<circle cx="462.6" cy="84.4" r="2" fill="#000000"/>
<circle cx="463.6" cy="78.8" r="2" fill="#000000"/>
<circle cx="464.6" cy="78.0" r="2" fill="#000000"/>
<circle cx="465.6" cy="76.9" r="2" fill="#000000"/>
<circle cx="466.6" cy="74.3" r="2" fill="#000000"/>
<circle cx="467.5" cy="76.8" r="2" fill="#000000"/>
<circle cx="468.5" cy="80.6" r="2" fill="#000000"/>
<circle cx="469.5" cy="80.3" r="2" fill="#000000"/>
<circle cx="470.5" cy="80.4" r="2" fill="#000000"/>
<circle cx="471.5" cy="81.6" r="2" fill="#000000"/>
<circle cx="472.5" cy="72.0" r="2" fill="#000000"/>
<circle cx="473.5" cy="81.4" r="2" fill="#000000"/>
<circle cx="474.5" cy="78.5" r="2" fill="#000000"/>
<circle cx="475.5" cy="73.6" r="2" fill="#000000"/>
<circle cx="476.5" cy="76.6" r="2" fill="#000000"/>
<circle cx="477.5" cy="79.4" r="2" fill="#000000"/>
<circle cx="478.5" cy="85.9" r="2" fill="#000000"/>
<circle cx="479.5" cy="80.2" r="2" fill="#000000"/>
<circle cx="480.5" cy="79.1" r="2" fill="#000000"/>
<circle cx="481.5" cy="80.8" r="2" fill="#000000"/>
<circle cx="482.5" cy="81.0" r="2" fill="#000000"/>
<circle cx="483.5" cy="77.2" r="2" fill="#000000"/>
<circle cx="484.5" cy="81.1" r="2" fill="#000000"/>
<circle cx="485.5" cy="79.5" r="2" fill="#000000"/>
<circle cx="486.5" cy="86.3" r="2" fill="#000000"/>
<circle cx="487.5" cy="82.0" r="2" fill="#000000"/>
<circle cx="488.5" cy="76.8" r="2" fill="#000000"/>
<circle cx="489.5" cy="79.9" r="2" fill="#000000"/>
<circle cx="490.5" cy="84.7" r="2" fill="#000000"/>
<circle cx="491.5" cy="79.5" r="2" fill="#000000"/>
<circle cx="492.5" cy="80.6" r="2" fill="#000000"/>
<circle cx="493.5" cy="75.5" r="2" fill="#000000"/>
<circle cx="494.5" cy="73.3" r="2" fill="#000000"/>
<circle cx="495.5" cy="77.8" r="2" fill="#000000"/>
<circle cx="496.4" cy="80.4" r="2" fill="#000000"/>
<circle cx="497.4" cy="85.1" r="2" fill="#000000"/>
<circle cx="498.4" cy="83.2" r="2" fill="#000000"/>
<circle cx="499.4" cy="80.4" r="2" fill="#000000"/>
<circle cx="500.4" cy="77.3" r="2" fill="#000000"/>
<circle cx="501.4" cy="78.9" r="2" fill="#000000"/>
<circle cx="502.4" cy="77.6" r="2" fill="#000000"/>
<circle cx="503.4" cy="80.7" r="2" fill="#000000"/>
<circle cx="504.4" cy="88.4" r="2" fill="#000000"/>
<circle cx="505.4" cy="76.1" r="2" fill="#000000"/>
<circle cx="506.4" cy="80.5" r="2" fill="#000000"/>
<circle cx="507.4" cy="80.4" r="2" fill="#000000"/>
<circle cx="508.4" cy="78.9" r="2" fill="#000000"/>
<circle cx="509.4" cy="86.8" r="2" fill="#000000"/>
<circle cx="510.4" cy="86.5" r="2" fill="#000000"/>
<circle cx="511.4" cy="81.5" r="2" fill="#000000"/>
<circle cx="512.4" cy="79.4" r="2" fill="#000000"/>
<circle cx="513.4" cy="87.9" r="2" fill="#000000"/>
<circle cx="514.4" cy="83.0" r="2" fill="#000000"/>
<circle cx="515.4" cy="82.0" r="2" fill="#000000"/>
<circle cx="516.4" cy="85.1" r="2" fill="#000000"/>
<circle cx="517.4" cy="82.3" r="2" fill="#000000"/>
<circle cx="518.4" cy="87.4" r="2" fill="#000000"/>
<circle cx="519.4" cy="94.3" r="2" fill="#000000"/>
<circle cx="520.4" cy="85.1" r="2" fill="#000000"/>
<circle cx="521.4" cy="75.8" r="2" fill="#000000"/>
<circle cx="522.4" cy="79.2" r="2" fill="#000000"/>
<circle cx="523.4" cy="80.1" r="2" fill="#000000"/>
<circle cx="524.4" cy="78.4" r="2" fill="#000000"/>
<circle cx="525.4" cy="77.2" r="2" fill="#000000"/>
<circle cx="526.3" cy="75.5" r="2" fill="#000000"/>
<circle cx="527.3" cy="77.0" r="2" fill="#000000"/>
<circle cx="528.3" cy="76.5" r="2" fill="#000000"/>
<circle cx="529.3" cy="76.3" r="2" fill="#000000"/>
<circle cx="530.3" cy="77.6" r="2" fill="#000000"/>
<circle cx="531.3" cy="72.6" r="2" fill="#000000"/>
<circle cx="532.3" cy="77.9" r="2" fill="#000000"/>
<circle cx="533.3" cy="88.8" r="2" fill="#000000"/>
<circle cx="534.3" cy="62.6" r="2" fill="#000000"/>
<circle cx="535.3" cy="89.4" r="2" fill="#000000"/>
<circle cx="536.3" cy="81.5" r="2" fill="#000000"/>
<circle cx="537.3" cy="94.4" r="2" fill="#000000"/>
<circle cx="538.3" cy="81.8" r="2" fill="#000000"/>
<circle cx="539.3" cy="75.9" r="2" fill="#000000"/>
<circle cx="540.3" cy="70.7" r="2" fill="#000000"/>
<circle cx="541.3" cy="73.2" r="2" fill="#000000"/>
<circle cx="542.3" cy="78.9" r="2" fill="#000000"/>
<circle cx="543.3" cy="73.1" r="2" fill="#000000"/>
<circle cx="544.3" cy="70.6" r="2" fill="#000000"/>
<circle cx="545.3" cy="76.9" r="2" fill="#000000"/>
<circle cx="546.3" cy="74.8" r="2" fill="#000000"/>
<circle cx="547.3" cy="87.8" r="2" fill="#000000"/>
<circle cx="548.3" cy="84.9" r="2" fill="#000000"/>
<circle cx="549.3" cy="75.8" r="2" fill="#000000"/>
<circle cx="550.3" cy="80.7" r="2" fill="#000000"/>
<circle cx="551.3" cy="81.0" r="2" fill="#000000"/>
<circle cx="552.3" cy="87.8" r="2" fill="#000000"/>
<circle cx="553.3" cy="84.6" r="2" fill="#000000"/>
<circle cx="554.3" cy="77.6" r="2" fill="#000000"/>
<circle cx="555.2" cy="79.4" r="2" fill="#000000"/>
<circle cx="556.2" cy="81.3" r="2" fill="#000000"/>
<circle cx="557.2" cy="78.2" r="2" fill="#000000"/>
<circle cx="558.2" cy="84.2" r="2" fill="#000000"/>
<circle cx="559.2" cy="87.8" r="2" fill="#000000"/>
<circle cx="560.2" cy="81.0" r="2" fill="#000000"/>
<circle cx="561.2" cy="87.2" r="2" fill="#000000"/>
<circle cx="562.2" cy="76.9" r="2" fill="#000000"/>
<circle cx="563.2" cy="76.9" r="2" fill="#000000"/>
<circle cx="564.2" cy="79.7" r="2" fill="#000000"/>
<circle cx="565.2" cy="80.0" r="2" fill="#000000"/>
<circle cx="566.2" cy="80.9" r="2" fill="#000000"/>
<circle cx="567.2" cy="80.8" r="2" fill="#000000"/>
<circle cx="568.2" cy="77.4" r="2" fill="#000000"/>
<circle cx="569.2" cy="76.1" r="2" fill="#000000"/>
<circle cx="570.2" cy="79.2" r="2" fill="#000000"/>
<circle cx="571.2" cy="84.7" r="2" fill="#000000"/>
<circle cx="572.2" cy="83.8" r="2" fill="#000000"/>
<circle cx="573.2" cy="80.4" r="2" fill="#000000"/>
<circle cx="574.2" cy="79.4" r="2" fill="#000000"/>
<circle cx="575.2" cy="84.4" r="2" fill="#000000"/>
<circle cx="576.2" cy="84.3" r="2" fill="#000000"/>
<circle cx="577.2" cy="86.8" r="2" fill="#000000"/>
<circle cx="578.2" cy="71.8" r="2" fill="#000000"/>
<circle cx="579.2" cy="77.6" r="2" fill="#000000"/>
<circle cx="580.2" cy="76.2" r="2" fill="#000000"/>
<circle cx="581.2" cy="83.4" r="2" fill="#000000"/>
<circle cx="582.2" cy="80.1" r="2" fill="#000000"/>
<circle cx="583.2" cy="82.6" r="2" fill="#000000"/>
<circle cx="584.1" cy="81.5" r="2" fill="#000000"/>
<circle cx="585.1" cy="79.4" r="2" fill="#000000"/>
<circle cx="586.1" cy="81.7" r="2" fill="#000000"/>
<circle cx="587.1" cy="76.2" r="2" fill="#000000"/>
<circle cx="588.1" cy="84.0" r="2" fill="#000000"/>
<circle cx="589.1" cy="71.8" r="2" fill="#000000"/>
<circle cx="590.1" cy="82.0" r="2" fill="#000000"/>
<circle cx="591.1" cy="79.2" r="2" fill="#000000"/>
<circle cx="592.1" cy="94.9" r="2" fill="#000000"/>
<circle cx="593.1" cy="86.3" r="2" fill="#000000"/>
<circle cx="594.1" cy="84.1" r="2" fill="#000000"/>
<circle cx="595.1" cy="80.1" r="2" fill="#000000"/>
<circle cx="596.1" cy="85.2" r="2" fill="#000000"/>
<circle cx="597.1" cy="73.4" r="2" fill="#000000"/>
<circle cx="598.1" cy="80.0" r="2" fill="#000000"/>
<circle cx="599.1" cy="86.1" r="2" fill="#000000"/>
<circle cx="600.1" cy="86.3" r="2" fill="#000000"/>
<circle cx="601.1" cy="91.4" r="2" fill="#000000"/>
<circle cx="602.1" cy="87.9" r="2" fill="#000000"/>
<circle cx="603.1" cy="93.4" r="2" fill="#000000"/>
<circle cx="604.1" cy="96.2" r="2" fill="#000000"/>
<circle cx="605.1" cy="95.0" r="2" fill="#000000"/>
<circle cx="606.1" cy="95.6" r="2" fill="#000000"/>
<circle cx="607.1" cy="94.7" r="2" fill="#000000"/>
<circle cx="608.1" cy="91.1" r="2" fill="#000000"/>
<circle cx="609.1" cy="91.1" r="2" fill="#000000"/>
<circle cx="610.1" cy="94.2" r="2" fill="#000000"/>
<circle cx="611.1" cy="95.2" r="2" fill="#000000"/>
<circle cx="612.1" cy="95.8" r="2" fill="#000000"/>
<circle cx="613.1" cy="90.8" r="2" fill="#000000"/>
<circle cx="614.0" cy="95.6" r="2" fill="#000000"/>
<circle cx="615.0" cy="90.4" r="2" fill="#000000"/>
<circle cx="616.0" cy="90.7" r="2" fill="#000000"/>
<circle cx="617.0" cy="87.6" r="2" fill="#000000"/>
<circle cx="618.0" cy="96.1" r="2" fill="#000000"/>
<circle cx="619.0" cy="88.6" r="2" fill="#000000"/>
<circle cx="620.0" cy="96.9" r="2" fill="#000000"/>
<circle cx="621.0" cy="91.6" r="2" fill="#000000"/>
<circle cx="622.0" cy="80.8" r="2" fill="#000000"/>
<circle cx="623.0" cy="87.1" r="2" fill="#000000"/>
<circle cx="624.0" cy="90.9" r="2" fill="#000000"/>
<circle cx="625.0" cy="91.4" r="2" fill="#000000"/>
<circle cx="626.0" cy="81.3" r="2" fill="#000000"/>
<circle cx="627.0" cy="31.7" r="2" fill="#000000"/>
<circle cx="628.0" cy="252.3" r="2" fill="#000000"/>
</svg>

Die erste Folge der ersten Deutschlandausstrahlung sogar als Kind gesehen. Bis dahin haben mich die Simpsons immer begleitet. Mal aktiver mal weniger aktiv. Mich wundert der geringe Ausschlag der Ratings. Nach hinten fand ich die Serie doch ziemlich schwach. Interessant ist, die schlechtesten Folgen sind die Clip-Folgen. Empfand ich auch immer so.

## Lilyhammer

```python
ratings('Lilyhammer')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Lilyhammer">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.7</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.9</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.0</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.2</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.4</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">24</text>
<polyline points="42.0,165.6 67.5,105.0 93.0,108.0 118.4,83.6 143.9,111.9 169.4,67.4 194.9,50.4 220.3,41.2 245.8,156.9 271.3,87.8 296.8,211.2 322.3,154.3 347.7,214.5 373.2,195.6 398.7,156.3 424.2,34.1 449.7,249.4 475.1,181.7 500.6,202.7 526.1,243.9 551.6,223.1 577.0,252.3 602.5,224.0 628.0,31.7" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="165.6" r="2" fill="#000000"/>
<circle cx="67.5" cy="105.0" r="2" fill="#000000"/>
<circle cx="93.0" cy="108.0" r="2" fill="#000000"/>
<circle cx="118.4" cy="83.6" r="2" fill="#000000"/>
<circle cx="143.9" cy="111.9" r="2" fill="#000000"/>
<circle cx="169.4" cy="67.4" r="2" fill="#000000"/>
<circle cx="194.9" cy="50.4" r="2" fill="#000000"/>
<circle cx="220.3" cy="41.2" r="2" fill="#000000"/>
<circle cx="245.8" cy="156.9" r="2" fill="#000000"/>
<circle cx="271.3" cy="87.8" r="2" fill="#000000"/>
<circle cx="296.8" cy="211.2" r="2" fill="#000000"/>
<circle cx="322.3" cy="154.3" r="2" fill="#000000"/>
<circle cx="347.7" cy="214.5" r="2" fill="#000000"/>
<circle cx="373.2" cy="195.6" r="2" fill="#000000"/>
<circle cx="398.7" cy="156.3" r="2" fill="#000000"/>
<circle cx="424.2" cy="34.1" r="2" fill="#000000"/>
<circle cx="449.7" cy="249.4" r="2" fill="#000000"/>
<circle cx="475.1" cy="181.7" r="2" fill="#000000"/>
<circle cx="500.6" cy="202.7" r="2" fill="#000000"/>
<circle cx="526.1" cy="243.9" r="2" fill="#000000"/>
<circle cx="551.6" cy="223.1" r="2" fill="#000000"/>
<circle cx="577.0" cy="252.3" r="2" fill="#000000"/>
<circle cx="602.5" cy="224.0" r="2" fill="#000000"/>
<circle cx="628.0" cy="31.7" r="2" fill="#000000"/>
</svg>

Gerad erst angefangen zu schauen. Gefällt mir sehr gut bis jetzt. Bin in der Mitte von Staffel Zwei.

## Sopranos

```python
ratings('The Sopranos')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="The Sopranos">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.7</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.0</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.3</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.6</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.9</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">86</text>
<polyline points="42.0,180.0 48.9,192.9 55.8,173.5 62.7,159.3 69.6,152.4 76.5,151.9 83.4,175.3 90.3,173.7 97.2,155.1 104.0,195.3 110.9,134.2 117.8,134.0 124.7,84.6 131.6,198.3 138.5,225.8 145.4,169.4 152.3,170.5 159.2,184.6 166.1,184.5 173.0,172.2 179.9,144.9 186.8,140.6 193.7,163.0 200.6,178.6 207.5,61.1 214.4,88.2 221.2,168.2 228.1,211.2 235.0,178.5 241.9,114.5 248.8,165.3 255.7,166.0 262.6,162.1 269.5,185.0 276.4,217.1 283.3,175.3 290.2,66.4 297.1,141.6 304.0,128.4 310.9,196.9 317.8,178.0 324.7,217.2 331.6,197.2 338.4,199.5 345.3,150.3 352.2,153.4 359.1,169.5 366.0,129.6 372.9,168.7 379.8,213.4 386.7,208.0 393.6,92.9 400.5,155.9 407.4,194.6 414.3,185.2 421.2,182.8 428.1,105.8 435.0,230.9 441.9,238.3 448.8,179.6 455.6,145.3 462.5,160.3 469.4,252.3 476.3,31.7 483.2,72.0 490.1,106.5 497.0,176.8 503.9,172.8 510.8,169.9 517.7,153.1 524.6,194.5 531.5,191.5 538.4,198.3 545.3,201.8 552.2,220.7 559.1,185.9 566.0,188.7 572.8,128.3 579.7,133.6 586.6,179.3 593.5,210.7 600.4,150.5 607.3,126.0 614.2,101.6 621.1,32.0 628.0,87.6" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="180.0" r="2" fill="#000000"/>
<circle cx="48.9" cy="192.9" r="2" fill="#000000"/>
<circle cx="55.8" cy="173.5" r="2" fill="#000000"/>
<circle cx="62.7" cy="159.3" r="2" fill="#000000"/>
<circle cx="69.6" cy="152.4" r="2" fill="#000000"/>
<circle cx="76.5" cy="151.9" r="2" fill="#000000"/>
<circle cx="83.4" cy="175.3" r="2" fill="#000000"/>
<circle cx="90.3" cy="173.7" r="2" fill="#000000"/>
<circle cx="97.2" cy="155.1" r="2" fill="#000000"/>
<circle cx="104.0" cy="195.3" r="2" fill="#000000"/>
<circle cx="110.9" cy="134.2" r="2" fill="#000000"/>
<circle cx="117.8" cy="134.0" r="2" fill="#000000"/>
<circle cx="124.7" cy="84.6" r="2" fill="#000000"/>
<circle cx="131.6" cy="198.3" r="2" fill="#000000"/>
<circle cx="138.5" cy="225.8" r="2" fill="#000000"/>
<circle cx="145.4" cy="169.4" r="2" fill="#000000"/>
<circle cx="152.3" cy="170.5" r="2" fill="#000000"/>
<circle cx="159.2" cy="184.6" r="2" fill="#000000"/>
<circle cx="166.1" cy="184.5" r="2" fill="#000000"/>
<circle cx="173.0" cy="172.2" r="2" fill="#000000"/>
<circle cx="179.9" cy="144.9" r="2" fill="#000000"/>
<circle cx="186.8" cy="140.6" r="2" fill="#000000"/>
<circle cx="193.7" cy="163.0" r="2" fill="#000000"/>
<circle cx="200.6" cy="178.6" r="2" fill="#000000"/>
<circle cx="207.5" cy="61.1" r="2" fill="#000000"/>
<circle cx="214.4" cy="88.2" r="2" fill="#000000"/>
<circle cx="221.2" cy="168.2" r="2" fill="#000000"/>
<circle cx="228.1" cy="211.2" r="2" fill="#000000"/>
<circle cx="235.0" cy="178.5" r="2" fill="#000000"/>
<circle cx="241.9" cy="114.5" r="2" fill="#000000"/>
<circle cx="248.8" cy="165.3" r="2" fill="#000000"/>
<circle cx="255.7" cy="166.0" r="2" fill="#000000"/>
<circle cx="262.6" cy="162.1" r="2" fill="#000000"/>
<circle cx="269.5" cy="185.0" r="2" fill="#000000"/>
<circle cx="276.4" cy="217.1" r="2" fill="#000000"/>
<circle cx="283.3" cy="175.3" r="2" fill="#000000"/>
<circle cx="290.2" cy="66.4" r="2" fill="#000000"/>
<circle cx="297.1" cy="141.6" r="2" fill="#000000"/>
<circle cx="304.0" cy="128.4" r="2" fill="#000000"/>
<circle cx="310.9" cy="196.9" r="2" fill="#000000"/>
<circle cx="317.8" cy="178.0" r="2" fill="#000000"/>
<circle cx="324.7" cy="217.2" r="2" fill="#000000"/>
<circle cx="331.6" cy="197.2" r="2" fill="#000000"/>
<circle cx="338.4" cy="199.5" r="2" fill="#000000"/>
<circle cx="345.3" cy="150.3" r="2" fill="#000000"/>
<circle cx="352.2" cy="153.4" r="2" fill="#000000"/>
<circle cx="359.1" cy="169.5" r="2" fill="#000000"/>
<circle cx="366.0" cy="129.6" r="2" fill="#000000"/>
<circle cx="372.9" cy="168.7" r="2" fill="#000000"/>
<circle cx="379.8" cy="213.4" r="2" fill="#000000"/>
<circle cx="386.7" cy="208.0" r="2" fill="#000000"/>
<circle cx="393.6" cy="92.9" r="2" fill="#000000"/>
<circle cx="400.5" cy="155.9" r="2" fill="#000000"/>
<circle cx="407.4" cy="194.6" r="2" fill="#000000"/>
<circle cx="414.3" cy="185.2" r="2" fill="#000000"/>
<circle cx="421.2" cy="182.8" r="2" fill="#000000"/>
<circle cx="428.1" cy="105.8" r="2" fill="#000000"/>
<circle cx="435.0" cy="230.9" r="2" fill="#000000"/>
<circle cx="441.9" cy="238.3" r="2" fill="#000000"/>
<circle cx="448.8" cy="179.6" r="2" fill="#000000"/>
<circle cx="455.6" cy="145.3" r="2" fill="#000000"/>
<circle cx="462.5" cy="160.3" r="2" fill="#000000"/>
<circle cx="469.4" cy="252.3" r="2" fill="#000000"/>
<circle cx="476.3" cy="31.7" r="2" fill="#000000"/>
<circle cx="483.2" cy="72.0" r="2" fill="#000000"/>
<circle cx="490.1" cy="106.5" r="2" fill="#000000"/>
<circle cx="497.0" cy="176.8" r="2" fill="#000000"/>
<circle cx="503.9" cy="172.8" r="2" fill="#000000"/>
<circle cx="510.8" cy="169.9" r="2" fill="#000000"/>
<circle cx="517.7" cy="153.1" r="2" fill="#000000"/>
<circle cx="524.6" cy="194.5" r="2" fill="#000000"/>
<circle cx="531.5" cy="191.5" r="2" fill="#000000"/>
<circle cx="538.4" cy="198.3" r="2" fill="#000000"/>
<circle cx="545.3" cy="201.8" r="2" fill="#000000"/>
<circle cx="552.2" cy="220.7" r="2" fill="#000000"/>
<circle cx="559.1" cy="185.9" r="2" fill="#000000"/>
<circle cx="566.0" cy="188.7" r="2" fill="#000000"/>
<circle cx="572.8" cy="128.3" r="2" fill="#000000"/>
<circle cx="579.7" cy="133.6" r="2" fill="#000000"/>
<circle cx="586.6" cy="179.3" r="2" fill="#000000"/>
<circle cx="593.5" cy="210.7" r="2" fill="#000000"/>
<circle cx="600.4" cy="150.5" r="2" fill="#000000"/>
<circle cx="607.3" cy="126.0" r="2" fill="#000000"/>
<circle cx="614.2" cy="101.6" r="2" fill="#000000"/>
<circle cx="621.1" cy="32.0" r="2" fill="#000000"/>
<circle cx="628.0" cy="87.6" r="2" fill="#000000"/>
</svg>

Denke ich an Lilyhammer muss ich natürlich auch an die Sopranos denken. Der gute Steven Van Zandt. Ich hätte nie gedacht das ich eine Serie über die Mafia so gut finden würde. Ich wurde eines besseren belehrt. Alles in mich aufgesogen. Hammer. Ist jetzt schon ein paar Jahre her und die Serie sitzt in DVD-Boxen in Schrank und wartet auf ein Wiedersehen.

## Community

```python
ratings('Community')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Community">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.0</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">7.6</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.2</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">8.8</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.4</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">110</text>
<polyline points="42.0,159.5 47.4,150.8 52.8,134.1 58.1,120.5 63.5,135.2 68.9,147.3 74.3,99.6 79.6,147.6 85.0,106.1 90.4,124.8 95.8,149.2 101.1,121.8 106.5,149.8 111.9,132.7 117.3,137.0 122.6,125.5 128.0,89.4 133.4,133.2 138.8,135.0 144.1,114.6 149.5,104.0 154.9,155.4 160.3,31.7 165.7,136.3 171.0,112.7 176.4,115.0 181.8,127.5 187.2,130.4 192.5,112.7 197.9,147.5 203.3,103.7 208.7,138.1 214.0,127.0 219.4,72.0 224.8,134.0 230.2,173.3 235.5,144.0 240.9,152.1 246.3,63.3 251.7,135.3 257.0,130.8 262.4,117.2 267.8,169.0 273.2,109.3 278.6,145.3 283.9,127.8 289.3,136.3 294.7,45.4 300.1,49.1 305.4,159.6 310.8,135.2 316.2,143.9 321.6,45.6 326.9,111.5 332.3,139.0 337.7,101.7 343.1,120.1 348.4,125.0 353.8,139.6 359.2,139.2 364.6,123.6 369.9,106.7 375.3,71.6 380.7,136.9 386.1,106.9 391.4,76.5 396.8,135.4 402.2,90.4 407.6,51.5 413.0,97.7 418.3,104.6 423.7,203.3 429.1,194.5 434.5,186.9 439.8,181.8 445.2,179.3 450.6,168.4 456.0,204.7 461.3,162.0 466.7,202.2 472.1,168.0 477.5,156.5 482.8,153.1 488.2,157.7 493.6,175.8 499.0,150.3 504.3,148.4 509.7,126.0 515.1,98.1 520.5,161.3 525.9,183.6 531.2,132.1 536.6,162.8 542.0,151.5 547.4,219.1 552.7,185.4 558.1,148.3 563.5,220.0 568.9,221.5 574.2,218.5 579.6,208.9 585.0,212.2 590.4,224.5 595.7,218.8 601.1,219.2 606.5,226.9 611.9,252.3 617.2,163.8 622.6,196.7 628.0,115.3" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="159.5" r="2" fill="#000000"/>
<circle cx="47.4" cy="150.8" r="2" fill="#000000"/>
<circle cx="52.8" cy="134.1" r="2" fill="#000000"/>
<circle cx="58.1" cy="120.5" r="2" fill="#000000"/>
<circle cx="63.5" cy="135.2" r="2" fill="#000000"/>
<circle cx="68.9" cy="147.3" r="2" fill="#000000"/>
<circle cx="74.3" cy="99.6" r="2" fill="#000000"/>
<circle cx="79.6" cy="147.6" r="2" fill="#000000"/>
<circle cx="85.0" cy="106.1" r="2" fill="#000000"/>
<circle cx="90.4" cy="124.8" r="2" fill="#000000"/>
<circle cx="95.8" cy="149.2" r="2" fill="#000000"/>
<circle cx="101.1" cy="121.8" r="2" fill="#000000"/>
<circle cx="106.5" cy="149.8" r="2" fill="#000000"/>
<circle cx="111.9" cy="132.7" r="2" fill="#000000"/>
<circle cx="117.3" cy="137.0" r="2" fill="#000000"/>
<circle cx="122.6" cy="125.5" r="2" fill="#000000"/>
<circle cx="128.0" cy="89.4" r="2" fill="#000000"/>
<circle cx="133.4" cy="133.2" r="2" fill="#000000"/>
<circle cx="138.8" cy="135.0" r="2" fill="#000000"/>
<circle cx="144.1" cy="114.6" r="2" fill="#000000"/>
<circle cx="149.5" cy="104.0" r="2" fill="#000000"/>
<circle cx="154.9" cy="155.4" r="2" fill="#000000"/>
<circle cx="160.3" cy="31.7" r="2" fill="#000000"/>
<circle cx="165.7" cy="136.3" r="2" fill="#000000"/>
<circle cx="171.0" cy="112.7" r="2" fill="#000000"/>
<circle cx="176.4" cy="115.0" r="2" fill="#000000"/>
<circle cx="181.8" cy="127.5" r="2" fill="#000000"/>
<circle cx="187.2" cy="130.4" r="2" fill="#000000"/>
<circle cx="192.5" cy="112.7" r="2" fill="#000000"/>
<circle cx="197.9" cy="147.5" r="2" fill="#000000"/>
<circle cx="203.3" cy="103.7" r="2" fill="#000000"/>
<circle cx="208.7" cy="138.1" r="2" fill="#000000"/>
<circle cx="214.0" cy="127.0" r="2" fill="#000000"/>
<circle cx="219.4" cy="72.0" r="2" fill="#000000"/>
<circle cx="224.8" cy="134.0" r="2" fill="#000000"/>
<circle cx="230.2" cy="173.3" r="2" fill="#000000"/>
<circle cx="235.5" cy="144.0" r="2" fill="#000000"/>
<circle cx="240.9" cy="152.1" r="2" fill="#000000"/>
<circle cx="246.3" cy="63.3" r="2" fill="#000000"/>
<circle cx="251.7" cy="135.3" r="2" fill="#000000"/>
<circle cx="257.0" cy="130.8" r="2" fill="#000000"/>
<circle cx="262.4" cy="117.2" r="2" fill="#000000"/>
<circle cx="267.8" cy="169.0" r="2" fill="#000000"/>
<circle cx="273.2" cy="109.3" r="2" fill="#000000"/>
<circle cx="278.6" cy="145.3" r="2" fill="#000000"/>
<circle cx="283.9" cy="127.8" r="2" fill="#000000"/>
<circle cx="289.3" cy="136.3" r="2" fill="#000000"/>
<circle cx="294.7" cy="45.4" r="2" fill="#000000"/>
<circle cx="300.1" cy="49.1" r="2" fill="#000000"/>
<circle cx="305.4" cy="159.6" r="2" fill="#000000"/>
<circle cx="310.8" cy="135.2" r="2" fill="#000000"/>
<circle cx="316.2" cy="143.9" r="2" fill="#000000"/>
<circle cx="321.6" cy="45.6" r="2" fill="#000000"/>
<circle cx="326.9" cy="111.5" r="2" fill="#000000"/>
<circle cx="332.3" cy="139.0" r="2" fill="#000000"/>
<circle cx="337.7" cy="101.7" r="2" fill="#000000"/>
<circle cx="343.1" cy="120.1" r="2" fill="#000000"/>
<circle cx="348.4" cy="125.0" r="2" fill="#000000"/>
<circle cx="353.8" cy="139.6" r="2" fill="#000000"/>
<circle cx="359.2" cy="139.2" r="2" fill="#000000"/>
<circle cx="364.6" cy="123.6" r="2" fill="#000000"/>
<circle cx="369.9" cy="106.7" r="2" fill="#000000"/>
<circle cx="375.3" cy="71.6" r="2" fill="#000000"/>
<circle cx="380.7" cy="136.9" r="2" fill="#000000"/>
<circle cx="386.1" cy="106.9" r="2" fill="#000000"/>
<circle cx="391.4" cy="76.5" r="2" fill="#000000"/>
<circle cx="396.8" cy="135.4" r="2" fill="#000000"/>
<circle cx="402.2" cy="90.4" r="2" fill="#000000"/>
<circle cx="407.6" cy="51.5" r="2" fill="#000000"/>
<circle cx="413.0" cy="97.7" r="2" fill="#000000"/>
<circle cx="418.3" cy="104.6" r="2" fill="#000000"/>
<circle cx="423.7" cy="203.3" r="2" fill="#000000"/>
<circle cx="429.1" cy="194.5" r="2" fill="#000000"/>
<circle cx="434.5" cy="186.9" r="2" fill="#000000"/>
<circle cx="439.8" cy="181.8" r="2" fill="#000000"/>
<circle cx="445.2" cy="179.3" r="2" fill="#000000"/>
<circle cx="450.6" cy="168.4" r="2" fill="#000000"/>
<circle cx="456.0" cy="204.7" r="2" fill="#000000"/>
<circle cx="461.3" cy="162.0" r="2" fill="#000000"/>
<circle cx="466.7" cy="202.2" r="2" fill="#000000"/>
<circle cx="472.1" cy="168.0" r="2" fill="#000000"/>
<circle cx="477.5" cy="156.5" r="2" fill="#000000"/>
<circle cx="482.8" cy="153.1" r="2" fill="#000000"/>
<circle cx="488.2" cy="157.7" r="2" fill="#000000"/>
<circle cx="493.6" cy="175.8" r="2" fill="#000000"/>
<circle cx="499.0" cy="150.3" r="2" fill="#000000"/>
<circle cx="504.3" cy="148.4" r="2" fill="#000000"/>
<circle cx="509.7" cy="126.0" r="2" fill="#000000"/>
<circle cx="515.1" cy="98.1" r="2" fill="#000000"/>
<circle cx="520.5" cy="161.3" r="2" fill="#000000"/>
<circle cx="525.9" cy="183.6" r="2" fill="#000000"/>
<circle cx="531.2" cy="132.1" r="2" fill="#000000"/>
<circle cx="536.6" cy="162.8" r="2" fill="#000000"/>
<circle cx="542.0" cy="151.5" r="2" fill="#000000"/>
<circle cx="547.4" cy="219.1" r="2" fill="#000000"/>
<circle cx="552.7" cy="185.4" r="2" fill="#000000"/>
<circle cx="558.1" cy="148.3" r="2" fill="#000000"/>
<circle cx="563.5" cy="220.0" r="2" fill="#000000"/>
<circle cx="568.9" cy="221.5" r="2" fill="#000000"/>
<circle cx="574.2" cy="218.5" r="2" fill="#000000"/>
<circle cx="579.6" cy="208.9" r="2" fill="#000000"/>
<circle cx="585.0" cy="212.2" r="2" fill="#000000"/>
<circle cx="590.4" cy="224.5" r="2" fill="#000000"/>
<circle cx="595.7" cy="218.8" r="2" fill="#000000"/>
<circle cx="601.1" cy="219.2" r="2" fill="#000000"/>
<circle cx="606.5" cy="226.9" r="2" fill="#000000"/>
<circle cx="611.9" cy="252.3" r="2" fill="#000000"/>
<circle cx="617.2" cy="163.8" r="2" fill="#000000"/>
<circle cx="622.6" cy="196.7" r="2" fill="#000000"/>
<circle cx="628.0" cy="115.3" r="2" fill="#000000"/>
</svg>

Ich liebe Community und ich bin mir sicher das ich bis zur vierten Staffel kaum etwas witzigeres gesehen habe. Voll mit Popkultur und das in einem "College"-Setting. Einer der Serien die ich mir immer wieder anschauen kann, und doch nicht alles entdecke was da so drin steckt.

## Twin Peaks

```python
ratings('Twin Peaks')
```

    

<svg class="nb-plot" viewBox="0 0 640 300" width="640" height="300" role="img" aria-label="Twin Peaks">
<line x1="42" y1="270.0" x2="628" y2="270.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="274.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">-0.7</text>
<line x1="42" y1="206.0" x2="628" y2="206.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="210.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1.8</text>
<line x1="42" y1="142.0" x2="628" y2="142.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="146.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">4.3</text>
<line x1="42" y1="78.0" x2="628" y2="78.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="82.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">6.9</text>
<line x1="42" y1="14.0" x2="628" y2="14.0" stroke="#d0d0d0" stroke-width="1"/>
<text x="36" y="18.0" text-anchor="end" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">9.4</text>
<text x="42.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">1</text>
<text x="628.0" y="290" text-anchor="middle" font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">38</text>
<polyline points="42.0,41.0 57.8,51.0 73.7,42.0 89.5,53.9 105.4,50.6 121.2,45.3 137.0,48.3 152.9,31.7 168.7,45.9 184.5,57.9 200.4,52.5 216.2,56.3 232.1,47.9 247.9,46.2 263.7,32.6 279.6,48.9 295.4,33.9 311.2,58.8 327.1,65.5 342.9,66.5 358.8,59.8 374.6,63.2 390.4,67.1 406.3,66.3 422.1,67.0 437.9,51.2 453.8,53.6 469.6,53.4 485.5,48.4 501.3,44.1 517.1,252.3 533.0,252.3 548.8,252.3 564.6,252.3 580.5,252.3 596.3,252.3 612.2,252.3 628.0,252.3" fill="none" stroke="#000000" stroke-width="1.6" stroke-linejoin="round"/>
<circle cx="42.0" cy="41.0" r="2" fill="#000000"/>
<circle cx="57.8" cy="51.0" r="2" fill="#000000"/>
<circle cx="73.7" cy="42.0" r="2" fill="#000000"/>
<circle cx="89.5" cy="53.9" r="2" fill="#000000"/>
<circle cx="105.4" cy="50.6" r="2" fill="#000000"/>
<circle cx="121.2" cy="45.3" r="2" fill="#000000"/>
<circle cx="137.0" cy="48.3" r="2" fill="#000000"/>
<circle cx="152.9" cy="31.7" r="2" fill="#000000"/>
<circle cx="168.7" cy="45.9" r="2" fill="#000000"/>
<circle cx="184.5" cy="57.9" r="2" fill="#000000"/>
<circle cx="200.4" cy="52.5" r="2" fill="#000000"/>
<circle cx="216.2" cy="56.3" r="2" fill="#000000"/>
<circle cx="232.1" cy="47.9" r="2" fill="#000000"/>
<circle cx="247.9" cy="46.2" r="2" fill="#000000"/>
<circle cx="263.7" cy="32.6" r="2" fill="#000000"/>
<circle cx="279.6" cy="48.9" r="2" fill="#000000"/>
<circle cx="295.4" cy="33.9" r="2" fill="#000000"/>
<circle cx="311.2" cy="58.8" r="2" fill="#000000"/>
<circle cx="327.1" cy="65.5" r="2" fill="#000000"/>
<circle cx="342.9" cy="66.5" r="2" fill="#000000"/>
<circle cx="358.8" cy="59.8" r="2" fill="#000000"/>
<circle cx="374.6" cy="63.2" r="2" fill="#000000"/>
<circle cx="390.4" cy="67.1" r="2" fill="#000000"/>
<circle cx="406.3" cy="66.3" r="2" fill="#000000"/>
<circle cx="422.1" cy="67.0" r="2" fill="#000000"/>
<circle cx="437.9" cy="51.2" r="2" fill="#000000"/>
<circle cx="453.8" cy="53.6" r="2" fill="#000000"/>
<circle cx="469.6" cy="53.4" r="2" fill="#000000"/>
<circle cx="485.5" cy="48.4" r="2" fill="#000000"/>
<circle cx="501.3" cy="44.1" r="2" fill="#000000"/>
<circle cx="517.1" cy="252.3" r="2" fill="#000000"/>
<circle cx="533.0" cy="252.3" r="2" fill="#000000"/>
<circle cx="548.8" cy="252.3" r="2" fill="#000000"/>
<circle cx="564.6" cy="252.3" r="2" fill="#000000"/>
<circle cx="580.5" cy="252.3" r="2" fill="#000000"/>
<circle cx="596.3" cy="252.3" r="2" fill="#000000"/>
<circle cx="612.2" cy="252.3" r="2" fill="#000000"/>
<circle cx="628.0" cy="252.3" r="2" fill="#000000"/>
</svg>

Und nochmal ein Klassiker. Nach dem der Mord um Laura Palmer geklärt war, ging es gefühlt richtig Berg ab. Ich bin auf jeden Fall auf die neue Staffel gespannt. Eine Fortsetzung die die Erwartungen kaum erfüllen kann.
