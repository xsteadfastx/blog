---
title: Posts
cascade:
  - build:
      # The originals never reach the deploy: the render hook only emits
      # permalinks for the resized webp variants, so with this off Hugo
      # publishes a bundle image only if something actually links to it.
      # GIF and SVG still pass through, since the hook uses their permalink.
      publishResources: false
---
