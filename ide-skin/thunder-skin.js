// Thunder Theme (Zenitsu) — UI Skin enhancer (Trusted-Types safe).
// The look itself lives in thunder-skin.css; this file only adds the small
// "⚡ Thunder Theme" status bar label and a document hook class.
//
// The two constants below are the default label + Codicon icon name. The root
// installer (install.ps1) rewrites them in the installed copy from
// theme.config.json, so customize the label there instead of editing here.

(function initThunderSkin() {
  if (window.__thunderSkinInitialized) return;
  window.__thunderSkinInitialized = true;

  const THEME_STATUS_LABEL = "Thunder Theme";
  const THEME_STATUS_ICON = "zap";

  const isJetskiWindow =
    typeof window.location?.pathname === "string" &&
    window.location.pathname.toLowerCase().includes("workbench-jetski-agent");

  function ensureStatusItem() {
    if (isJetskiWindow) return;
    const right = document.querySelector(".part.statusbar .right-items");
    if (!right) return;
    if (document.getElementById("thunder-status-theme")) return;

    const item = document.createElement("div");
    item.id = "thunder-status-theme";
    item.className = "statusbar-item right";
    item.setAttribute("aria-label", THEME_STATUS_LABEL);

    const label = document.createElement("a");
    label.className = "statusbar-item-label";
    label.setAttribute("tabindex", "-1");

    const icon = document.createElement("span");
    icon.className = "codicon codicon-" + THEME_STATUS_ICON;
    icon.setAttribute("aria-hidden", "true");
    label.appendChild(icon);

    const span = document.createElement("span");
    span.className = "label-name";
    span.textContent = THEME_STATUS_LABEL;
    label.appendChild(span);
    item.appendChild(label);

    // .right-items is laid out right-to-left: slot after the notification bell
    // so it sits on the right side next to "Antigravity".
    const bell = right.firstElementChild;
    if (bell && bell.nextSibling) {
      right.insertBefore(item, bell.nextSibling);
    } else {
      right.appendChild(item);
    }
  }

  function apply() {
    document.documentElement.classList.add("thunder-skin");
    ensureStatusItem();
  }

  let rafPending = false;
  function schedulePass() {
    if (rafPending) return;
    rafPending = true;
    requestAnimationFrame(() => {
      rafPending = false;
      try {
        apply();
      } catch {
        // never interrupt workbench rendering
      }
    });
  }

  function start() {
    schedulePass();
    if (document.body) {
      const obs = new MutationObserver(schedulePass);
      obs.observe(document.body, { childList: true, subtree: true });
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start, { once: true });
  } else {
    start();
  }
})();
