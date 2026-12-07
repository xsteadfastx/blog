/* Click a photo in a post and it opens full screen; arrow keys and swipes walk
   that post's other photos (not the whole page — a list page holds many posts).
   Native <dialog>, so Esc, focus handling and the top layer come for free — no
   library, no wrapper markup.

   ponytail: the source photos are 960px wide, so on a big monitor this upscales
   them. Re-cut the originals if that ever matters. */
(() => {
  // figure img is what the render hook emits for a markdown photo; the embed
  // posters in a post are also .e-content img and must keep their own click
  let box, big, set = [], at = 0;

  const show = (n) => {
    at = (n + set.length) % set.length;
    big.src = set[at].src;
    big.alt = set[at].alt;
    big.className = set[at].className;
  };

  // built on the first click: on a list page the articles are not all there
  // when a deferred script starts
  const open = (img) => {
    if (!box) {
      box = document.createElement('dialog');
      box.className = 'lightbox';
      big = document.createElement('img');
      box.append(big);
      document.body.append(box);
      // click the white plate around the photo, not the photo, to close
      box.addEventListener('click', (e) => { if (e.target === box) box.close(); });
    }
    set = Array.from(img.closest('article').querySelectorAll('figure img'));
    show(set.indexOf(img));
    box.showModal();
  };

  document.addEventListener('click', (e) => {
    const img = e.target.closest('.e-content figure img');
    if (img && !(box && box.open)) open(img);
  });

  document.addEventListener('keydown', (e) => {
    if (!box || !box.open) return;
    if (e.key === 'ArrowRight') show(at + 1);
    if (e.key === 'ArrowLeft') show(at - 1);
    // a modal dialog does not stop the page behind from scrolling
    if (e.key.startsWith('Arrow') || e.key === ' ') e.preventDefault();
  });

  let from = null;
  let touchStart = (e) => { from = e.touches[0].clientX; };
  let touchEnd = (e) => {
    if (from === null) return;
    const dx = e.changedTouches[0].clientX - from;
    from = null;
    if (Math.abs(dx) > 40) show(at + (dx < 0 ? 1 : -1));
  };
  document.addEventListener('touchstart', (e) => { if (box && box.open) touchStart(e); }, { passive: true });
  document.addEventListener('touchend', (e) => { if (box && box.open) touchEnd(e); }, { passive: true });
})();
