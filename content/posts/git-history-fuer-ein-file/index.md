---
title: 'GIT History für ein File '
slug: git-history-fuer-ein-file
tags:
- git
- etckeeper
date: "2014-11-20T10:47:00+01:00"
author: marvin
draft: false
---

Ich setze auf allen Servern die ich administriere [etckeeper](https://github.com/joeyh/etckeeper) ein. Super leicht eingerichtet und schon hat sind alle veränderungen in `/etc` schön in einem git-Repo gepflegt. Nun hatte ich gerade den Fall das ich mir nur die Veränderungen an einem bestimmten File anschauen wollte. Da ich mir sowas gerne notiere und vielleicht dadurch auch jemanden weiterhelfen kann poste ich es hier.

Hier als Beispiel mal mit meiner `pelicanconf.py`:


```
!git log -p ../../pelicanconf.py
```

    [33mcommit bfbe310a026bbfa9307aa89f1d2209ea64969b5a[m
    Author: Marvin Steadfast <marvin@xsteadfastx.org>
    Date:   Tue Nov 18 16:10:56 2014 +0100
    
        made the blog ipython ready
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 2b20560..ec9fc31 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -61,8 +61,10 @@[m [mARTICLE_SAVE_AS = 'posts/{date:%Y}/{date:%m}/{slug}/index.html'[m
     [m
     # plugins[m
     PLUGIN_PATHS = ['pelican-plugins'][m
    [31m-PLUGINS = ['liquid_tags.youtube'][m
    [32m+[m[32mPLUGINS = ['liquid_tags.youtube', 'liquid_tags.notebook'][m
     [m
     #CODE_DIR = 'code'[m
    [31m-#NOTEBOOK_DIR = 'notebooks'[m
    [31m-#EXTRA_HEADER = open('_nb_header.html').read().decode('utf-8')[m
    [32m+[m[32mNOTEBOOK_DIR = 'notebooks'[m
    [32m+[m[32mEXTRA_HEADER = open('_nb_header.html').read()[m
    [32m+[m
    [32m+[m[32mLOAD_CONTENT_CACHE = False[m
    
    [33mcommit 777d91280badc22d566cf2a3f59bb39e92d9aea0[m
    Author: Marvin Steadfast <marvin@xsteadfastx.org>
    Date:   Wed Nov 5 16:49:15 2014 +0100
    
        plugins and a new article
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex f3c2735..2b20560 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -60,9 +60,8 @@[m [mARTICLE_URL = 'posts/{date:%Y}/{date:%m}/{slug}/'[m
     ARTICLE_SAVE_AS = 'posts/{date:%Y}/{date:%m}/{slug}/index.html'[m
     [m
     # plugins[m
    [31m-#PLUGIN_PATH = '../pelican-plugins'[m
    [31m-#PLUGINS = ['liquid_tags.notebook', 'liquid_tags.include_code',[m
    [31m-#           'liquid_tags.img', 'liquid_tags.video'][m
    [32m+[m[32mPLUGIN_PATHS = ['pelican-plugins'][m
    [32m+[m[32mPLUGINS = ['liquid_tags.youtube'][m
     [m
     #CODE_DIR = 'code'[m
     #NOTEBOOK_DIR = 'notebooks'[m
    
    [33mcommit 6433a8450e3ec43bbe202383251ab21e47537404[m
    Author: Marvin Steadfast <marvin@xsteadfastx.org>
    Date:   Wed Sep 24 16:42:16 2014 +0200
    
        make everything a little modern and easier
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 7a6e502..f3c2735 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -3,7 +3,7 @@[m [mfrom __future__ import unicode_literals[m
     [m
     AUTHOR = 'Marvin Steadfast'[m
     SITENAME = 'is trying to code'[m
    [31m-SITEURL = 'http://code.xsteadfastx.org'[m
    [32m+[m[32mSITEURL = ''[m
     AVATAR = '/theme/images/avatar.png'[m
     TIMEZONE = "Europe/Berlin"[m
     DESCRIPTION = "Der Versuch zu programmieren und Computer Zeugs nieder zu bloggen."[m
    [36m@@ -21,8 +21,8 @@[m [mLOCALE = "C"[m
     DEFAULT_PAGINATION = 4[m
     DEFAULT_DATE = (2012, 3, 2, 14, 1, 1)[m
     [m
    [31m-FEED_ALL_RSS = 'feeds/all.rss.xml'[m
    [31m-CATEGORY_FEED_RSS = 'feeds/%s.rss.xml'[m
    [32m+[m[32mFEED_ALL_ATOM = 'feeds/all.atom.xml'[m
    [32m+[m[32mCATEGORY_FEED_ATOM = 'feeds/%s.atom.xml'[m
     [m
     # global metadata to all the contents[m
     #DEFAULT_METADATA = (('yeah', 'it is'),)[m
    
    [33mcommit 846634d046fed8fe6a9240bf4472d44a98e52c1d[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Thu Apr 3 10:53:29 2014 +0200
    
        new theme
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 0b4dd9b..7a6e502 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -2,14 +2,17 @@[m
     from __future__ import unicode_literals[m
     [m
     AUTHOR = 'Marvin Steadfast'[m
    [31m-SITENAME = 'xsteadfastx is trying to code'[m
    [32m+[m[32mSITENAME = 'is trying to code'[m
     SITEURL = 'http://code.xsteadfastx.org'[m
    [32m+[m[32mAVATAR = '/theme/images/avatar.png'[m
     TIMEZONE = "Europe/Berlin"[m
    [32m+[m[32mDESCRIPTION = "Der Versuch zu programmieren und Computer Zeugs nieder zu bloggen."[m
     [m
     # can be useful in development, but set to False when you're ready to publish[m
     RELATIVE_URLS = True[m
     [m
     GITHUB_URL = 'http://github.com/xsteadfastx/'[m
    [32m+[m[32mTWITTER_NAME = 'xsteadfastx'[m
     #DISQUS_SITENAME = "xsteadfastxistryingtocode"[m
     ISSO_URL = 'http://comments.xsteadfastx.org'[m
     PDF_GENERATOR = False[m
    [36m@@ -35,6 +38,8 @@[m [mSTATIC_PATHS = [[m
         'images',[m
         #'extra/robots.txt',[m
         'extra/CNAME',[m
    [32m+[m[32m    #'code',[m
    [32m+[m[32m    #'notebooks'[m
         ][m
     [m
     # custom page generated with a jinja2 template[m
    [36m@@ -47,9 +52,18 @@[m [mPYGMENTS_RST_OPTIONS = {'linenos': 'table'}[m
     # have to be in caps[m
     #foobar = "barbaz"[m
     [m
    [31m-THEME = 'themes/xsteadfastx'[m
    [32m+[m[32mTHEME = 'themes/xsteadfastx-greg'[m
     OUTPUT_PATH = 'output'[m
     PATH = 'content'[m
     [m
     ARTICLE_URL = 'posts/{date:%Y}/{date:%m}/{slug}/'[m
     ARTICLE_SAVE_AS = 'posts/{date:%Y}/{date:%m}/{slug}/index.html'[m
    [32m+[m
    [32m+[m[32m# plugins[m
    [32m+[m[32m#PLUGIN_PATH = '../pelican-plugins'[m
    [32m+[m[32m#PLUGINS = ['liquid_tags.notebook', 'liquid_tags.include_code',[m
    [32m+[m[32m#           'liquid_tags.img', 'liquid_tags.video'][m
    [32m+[m
    [32m+[m[32m#CODE_DIR = 'code'[m
    [32m+[m[32m#NOTEBOOK_DIR = 'notebooks'[m
    [32m+[m[32m#EXTRA_HEADER = open('_nb_header.html').read().decode('utf-8')[m
    
    [33mcommit 29755fe4fa0613ef32fe91a4916b25dad6b58a3a[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Mon Feb 3 13:47:15 2014 +0100
    
        changed from disqus to isso
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 84d737a..0b4dd9b 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -2,7 +2,7 @@[m
     from __future__ import unicode_literals[m
     [m
     AUTHOR = 'Marvin Steadfast'[m
    [31m-SITENAME = "xsteadfastx is trying to code"[m
    [32m+[m[32mSITENAME = 'xsteadfastx is trying to code'[m
     SITEURL = 'http://code.xsteadfastx.org'[m
     TIMEZONE = "Europe/Berlin"[m
     [m
    [36m@@ -10,7 +10,8 @@[m [mTIMEZONE = "Europe/Berlin"[m
     RELATIVE_URLS = True[m
     [m
     GITHUB_URL = 'http://github.com/xsteadfastx/'[m
    [31m-DISQUS_SITENAME = "xsteadfastxistryingtocode"[m
    [32m+[m[32m#DISQUS_SITENAME = "xsteadfastxistryingtocode"[m
    [32m+[m[32mISSO_URL = 'http://comments.xsteadfastx.org'[m
     PDF_GENERATOR = False[m
     REVERSE_CATEGORY_ORDER = True[m
     LOCALE = "C"[m
    
    [33mcommit b3980480f357917b2703dc777dd79f6707045549[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Thu Jan 30 13:55:37 2014 +0100
    
        new article and added a first image to the blog
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex d16d47c..84d737a 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -31,7 +31,7 @@[m [mEXTRA_PATH_METADATA = {[m
     [m
     # static paths will be copied without parsing their contents[m
     STATIC_PATHS = [[m
    [31m-    'pictures',[m
    [32m+[m[32m    'images',[m
         #'extra/robots.txt',[m
         'extra/CNAME',[m
         ][m
    
    [33mcommit 8eed02f7318dbdac6d386f78e0680ec0a2b8286e[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Tue Jan 28 22:47:57 2014 +0100
    
        changed siteurl
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 8e06443..d16d47c 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -3,7 +3,7 @@[m [mfrom __future__ import unicode_literals[m
     [m
     AUTHOR = 'Marvin Steadfast'[m
     SITENAME = "xsteadfastx is trying to code"[m
    [31m-SITEURL = 'http://xsteadfastx.github.io/blog'[m
    [32m+[m[32mSITEURL = 'http://code.xsteadfastx.org'[m
     TIMEZONE = "Europe/Berlin"[m
     [m
     # can be useful in development, but set to False when you're ready to publish[m
    
    [33mcommit 36648232791ff7e046332ba28cfc650b0624cd2e[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Tue Jan 28 22:43:40 2014 +0100
    
        added CNAME file and article about dropbear
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex f6a5478..8e06443 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -25,13 +25,15 @@[m [mCATEGORY_FEED_RSS = 'feeds/%s.rss.xml'[m
     [m
     # path-specific metadata[m
     EXTRA_PATH_METADATA = {[m
    [31m-    'extra/robots.txt': {'path': 'robots.txt'},[m
    [32m+[m[32m    #'extra/robots.txt': {'path': 'robots.txt'},[m
    [32m+[m[32m    'extra/CNAME': {'path': 'CNAME'},[m
         }[m
     [m
     # static paths will be copied without parsing their contents[m
     STATIC_PATHS = [[m
         'pictures',[m
    [31m-    'extra/robots.txt',[m
    [32m+[m[32m    #'extra/robots.txt',[m
    [32m+[m[32m    'extra/CNAME',[m
         ][m
     [m
     # custom page generated with a jinja2 template[m
    
    [33mcommit 9e145eb7fb0c0a21df31e833e6178ce8e520f213[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Tue Jan 28 15:52:33 2014 +0100
    
        added disqus
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mindex 1a4d164..f6a5478 100644[m
    [1m--- a/pelicanconf.py[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -10,7 +10,7 @@[m [mTIMEZONE = "Europe/Berlin"[m
     RELATIVE_URLS = True[m
     [m
     GITHUB_URL = 'http://github.com/xsteadfastx/'[m
    [31m-#DISQUS_SITENAME = "blog-notmyidea"[m
    [32m+[m[32mDISQUS_SITENAME = "xsteadfastxistryingtocode"[m
     PDF_GENERATOR = False[m
     REVERSE_CATEGORY_ORDER = True[m
     LOCALE = "C"[m
    
    [33mcommit 4ce4aa135867f0508a1bb9f64f7e4fe5fb79ed57[m
    Author: Marvin Steadfast <xsteadfastx@gmail.com>
    Date:   Tue Jan 28 15:05:04 2014 +0100
    
        added first working version
    
    [1mdiff --git a/pelicanconf.py b/pelicanconf.py[m
    [1mnew file mode 100644[m
    [1mindex 0000000..1a4d164[m
    [1m--- /dev/null[m
    [1m+++ b/pelicanconf.py[m
    [36m@@ -0,0 +1,52 @@[m
    [32m+[m[32m# -*- coding: utf-8 -*-[m
    [32m+[m[32mfrom __future__ import unicode_literals[m
    [32m+[m
    [32m+[m[32mAUTHOR = 'Marvin Steadfast'[m
    [32m+[m[32mSITENAME = "xsteadfastx is trying to code"[m
    [32m+[m[32mSITEURL = 'http://xsteadfastx.github.io/blog'[m
    [32m+[m[32mTIMEZONE = "Europe/Berlin"[m
    [32m+[m
    [32m+[m[32m# can be useful in development, but set to False when you're ready to publish[m
    [32m+[m[32mRELATIVE_URLS = True[m
    [32m+[m
    [32m+[m[32mGITHUB_URL = 'http://github.com/xsteadfastx/'[m
    [32m+[m[32m#DISQUS_SITENAME = "blog-notmyidea"[m
    [32m+[m[32mPDF_GENERATOR = False[m
    [32m+[m[32mREVERSE_CATEGORY_ORDER = True[m
    [32m+[m[32mLOCALE = "C"[m
    [32m+[m[32mDEFAULT_PAGINATION = 4[m
    [32m+[m[32mDEFAULT_DATE = (2012, 3, 2, 14, 1, 1)[m
    [32m+[m
    [32m+[m[32mFEED_ALL_RSS = 'feeds/all.rss.xml'[m
    [32m+[m[32mCATEGORY_FEED_RSS = 'feeds/%s.rss.xml'[m
    [32m+[m
    [32m+[m[32m# global metadata to all the contents[m
    [32m+[m[32m#DEFAULT_METADATA = (('yeah', 'it is'),)[m
    [32m+[m
    [32m+[m[32m# path-specific metadata[m
    [32m+[m[32mEXTRA_PATH_METADATA = {[m
    [32m+[m[32m    'extra/robots.txt': {'path': 'robots.txt'},[m
    [32m+[m[32m    }[m
    [32m+[m
    [32m+[m[32m# static paths will be copied without parsing their contents[m
    [32m+[m[32mSTATIC_PATHS = [[m
    [32m+[m[32m    'pictures',[m
    [32m+[m[32m    'extra/robots.txt',[m
    [32m+[m[32m    ][m
    [32m+[m
    [32m+[m[32m# custom page generated with a jinja2 template[m
    [32m+[m[32m#TEMPLATE_PAGES = {'pages/jinja2_template.html': 'jinja2_template.html'}[m
    [32m+[m
    [32m+[m[32m# code blocks with line numbers[m
    [32m+[m[32mPYGMENTS_RST_OPTIONS = {'linenos': 'table'}[m
    [32m+[m
    [32m+[m[32m# foobar will not be used, because it's not in caps. All configuration keys[m
    [32m+[m[32m# have to be in caps[m
    [32m+[m[32m#foobar = "barbaz"[m
    [32m+[m
    [32m+[m[32mTHEME = 'themes/xsteadfastx'[m
    [32m+[m[32mOUTPUT_PATH = 'output'[m
    [32m+[m[32mPATH = 'content'[m
    [32m+[m
    [32m+[m[32mARTICLE_URL = 'posts/{date:%Y}/{date:%m}/{slug}/'[m
    [32m+[m[32mARTICLE_SAVE_AS = 'posts/{date:%Y}/{date:%m}/{slug}/index.html'[m

