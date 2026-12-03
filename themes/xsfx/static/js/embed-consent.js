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

  // Hugo's youtube shortcode sizes the frame from a padded parent and fills it
  // absolutely; wrapping that frame would give the plate a zero-height box, so
  // the parent itself becomes the plate's box.
  var wrap;
  if (getComputedStyle(frame).position === "absolute") {
    wrap = frame.parentElement;
    wrap.classList.add("embed-in");
  } else {
    wrap = document.createElement("div");
    wrap.className = "embed";
    // a player asking for width="100%" has no intrinsic width, so give the
    // wrapper the percentage instead of letting inline-block shrink to nothing
    if (/%$/.test(frame.getAttribute("width") || "")) wrap.style.width = "100%";
    frame.before(wrap);
    wrap.append(frame);
  }
  wrap.append(plate);

  // fit the wordmark to the plate: mono advances ~0.62em, so a 300px bandcamp
  // player gets a smaller one than a full-width video
  var width = frame.getBoundingClientRect().width;
  if (width) {
    var size = (width * 0.7) / (label.length * 0.62);
    plate.style.fontSize = Math.round(Math.min(38, Math.max(10, size))) + "px";
  }

  plate.addEventListener("click", function () {
    frame.title = frame.title || label;
    frame.src = src;
    delete frame.dataset.src;
    wrap.classList.add("is-loaded");
    plate.remove();
  });
});
