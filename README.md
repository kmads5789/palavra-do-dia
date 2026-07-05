# Palavra do Dia 🇧🇷

One Brazilian Portuguese word a day, with example sentences, an "already knew it"
skip, and spaced-repetition review. A single static web app — no build step, no
dependencies. Progress lives in the browser's localStorage on whatever device you
use it from.

## Files

- `index.html` — the whole app (UI + logic)
- `words.js` — ~400 frequency-ordered words. To add more, append entries to the
  `WORDS` array (keep the same shape). Order matters: the app serves them top to bottom.
- `serve.py` — tiny static server (serves on all interfaces, port 8471 by default)
- `sw.js`, `manifest.webmanifest`, `icon.svg` — PWA bits
- `deploy/` — install/uninstall scripts for always-on hosting on a Mac
- `push_state.json` — created/updated by the Claude "palavra-do-dia-push" scheduled
  task (daily 8am push). Independent of the app's own progress.

## Live app

Hosted on GitHub Pages: **https://kmads5789.github.io/palavra-do-dia/**
(repo: https://github.com/kmads5789/palavra-do-dia)

Open that URL on your phone and use **Share → Add to Home Screen** to install it.
Served over HTTPS, so the service worker registers and the app works offline after
the first load.

To update (e.g. after adding words to `words.js`):

```
git add -A && git commit -m "Add words" && git push
```

Pages redeploys automatically in under a minute.

## Alternative: running it always-on (Mac Mini)

1. Copy this whole folder to the Mini, e.g.:

   ```
   scp -r "PalavraDoDia" kaleb@mac-mini.local:~/PalavraDoDia
   ```

2. On the Mini:

   ```
   bash ~/PalavraDoDia/deploy/install.sh
   ```

   This creates a launchd agent (`com.kaleb.palavra-do-dia`) that starts the server
   at login, keeps it alive, and logs to `~/Library/Logs/palavra-do-dia.log`.
   For the agent to survive reboots unattended, enable automatic login on the Mini
   (System Settings → Users & Groups), or move the plist to `/Library/LaunchDaemons`.

3. On your phone (same wi-fi), open `http://<mini-name>.local:8471` — the install
   script prints the exact URL. Use **Share → Add to Home Screen** to install it
   like an app.

Use a different port with `PORT=9000 bash deploy/install.sh`.

## Notes & limitations

- **Progress is per device/browser.** Your streak and learned words live in
  localStorage on the phone you use. That's a feature here (no accounts, no backend),
  but don't expect the Mac and phone to share progress.
- **Offline mode needs HTTPS.** Service workers only register on `https://` or
  `localhost`, so served over plain LAN HTTP the app won't cache for offline use —
  it just needs the Mini reachable. If you want offline + HTTPS later, put it behind
  Tailscale Serve or host the folder on GitHub Pages.
- **The 8am push is separate.** The `palavra-do-dia-push` scheduled task runs inside
  the Claude desktop app on whichever Mac it was created on, and works through
  `words.js` from the top using `push_state.json` in this folder. If you move that
  responsibility to the Mini, recreate the scheduled task in Claude there (and move
  or reset `push_state.json` alongside it).
