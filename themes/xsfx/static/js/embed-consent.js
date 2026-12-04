// Third-party embeds load nothing until the reader clicks.
//
// partials/article.html rewrites every external <iframe src> into
// data-src + src="about:blank", so the browser never requests soundcloud,
// bandcamp, arte & co. while the page renders. This puts a plate over the
// blank frame; clicking it hands the real URL back to the iframe.
document.querySelectorAll("iframe[data-src]").forEach(function (frame) {
  var src = frame.dataset.src;
  var name = new URL(src).hostname;
  // w.soundcloud.com reads better as soundcloud, player.vimeo.com as vimeo
  var parts = name.replace(/^(www|w|player)\./, "").split(".");
  var label = parts.length > 1 ? parts[parts.length - 2] : name;

  var plate = document.createElement("button");
  plate.type = "button";
  plate.className = "embed-plate";
  plate.setAttribute("aria-label", "Inhalt von " + label + " laden");
  plate.innerHTML =
    '<span class="embed-plate__box">' +
    '<i class="embed-plate__play" aria-hidden="true"></i>' +
    "<span></span><small>klicken zum laden</small></span>";
  plate.querySelector(".embed-plate__box > span").textContent = label;

  // a video shortcode fills the column, a bandcamp player keeps its own 300px
  var fluid =
    frame.hasAttribute("data-fluid") || /%$/.test(frame.getAttribute("width") || "");

  // a span, not a div: these frames sit inside paragraphs
  var wrap = document.createElement("span");
  wrap.className = "embed";
  if (fluid) wrap.style.width = "100%";
  frame.before(wrap);
  wrap.append(frame, plate);

  // fit the wordmark to the plate: mono advances ~0.62em, so a 300px bandcamp
  // player gets a smaller one than a full-width video
  var box = wrap.getBoundingClientRect();
  if (box.width) {
    // the label has to fit both ways: a 720x120 arte frame cannot carry the
    // same type as a 16:9 video
    var size = Math.min((box.width * 0.7) / (label.length * 0.62), box.height * 0.22);
    plate.style.fontSize = Math.round(Math.min(38, Math.max(10, size))) + "px";
  }

  // a poster made by scripts/embed-posters turns the plate into a preview; when
  // there is no file the request fails quietly and the halftone stays
  var match = src.match(/\/(?:embed|video|tracks|details)\/([A-Za-z0-9_-]+)/);
  if (match) {
    var preview = new Image();
    preview.className = "embed-plate__poster";
    preview.alt = "";
    preview.onload = function () {
      // an <img>, so the loop actually runs — a background-image does not
      plate.classList.add("embed-plate--poster");
      plate.prepend(preview);
    };
    preview.src = "/posters/" + match[1] + ".webp";
  }

  plate.addEventListener("click", function () {
    frame.title = frame.title || label;
    frame.src = src;
    delete frame.dataset.src;
    wrap.classList.add("is-loaded");
    plate.remove();
  });
});
