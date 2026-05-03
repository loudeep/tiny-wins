# Tiny Wins

Tiny Wins is a small learning app for tracking one daily win.

This repo contains three versions of the same idea:

- `index.html`, `styles.css`, `app.js`: static web/PWA version
- `macos/`: lightweight macOS WebKit wrapper
- `Native/`: native SwiftUI app for iOS and macOS

## Run the Web App

```sh
python3 -m http.server 4173
```

Open:

```text
http://127.0.0.1:4173/
```

## Build Native macOS

```sh
sh build-native-macos.sh
```

## Build and Launch iOS Simulator

```sh
sh build-native-ios-simulator.sh
```

## Deploy the Web App

The web app is static, so it can be hosted on Netlify, Vercel, GitHub Pages, or Cloudflare Pages.

For the fastest first cloud deployment, connect this repository to Netlify and use the project root as the publish directory.
