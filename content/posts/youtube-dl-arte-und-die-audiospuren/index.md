---
title: 'youtube-dl, Arte und die Audiospuren '
slug: 'youtube-dl-arte-und-die-audiospuren '
tags:
- youtube-dl
- arte
date: "2014-11-17T13:59:00+01:00"
author: marvin
draft: false
---

Wie kann man sich eigentlich alle runterladbaren Versionen mit [youtube-dl](http://rg3.github.io/youtube-dl/) anzeigen lassen? Es kann ja sein das nur die Hörfilm Version angezeigt werden. Dies geht ganz wunderbar wie folgt. Mit der Option `-F` gibt es eine Liste mit runterladbaren Versionen.

```bash
%%bash
youtube-dl http://www.arte.tv/guide/de/048073-000/melancholia\?autoplay\=1 -F
```

    [arte.tv:+7] 048073-000: Downloading webpage
    [arte.tv:+7] 048073-000: Downloading JSON metadata
    [info] Available formats for 048073-000_PLUS7-D:
    format code   extension resolution  note 
    RTMP_LQ_4     flv       320x200     VAAUD, Hörfilm  300k  (worst)
    RTMP_LQ_1     flv       320x200     VA, Dt. Version  300k 
    HTTP_MP4_MQ_4 mp4       720x406     VAAUD, Hörfilm  800k 
    HTTP_MP4_MQ_1 mp4       720x406     VA, Dt. Version  800k 
    RTMP_MQ_1     flv       720x406     VA, Dt. Version  800k 
    RTMP_MQ_4     flv       720x406     VAAUD, Hörfilm  800k 
    RTMP_EQ_1     flv       720x406     VA, Dt. Version 1500k 
    RTMP_EQ_4     flv       720x406     VAAUD, Hörfilm 1500k 
    HTTP_MP4_EQ_4 mp4       720x406     VAAUD, Hörfilm 1500k 
    HTTP_MP4_EQ_1 mp4       720x406     VA, Dt. Version 1500k 
    HTTP_MP4_SQ_1 mp4       1280x720    VA, Dt. Version 2200k 
    HTTP_MP4_SQ_4 mp4       1280x720    VAAUD, Hörfilm 2200k 
    RTMP_SQ_1     flv       1280x720    VA, Dt. Version 2200k 
    RTMP_SQ_4     flv       1280x720    VAAUD, Hörfilm 2200k  (best)

youtube-dl markiert den Hörfilm als "best". Dies ist natürlich nicht immer das was man haben möchte. Vielleicht soll es ja eine andere Auflösung sein oder auch Audiospur. Das kann man wie folgt definieren:

```bash
%%bash
youtube-dl http://www.arte.tv/guide/de/048073-000/melancholia\?autoplay\=1 -f 'HTTP_MP4_MQ_1'
```

    [arte.tv:+7] 048073-000: Downloading webpage
    [arte.tv:+7] 048073-000: Downloading JSON metadata
    [download] Destination: Melancholia-048073-000_PLUS7-D.mp4
    
[download]   0.0% of 787.64MiB at     ---b/s ETA Unknown ETA
[download]   0.0% of 787.64MiB at  1.59MiB/s ETA 08:17
[download]   0.0% of 787.64MiB at  1.24MiB/s ETA 10:38
[download]   0.0% of 787.64MiB at 323.33KiB/s ETA 41:35
[download]   0.0% of 787.64MiB at 547.15KiB/s ETA 24:34
[download]   0.0% of 787.64MiB at 583.87KiB/s ETA 23:01
[download]   0.0% of 787.64MiB at 779.40KiB/s ETA 17:14
[download]   0.0% of 787.64MiB at  1.09MiB/s ETA 12:00
[download]   0.1% of 787.64MiB at  1.07MiB/s ETA 12:15
[download]   0.1% of 787.64MiB at  1.34MiB/s ETA 09:49
[download]   0.3% of 787.64MiB at  1.35MiB/s ETA 09:40
[download]   0.4% of 787.64MiB at  1.45MiB/s ETA 09:01
[download]   0.6% of 787.64MiB at  1.51MiB/s ETA 08:36
[download]   0.9% of 787.64MiB at  1.58MiB/s ETA 08:13
[download]   1.1% of 787.64MiB at  1.63MiB/s ETA 07:57
[download]   1.3% of 787.64MiB at  1.67MiB/s ETA 07:45
[download]   1.6% of 787.64MiB at  1.70MiB/s ETA 07:36
[download]   1.8% of 787.64MiB at  1.39MiB/s ETA 09:14
[download]   1.9% of 787.64MiB at  1.41MiB/s ETA 09:06
[download]   2.2% of 787.64MiB at  1.45MiB/s ETA 08:50
[download]   2.4% of 787.64MiB at  1.48MiB/s ETA 08:37
[download]   2.7% of 787.64MiB at  1.51MiB/s ETA 08:26
[download]   2.9% of 787.64MiB at  1.54MiB/s ETA 08:17
[download]   3.1% of 787.64MiB at  1.56MiB/s ETA 08:09
[download]   3.4% of 787.64MiB at  1.58MiB/s ETA 08:02
[download]   3.6% of 787.64MiB at  1.59MiB/s ETA 07:55
[download]   3.9% of 787.64MiB at  1.59MiB/s ETA 07:55
[download]   4.1% of 787.64MiB at  1.60MiB/s ETA 07:52
[download]   4.3% of 787.64MiB at  1.61MiB/s ETA 07:48
[download]   4.5% of 787.64MiB at  1.62MiB/s ETA 07:43
[download]   4.8% of 787.64MiB at  1.63MiB/s ETA 07:39
[download]   5.0% of 787.64MiB at  1.64MiB/s ETA 07:35
[download]   5.3% of 787.64MiB at  1.65MiB/s ETA 07:32
[download]   5.5% of 787.64MiB at  1.66MiB/s ETA 07:28
[download]   5.8% of 787.64MiB at  1.66MiB/s ETA 07:25
[download]   6.0% of 787.64MiB at  1.67MiB/s ETA 07:23
[download]   6.2% of 787.64MiB at  1.68MiB/s ETA 07:20
[download]   6.5% of 787.64MiB at  1.68MiB/s ETA 07:17
[download]   6.7% of 787.64MiB at  1.69MiB/s ETA 07:14
[download]   7.0% of 787.64MiB at  1.69MiB/s ETA 07:12
[download]   7.2% of 787.64MiB at  1.69MiB/s ETA 07:11
[download]   7.4% of 787.64MiB at  1.68MiB/s ETA 07:13
[download]   7.6% of 787.64MiB at  1.68MiB/s ETA 07:12
[download]   7.8% of 787.64MiB at  1.68MiB/s ETA 07:11
[download]   8.0% of 787.64MiB at  1.69MiB/s ETA 07:09
[download]   8.3% of 787.64MiB at  1.69MiB/s ETA 07:07
[download]   8.5% of 787.64MiB at  1.69MiB/s ETA 07:06
[download]   8.7% of 787.64MiB at  1.70MiB/s ETA 07:03
[download]   9.0% of 787.64MiB at  1.70MiB/s ETA 07:01
[download]   9.2% of 787.64MiB at  1.70MiB/s ETA 06:59
[download]   9.5% of 787.64MiB at  1.71MiB/s ETA 06:57
[download]   9.7% of 787.64MiB at  1.71MiB/s ETA 06:55
[download]  10.0% of 787.64MiB at  1.71MiB/s ETA 06:53
[download]  10.2% of 787.64MiB at  1.72MiB/s ETA 06:51
[download]  10.4% of 787.64MiB at  1.72MiB/s ETA 06:49
[download]  10.7% of 787.64MiB at  1.72MiB/s ETA 06:48
[download]  10.9% of 787.64MiB at  1.73MiB/s ETA 06:46
[download]  11.2% of 787.64MiB at  1.73MiB/s ETA 06:44
[download]  11.4% of 787.64MiB at  1.73MiB/s ETA 06:43
[download]  11.7% of 787.64MiB at  1.73MiB/s ETA 06:41
[download]  11.9% of 787.64MiB at  1.74MiB/s ETA 06:39
[download]  12.1% of 787.64MiB at  1.74MiB/s ETA 06:38
[download]  12.4% of 787.64MiB at  1.74MiB/s ETA 06:36
[download]  12.6% of 787.64MiB at  1.74MiB/s ETA 06:35
[download]  12.9% of 787.64MiB at  1.74MiB/s ETA 06:33
[download]  13.1% of 787.64MiB at  1.74MiB/s ETA 06:32
[download]  13.3% of 787.64MiB at  1.75MiB/s ETA 06:31
[download]  13.6% of 787.64MiB at  1.75MiB/s ETA 06:29
[download]  13.8% of 787.64MiB at  1.75MiB/s ETA 06:28
[download]  14.0% of 787.64MiB at  1.75MiB/s ETA 06:26
[download]  14.3% of 787.64MiB at  1.75MiB/s ETA 06:25
[download]  14.5% of 787.64MiB at  1.75MiB/s ETA 06:23
[download]  14.8% of 787.64MiB at  1.76MiB/s ETA 06:22
[download]  15.0% of 787.64MiB at  1.76MiB/s ETA 06:21
[download]  15.2% of 787.64MiB at  1.76MiB/s ETA 06:19
[download]  15.5% of 787.64MiB at  1.76MiB/s ETA 06:18
[download]  15.7% of 787.64MiB at  1.76MiB/s ETA 06:17
[download]  16.0% of 787.64MiB at  1.76MiB/s ETA 06:15
[download]  16.2% of 787.64MiB at  1.76MiB/s ETA 06:14
[download]  16.5% of 787.64MiB at  1.76MiB/s ETA 06:12
[download]  16.7% of 787.64MiB at  1.77MiB/s ETA 06:11
[download]  16.9% of 787.64MiB at  1.77MiB/s ETA 06:10
[download]  17.2% of 787.64MiB at  1.77MiB/s ETA 06:08
[download]  17.4% of 787.64MiB at  1.77MiB/s ETA 06:07
[download]  17.7% of 787.64MiB at  1.77MiB/s ETA 06:06
[download]  17.9% of 787.64MiB at  1.77MiB/s ETA 06:05
[download]  18.1% of 787.64MiB at  1.77MiB/s ETA 06:03
[download]  18.4% of 787.64MiB at  1.77MiB/s ETA 06:02
[download]  18.6% of 787.64MiB at  1.78MiB/s ETA 06:01
[download]  18.9% of 787.64MiB at  1.78MiB/s ETA 05:59
[download]  19.1% of 787.64MiB at  1.78MiB/s ETA 05:58
[download]  19.4% of 787.64MiB at  1.78MiB/s ETA 05:57
[download]  19.6% of 787.64MiB at  1.78MiB/s ETA 05:55
[download]  19.8% of 787.64MiB at  1.78MiB/s ETA 05:54
[download]  20.1% of 787.64MiB at  1.78MiB/s ETA 05:53
[download]  20.3% of 787.64MiB at  1.78MiB/s ETA 05:52
[download]  20.6% of 787.64MiB at  1.78MiB/s ETA 05:51
[download]  20.8% of 787.64MiB at  1.78MiB/s ETA 05:49
[download]  21.0% of 787.64MiB at  1.78MiB/s ETA 05:48
[download]  21.3% of 787.64MiB at  1.78MiB/s ETA 05:47
[download]  21.5% of 787.64MiB at  1.78MiB/s ETA 05:46
[download]  21.8% of 787.64MiB at  1.79MiB/s ETA 05:45
[download]  22.0% of 787.64MiB at  1.79MiB/s ETA 05:43
[download]  22.2% of 787.64MiB at  1.79MiB/s ETA 05:42
[download]  22.5% of 787.64MiB at  1.79MiB/s ETA 05:41
[download]  22.7% of 787.64MiB at  1.79MiB/s ETA 05:40
[download]  23.0% of 787.64MiB at  1.79MiB/s ETA 05:39
[download]  23.2% of 787.64MiB at  1.79MiB/s ETA 05:37
[download]  23.5% of 787.64MiB at  1.79MiB/s ETA 05:36
[download]  23.7% of 787.64MiB at  1.79MiB/s ETA 05:36
[download]  23.9% of 787.64MiB at  1.78MiB/s ETA 05:36
[download]  24.1% of 787.64MiB at  1.78MiB/s ETA 05:35
[download]  24.3% of 787.64MiB at  1.78MiB/s ETA 05:35
[download]  24.5% of 787.64MiB at  1.78MiB/s ETA 05:34
[download]  24.7% of 787.64MiB at  1.78MiB/s ETA 05:33
[download]  24.9% of 787.64MiB at  1.78MiB/s ETA 05:32
[download]  25.2% of 787.64MiB at  1.78MiB/s ETA 05:31
[download]  25.4% of 787.64MiB at  1.78MiB/s ETA 05:30
[download]  25.6% of 787.64MiB at  1.77MiB/s ETA 05:30
[download]  25.8% of 787.64MiB at  1.77MiB/s ETA 05:29
[download]  26.0% of 787.64MiB at  1.77MiB/s ETA 05:28
[download]  26.3% of 787.64MiB at  1.77MiB/s ETA 05:27
[download]  26.5% of 787.64MiB at  1.77MiB/s ETA 05:26
[download]  26.8% of 787.64MiB at  1.77MiB/s ETA 05:25
[download]  27.0% of 787.64MiB at  1.77MiB/s ETA 05:23
[download]  27.2% of 787.64MiB at  1.78MiB/s ETA 05:22
[download]  27.5% of 787.64MiB at  1.78MiB/s ETA 05:21
[download]  27.7% of 787.64MiB at  1.78MiB/s ETA 05:20
[download]  28.0% of 787.64MiB at  1.78MiB/s ETA 05:19
[download]  28.2% of 787.64MiB at  1.78MiB/s ETA 05:18
[download]  28.4% of 787.64MiB at  1.78MiB/s ETA 05:17
[download]  28.7% of 787.64MiB at  1.78MiB/s ETA 05:15
[download]  28.9% of 787.64MiB at  1.78MiB/s ETA 05:14
[download]  29.2% of 787.64MiB at  1.78MiB/s ETA 05:13
[download]  29.4% of 787.64MiB at  1.78MiB/s ETA 05:12
[download]  29.6% of 787.64MiB at  1.78MiB/s ETA 05:11
[download]  29.9% of 787.64MiB at  1.78MiB/s ETA 05:10
[download]  30.1% of 787.64MiB at  1.78MiB/s ETA 05:09
[download]  30.3% of 787.64MiB at  1.78MiB/s ETA 05:08
[download]  30.5% of 787.64MiB at  1.78MiB/s ETA 05:07
[download]  30.8% of 787.64MiB at  1.78MiB/s ETA 05:06
[download]  31.0% of 787.64MiB at  1.78MiB/s ETA 05:05
[download]  31.2% of 787.64MiB at  1.78MiB/s ETA 05:04
[download]  31.5% of 787.64MiB at  1.78MiB/s ETA 05:03
[download]  31.7% of 787.64MiB at  1.78MiB/s ETA 05:02
[download]  32.0% of 787.64MiB at  1.78MiB/s ETA 05:01
[download]  32.2% of 787.64MiB at  1.78MiB/s ETA 05:00
[download]  32.4% of 787.64MiB at  1.78MiB/s ETA 04:59
[download]  32.7% of 787.64MiB at  1.78MiB/s ETA 04:58
[download]  32.9% of 787.64MiB at  1.78MiB/s ETA 04:56
[download]  33.1% of 787.64MiB at  1.78MiB/s ETA 04:55
[download]  33.4% of 787.64MiB at  1.78MiB/s ETA 04:54
[download]  33.6% of 787.64MiB at  1.78MiB/s ETA 04:53
[download]  33.9% of 787.64MiB at  1.78MiB/s ETA 04:52
[download]  34.1% of 787.64MiB at  1.78MiB/s ETA 04:51
[download]  34.3% of 787.64MiB at  1.78MiB/s ETA 04:50
[download]  34.6% of 787.64MiB at  1.78MiB/s ETA 04:48
[download]  34.8% of 787.64MiB at  1.78MiB/s ETA 04:47
[download]  35.1% of 787.64MiB at  1.78MiB/s ETA 04:46
[download]  35.3% of 787.64MiB at  1.79MiB/s ETA 04:45
[download]  35.6% of 787.64MiB at  1.79MiB/s ETA 04:44
[download]  35.8% of 787.64MiB at  1.79MiB/s ETA 04:43
[download]  36.0% of 787.64MiB at  1.79MiB/s ETA 04:41
[download]  36.3% of 787.64MiB at  1.79MiB/s ETA 04:40
[download]  36.5% of 787.64MiB at  1.79MiB/s ETA 04:39
[download]  36.8% of 787.64MiB at  1.79MiB/s ETA 04:38
[download]  37.0% of 787.64MiB at  1.79MiB/s ETA 04:37
[download]  37.2% of 787.64MiB at  1.78MiB/s ETA 04:37
[download]  37.4% of 787.64MiB at  1.78MiB/s ETA 04:36
[download]  37.6% of 787.64MiB at  1.78MiB/s ETA 04:35
[download]  37.8% of 787.64MiB at  1.78MiB/s ETA 04:34
[download]  38.0% of 787.64MiB at  1.78MiB/s ETA 04:33
[download]  38.3% of 787.64MiB at  1.78MiB/s ETA 04:32
[download]  38.5% of 787.64MiB at  1.78MiB/s ETA 04:31
[download]  38.7% of 787.64MiB at  1.78MiB/s ETA 04:31
[download]  38.9% of 787.64MiB at  1.78MiB/s ETA 04:30
[download]  39.2% of 787.64MiB at  1.78MiB/s ETA 04:28
[download]  39.4% of 787.64MiB at  1.78MiB/s ETA 04:27
[download]  39.7% of 787.64MiB at  1.78MiB/s ETA 04:26
[download]  39.9% of 787.64MiB at  1.78MiB/s ETA 04:25
[download]  40.2% of 787.64MiB at  1.78MiB/s ETA 04:24
[download]  40.4% of 787.64MiB at  1.78MiB/s ETA 04:23
[download]  40.6% of 787.64MiB at  1.78MiB/s ETA 04:22
[download]  40.9% of 787.64MiB at  1.78MiB/s ETA 04:21
[download]  41.1% of 787.64MiB at  1.78MiB/s ETA 04:19
[download]  41.4% of 787.64MiB at  1.78MiB/s ETA 04:18
[download]  41.6% of 787.64MiB at  1.78MiB/s ETA 04:17
[download]  41.8% of 787.64MiB at  1.79MiB/s ETA 04:16
[download]  42.1% of 787.64MiB at  1.79MiB/s ETA 04:15
[download]  42.3% of 787.64MiB at  1.79MiB/s ETA 04:14
[download]  42.6% of 787.64MiB at  1.79MiB/s ETA 04:13
[download]  42.8% of 787.64MiB at  1.79MiB/s ETA 04:12
[download]  43.0% of 787.64MiB at  1.79MiB/s ETA 04:11
[download]  43.3% of 787.64MiB at  1.79MiB/s ETA 04:09
[download]  43.5% of 787.64MiB at  1.79MiB/s ETA 04:08
[download]  43.8% of 787.64MiB at  1.79MiB/s ETA 04:07
[download]  44.0% of 787.64MiB at  1.79MiB/s ETA 04:06
[download]  44.3% of 787.64MiB at  1.79MiB/s ETA 04:05
[download]  44.5% of 787.64MiB at  1.79MiB/s ETA 04:04
[download]  44.7% of 787.64MiB at  1.79MiB/s ETA 04:03
[download]  45.0% of 787.64MiB at  1.79MiB/s ETA 04:02
[download]  45.2% of 787.64MiB at  1.79MiB/s ETA 04:00
[download]  45.5% of 787.64MiB at  1.79MiB/s ETA 03:59
[download]  45.7% of 787.64MiB at  1.79MiB/s ETA 03:58
[download]  45.9% of 787.64MiB at  1.79MiB/s ETA 03:57
[download]  46.2% of 787.64MiB at  1.79MiB/s ETA 03:56
[download]  46.4% of 787.64MiB at  1.79MiB/s ETA 03:55
[download]  46.7% of 787.64MiB at  1.79MiB/s ETA 03:54
[download]  46.9% of 787.64MiB at  1.31MiB/s ETA 05:18
[download]  47.0% of 787.64MiB at  1.31MiB/s ETA 05:18
[download]  47.1% of 787.64MiB at  1.31MiB/s ETA 05:18
[download]  47.2% of 787.64MiB at  1.31MiB/s ETA 05:17
[download]  47.4% of 787.64MiB at  1.31MiB/s ETA 05:16
[download]  47.6% of 787.64MiB at  1.31MiB/s ETA 05:15
[download]  47.8% of 787.64MiB at  1.31MiB/s ETA 05:14
[download]  48.0% of 787.64MiB at  1.31MiB/s ETA 05:12
[download]  48.1% of 787.64MiB at  1.31MiB/s ETA 05:11
[download]  48.3% of 787.64MiB at  1.31MiB/s ETA 05:10
[download]  48.6% of 787.64MiB at  1.31MiB/s ETA 05:08
[download]  48.8% of 787.64MiB at  1.32MiB/s ETA 05:06
[download]  49.0% of 787.64MiB at  1.32MiB/s ETA 05:04
[download]  49.3% of 787.64MiB at  1.32MiB/s ETA 05:02
[download]  49.5% of 787.64MiB at  1.32MiB/s ETA 05:01
[download]  49.7% of 787.64MiB at  1.32MiB/s ETA 04:59
[download]  50.0% of 787.64MiB at  1.32MiB/s ETA 04:57
[download]  50.2% of 787.64MiB at  1.33MiB/s ETA 04:55
[download]  50.5% of 787.64MiB at  1.33MiB/s ETA 04:53
[download]  50.7% of 787.64MiB at  1.33MiB/s ETA 04:52
[download]  50.9% of 787.64MiB at  1.33MiB/s ETA 04:50
[download]  51.2% of 787.64MiB at  1.33MiB/s ETA 04:48
[download]  51.4% of 787.64MiB at  1.33MiB/s ETA 04:46
[download]  51.6% of 787.64MiB at  1.34MiB/s ETA 04:44
[download]  51.9% of 787.64MiB at  1.34MiB/s ETA 04:43
[download]  52.1% of 787.64MiB at  1.34MiB/s ETA 04:41
[download]  52.4% of 787.64MiB at  1.34MiB/s ETA 04:39
[download]  52.6% of 787.64MiB at  1.34MiB/s ETA 04:38
[download]  52.8% of 787.64MiB at  1.34MiB/s ETA 04:37
[download]  52.9% of 787.64MiB at  1.34MiB/s ETA 04:37
[download]  53.1% of 787.64MiB at  1.34MiB/s ETA 04:35
[download]  53.3% of 787.64MiB at  1.34MiB/s ETA 04:33
[download]  53.6% of 787.64MiB at  1.34MiB/s ETA 04:32
[download]  53.8% of 787.64MiB at  1.35MiB/s ETA 04:30
[download]  54.1% of 787.64MiB at  1.35MiB/s ETA 04:28
[download]  54.3% of 787.64MiB at  1.35MiB/s ETA 04:26
[download]  54.5% of 787.64MiB at  1.35MiB/s ETA 04:25
[download]  54.8% of 787.64MiB at  1.35MiB/s ETA 04:23
[download]  55.0% of 787.64MiB at  1.35MiB/s ETA 04:21
[download]  55.3% of 787.64MiB at  1.35MiB/s ETA 04:20
[download]  55.5% of 787.64MiB at  1.36MiB/s ETA 04:18
[download]  55.7% of 787.64MiB at  1.36MiB/s ETA 04:16
[download]  56.0% of 787.64MiB at  1.36MiB/s ETA 04:15
[download]  56.2% of 787.64MiB at  1.36MiB/s ETA 04:13
[download]  56.5% of 787.64MiB at  1.36MiB/s ETA 04:11
[download]  56.7% of 787.64MiB at  1.36MiB/s ETA 04:10
[download]  56.9% of 787.64MiB at  1.37MiB/s ETA 04:08
[download]  57.2% of 787.64MiB at  1.37MiB/s ETA 04:06
[download]  57.4% of 787.64MiB at  1.37MiB/s ETA 04:05
[download]  57.6% of 787.64MiB at  1.37MiB/s ETA 04:03
[download]  57.8% of 787.64MiB at  1.37MiB/s ETA 04:02
[download]  58.1% of 787.64MiB at  1.37MiB/s ETA 04:00
[download]  58.3% of 787.64MiB at  1.37MiB/s ETA 03:59
[download]  58.6% of 787.64MiB at  1.37MiB/s ETA 03:57
[download]  58.8% of 787.64MiB at  1.37MiB/s ETA 03:56
[download]  59.0% of 787.64MiB at  1.38MiB/s ETA 03:54
[download]  59.2% of 787.64MiB at  1.38MiB/s ETA 03:53
[download]  59.5% of 787.64MiB at  1.38MiB/s ETA 03:51
[download]  59.7% of 787.64MiB at  1.38MiB/s ETA 03:49
[download]  60.0% of 787.64MiB at  1.38MiB/s ETA 03:48
[download]  60.2% of 787.64MiB at  1.38MiB/s ETA 03:46
[download]  60.4% of 787.64MiB at  1.38MiB/s ETA 03:45
[download]  60.7% of 787.64MiB at  1.39MiB/s ETA 03:43
[download]  60.9% of 787.64MiB at  1.39MiB/s ETA 03:41
[download]  61.2% of 787.64MiB at  1.39MiB/s ETA 03:40
[download]  61.4% of 787.64MiB at  1.39MiB/s ETA 03:38
[download]  61.6% of 787.64MiB at  1.39MiB/s ETA 03:37
[download]  61.9% of 787.64MiB at  1.39MiB/s ETA 03:35
[download]  62.1% of 787.64MiB at  1.39MiB/s ETA 03:33
[download]  62.4% of 787.64MiB at  1.40MiB/s ETA 03:32
[download]  62.6% of 787.64MiB at  1.40MiB/s ETA 03:30
[download]  62.9% of 787.64MiB at  1.40MiB/s ETA 03:29
[download]  63.1% of 787.64MiB at  1.40MiB/s ETA 03:27
[download]  63.3% of 787.64MiB at  1.40MiB/s ETA 03:26
[download]  63.6% of 787.64MiB at  1.40MiB/s ETA 03:24
[download]  63.8% of 787.64MiB at  1.40MiB/s ETA 03:23
[download]  64.0% of 787.64MiB at  1.40MiB/s ETA 03:22
[download]  64.2% of 787.64MiB at  1.40MiB/s ETA 03:20
[download]  64.5% of 787.64MiB at  1.41MiB/s ETA 03:19
[download]  64.7% of 787.64MiB at  1.41MiB/s ETA 03:17
[download]  64.9% of 787.64MiB at  1.41MiB/s ETA 03:16
[download]  65.2% of 787.64MiB at  1.41MiB/s ETA 03:14
[download]  65.4% of 787.64MiB at  1.41MiB/s ETA 03:13
[download]  65.6% of 787.64MiB at  1.41MiB/s ETA 03:11
[download]  65.9% of 787.64MiB at  1.41MiB/s ETA 03:10
[download]  66.1% of 787.64MiB at  1.41MiB/s ETA 03:08
[download]  66.4% of 787.64MiB at  1.41MiB/s ETA 03:07
[download]  66.6% of 787.64MiB at  1.42MiB/s ETA 03:05
[download]  66.9% of 787.64MiB at  1.42MiB/s ETA 03:04
[download]  67.1% of 787.64MiB at  1.42MiB/s ETA 03:02
[download]  67.3% of 787.64MiB at  1.42MiB/s ETA 03:01
[download]  67.6% of 787.64MiB at  1.42MiB/s ETA 02:59
[download]  67.8% of 787.64MiB at  1.42MiB/s ETA 02:58
[download]  68.1% of 787.64MiB at  1.42MiB/s ETA 02:56
[download]  68.3% of 787.64MiB at  1.42MiB/s ETA 02:55
[download]  68.5% of 787.64MiB at  1.43MiB/s ETA 02:53
[download]  68.8% of 787.64MiB at  1.43MiB/s ETA 02:52
[download]  69.0% of 787.64MiB at  1.43MiB/s ETA 02:50
[download]  69.3% of 787.64MiB at  1.43MiB/s ETA 02:49
[download]  69.5% of 787.64MiB at  1.43MiB/s ETA 02:48
[download]  69.7% of 787.64MiB at  1.43MiB/s ETA 02:46
[download]  70.0% of 787.64MiB at  1.43MiB/s ETA 02:45
[download]  70.2% of 787.64MiB at  1.43MiB/s ETA 02:43
[download]  70.5% of 787.64MiB at  1.43MiB/s ETA 02:42
[download]  70.7% of 787.64MiB at  1.44MiB/s ETA 02:40
[download]  70.9% of 787.64MiB at  1.44MiB/s ETA 02:39
[download]  71.2% of 787.64MiB at  1.44MiB/s ETA 02:37
[download]  71.4% of 787.64MiB at  1.44MiB/s ETA 02:36
[download]  71.7% of 787.64MiB at  1.44MiB/s ETA 02:35
[download]  71.9% of 787.64MiB at  1.44MiB/s ETA 02:33
[download]  72.1% of 787.64MiB at  1.44MiB/s ETA 02:32
[download]  72.4% of 787.64MiB at  1.44MiB/s ETA 02:30
[download]  72.6% of 787.64MiB at  1.44MiB/s ETA 02:29
[download]  72.9% of 787.64MiB at  1.44MiB/s ETA 02:27
[download]  73.1% of 787.64MiB at  1.45MiB/s ETA 02:26
[download]  73.4% of 787.64MiB at  1.45MiB/s ETA 02:25
[download]  73.6% of 787.64MiB at  1.45MiB/s ETA 02:23
[download]  73.8% of 787.64MiB at  1.45MiB/s ETA 02:22
[download]  74.1% of 787.64MiB at  1.45MiB/s ETA 02:20
[download]  74.3% of 787.64MiB at  1.45MiB/s ETA 02:19
[download]  74.6% of 787.64MiB at  1.45MiB/s ETA 02:17
[download]  74.8% of 787.64MiB at  1.45MiB/s ETA 02:16
[download]  75.1% of 787.64MiB at  1.45MiB/s ETA 02:15
[download]  75.3% of 787.64MiB at  1.46MiB/s ETA 02:13
[download]  75.5% of 787.64MiB at  1.46MiB/s ETA 02:12
[download]  75.8% of 787.64MiB at  1.46MiB/s ETA 02:10
[download]  76.0% of 787.64MiB at  1.46MiB/s ETA 02:09
[download]  76.3% of 787.64MiB at  1.46MiB/s ETA 02:08
[download]  76.5% of 787.64MiB at  1.46MiB/s ETA 02:06
[download]  76.8% of 787.64MiB at  1.46MiB/s ETA 02:05
[download]  77.0% of 787.64MiB at  1.46MiB/s ETA 02:03
[download]  77.2% of 787.64MiB at  1.46MiB/s ETA 02:02
[download]  77.5% of 787.64MiB at  1.46MiB/s ETA 02:01
[download]  77.7% of 787.64MiB at  1.47MiB/s ETA 01:59
[download]  78.0% of 787.64MiB at  1.47MiB/s ETA 01:58
[download]  78.2% of 787.64MiB at  1.47MiB/s ETA 01:56
[download]  78.5% of 787.64MiB at  1.47MiB/s ETA 01:55
[download]  78.7% of 787.64MiB at  1.47MiB/s ETA 01:54
[download]  78.9% of 787.64MiB at  1.47MiB/s ETA 01:52
[download]  79.2% of 787.64MiB at  1.47MiB/s ETA 01:51
[download]  79.4% of 787.64MiB at  1.47MiB/s ETA 01:50
[download]  79.7% of 787.64MiB at  1.47MiB/s ETA 01:48
[download]  79.9% of 787.64MiB at  1.47MiB/s ETA 01:47
[download]  80.1% of 787.64MiB at  1.47MiB/s ETA 01:46
[download]  80.3% of 787.64MiB at  1.47MiB/s ETA 01:44
[download]  80.6% of 787.64MiB at  1.48MiB/s ETA 01:43
[download]  80.8% of 787.64MiB at  1.48MiB/s ETA 01:42
[download]  81.1% of 787.64MiB at  1.48MiB/s ETA 01:40
[download]  81.3% of 787.64MiB at  1.48MiB/s ETA 01:39
[download]  81.6% of 787.64MiB at  1.48MiB/s ETA 01:38
[download]  81.8% of 787.64MiB at  1.48MiB/s ETA 01:36
[download]  82.0% of 787.64MiB at  1.48MiB/s ETA 01:35
[download]  82.3% of 787.64MiB at  1.48MiB/s ETA 01:34
[download]  82.5% of 787.64MiB at  1.48MiB/s ETA 01:32
[download]  82.8% of 787.64MiB at  1.48MiB/s ETA 01:31
[download]  83.0% of 787.64MiB at  1.48MiB/s ETA 01:30
[download]  83.3% of 787.64MiB at  1.49MiB/s ETA 01:28
[download]  83.5% of 787.64MiB at  1.49MiB/s ETA 01:27
[download]  83.7% of 787.64MiB at  1.49MiB/s ETA 01:26
[download]  84.0% of 787.64MiB at  1.49MiB/s ETA 01:24
[download]  84.2% of 787.64MiB at  1.49MiB/s ETA 01:23
[download]  84.5% of 787.64MiB at  1.49MiB/s ETA 01:22
[download]  84.7% of 787.64MiB at  1.49MiB/s ETA 01:20
[download]  84.9% of 787.64MiB at  1.49MiB/s ETA 01:19
[download]  85.2% of 787.64MiB at  1.49MiB/s ETA 01:18
[download]  85.4% of 787.64MiB at  1.49MiB/s ETA 01:16
[download]  85.7% of 787.64MiB at  1.49MiB/s ETA 01:15
[download]  85.9% of 787.64MiB at  1.49MiB/s ETA 01:14
[download]  86.1% of 787.64MiB at  1.50MiB/s ETA 01:12
[download]  86.4% of 787.64MiB at  1.50MiB/s ETA 01:11
[download]  86.6% of 787.64MiB at  1.50MiB/s ETA 01:10
[download]  86.9% of 787.64MiB at  1.50MiB/s ETA 01:09
[download]  87.1% of 787.64MiB at  1.50MiB/s ETA 01:07
[download]  87.3% of 787.64MiB at  1.50MiB/s ETA 01:06
[download]  87.5% of 787.64MiB at  1.50MiB/s ETA 01:05
[download]  87.7% of 787.64MiB at  1.50MiB/s ETA 01:04
[download]  87.9% of 787.64MiB at  1.50MiB/s ETA 01:03
[download]  88.0% of 787.64MiB at  1.50MiB/s ETA 01:03
[download]  88.2% of 787.64MiB at  1.50MiB/s ETA 01:02
[download]  88.4% of 787.64MiB at  1.50MiB/s ETA 01:01
[download]  88.6% of 787.64MiB at  1.50MiB/s ETA 01:00
[download]  88.8% of 787.64MiB at  1.50MiB/s ETA 00:59
[download]  89.0% of 787.64MiB at  1.50MiB/s ETA 00:57
[download]  89.2% of 787.64MiB at  1.50MiB/s ETA 00:56
[download]  89.5% of 787.64MiB at  1.50MiB/s ETA 00:55
[download]  89.7% of 787.64MiB at  1.50MiB/s ETA 00:54
[download]  90.0% of 787.64MiB at  1.50MiB/s ETA 00:52
[download]  90.2% of 787.64MiB at  1.50MiB/s ETA 00:51
[download]  90.4% of 787.64MiB at  1.50MiB/s ETA 00:50
[download]  90.7% of 787.64MiB at  1.50MiB/s ETA 00:48
[download]  90.9% of 787.64MiB at  1.50MiB/s ETA 00:47
[download]  91.2% of 787.64MiB at  1.50MiB/s ETA 00:46
[download]  91.4% of 787.64MiB at  1.50MiB/s ETA 00:44
[download]  91.7% of 787.64MiB at  1.51MiB/s ETA 00:43
[download]  91.9% of 787.64MiB at  1.51MiB/s ETA 00:42
[download]  92.1% of 787.64MiB at  1.51MiB/s ETA 00:41
[download]  92.3% of 787.64MiB at  1.51MiB/s ETA 00:39
[download]  92.6% of 787.64MiB at  1.51MiB/s ETA 00:38
[download]  92.8% of 787.64MiB at  1.51MiB/s ETA 00:37
[download]  93.1% of 787.64MiB at  1.51MiB/s ETA 00:36
[download]  93.3% of 787.64MiB at  1.51MiB/s ETA 00:34
[download]  93.5% of 787.64MiB at  1.51MiB/s ETA 00:33
[download]  93.8% of 787.64MiB at  1.51MiB/s ETA 00:32
[download]  94.0% of 787.64MiB at  1.51MiB/s ETA 00:31
[download]  94.3% of 787.64MiB at  1.51MiB/s ETA 00:29
[download]  94.5% of 787.64MiB at  1.51MiB/s ETA 00:28
[download]  94.7% of 787.64MiB at  1.51MiB/s ETA 00:27
[download]  95.0% of 787.64MiB at  1.51MiB/s ETA 00:26
[download]  95.2% of 787.64MiB at  1.52MiB/s ETA 00:24
[download]  95.5% of 787.64MiB at  1.52MiB/s ETA 00:23
[download]  95.7% of 787.64MiB at  1.52MiB/s ETA 00:22
[download]  96.0% of 787.64MiB at  1.52MiB/s ETA 00:21
[download]  96.2% of 787.64MiB at  1.52MiB/s ETA 00:19
[download]  96.4% of 787.64MiB at  1.52MiB/s ETA 00:18
[download]  96.7% of 787.64MiB at  1.52MiB/s ETA 00:17
[download]  96.9% of 787.64MiB at  1.52MiB/s ETA 00:15
[download]  97.2% of 787.64MiB at  1.52MiB/s ETA 00:14
[download]  97.4% of 787.64MiB at  1.52MiB/s ETA 00:13
[download]  97.6% of 787.64MiB at  1.52MiB/s ETA 00:12
[download]  97.9% of 787.64MiB at  1.52MiB/s ETA 00:10
[download]  98.1% of 787.64MiB at  1.52MiB/s ETA 00:09
[download]  98.4% of 787.64MiB at  1.52MiB/s ETA 00:08
[download]  98.6% of 787.64MiB at  1.53MiB/s ETA 00:07
[download]  98.9% of 787.64MiB at  1.53MiB/s ETA 00:05
[download]  99.1% of 787.64MiB at  1.53MiB/s ETA 00:04
[download]  99.3% of 787.64MiB at  1.53MiB/s ETA 00:03
[download]  99.6% of 787.64MiB at  1.53MiB/s ETA 00:02
[download]  99.8% of 787.64MiB at  1.53MiB/s ETA 00:00
[download] 100.0% of 787.64MiB at  1.53MiB/s ETA 00:00
[download] 100% of 787.64MiB in 08:35

Zack feddich! Das ist natürlich nur alles theoretisch und so. Keiner sollte das deutsche Copyright umgehen und solche bösen Sachen. Ist klar ne???1!!!einself
