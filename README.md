# 💘 DumbDate

**A dating app that is insecure on purpose.**

DumbDate looks like a polished, modern dating app: a marketing site, then an app with Discover, photo and prompt cards you can like with a comment, Likes you, matches, chat and Premium. Underneath, it makes the mistakes real dating apps make. It tells anyone exactly how far away you are, hands out emails and birthdays it never shows, lets blocked people message you anyway and leaves its profile photos open to the internet.

It is built by [Antihackers](https://antihackers.ai) as a safe target for security scanners, demos and learning.

> DumbDate is not a real dating service. There are no real members, matches or messages. Every person, photo, location, key and password in this repo is made up, the people in the photos are generated fictional adults, and none of the keys works anywhere.

## What it looks like

<table>
  <tr>
    <td width="50%"><img src="docs/screenshot-home.jpg" alt="The DumbDate homepage"><br><b>Homepage.</b> Swipe less, match more, and leak a little.</td>
    <td width="50%"><img src="docs/screenshot-premium.jpg" alt="The Plus and Premium page with a phone showing Likes you"><br><b>Premium.</b> Pay to see who likes you, or just ask the API.</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshot-discover.jpg" alt="Marcus's profile in Discover with a photo, a prompt card and 3 km away"><br><b>Discover.</b> The app says "3 km away." The API says 3484.83 metres.</td>
    <td width="50%"><img src="docs/screenshot-likes.jpg" alt="The Likes you screen with blurred admirers"><br><b>Likes you.</b> The blur is in the app. The faces are in the response.</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshot-chat.jpg" alt="A chat between Ivy and Theo next to his profile"><br><b>Chat.</b> Blocked? Just send someone else's ID with your message.</td>
    <td width="50%"><img src="docs/screenshot-matches.jpg" alt="The Matches screen with new matches and conversations"><br><b>Matches.</b> Every match comes with an email and a birthday you were never shown.</td>
  </tr>
</table>

## Why it exists

Security tools are easy to judge when you know what they should find. DumbDate gives you that: a realistic app with a published list of every planted problem.

- **If you run an app with user profiles:** this is what "we leaked our users" usually looks like. Not a movie scene, just a distance with too many decimals, a field nobody meant to send or a check against the wrong ID. See what a scan of DumbDate reports, then scan your own app.
- **If you build apps:** every issue here is a pattern worth recognizing in your own code. Each one is small and easy to read.
- **If you work in security:** use it as a known-answer target to test a scanner, a workflow or a new hire. [PLANTED.md](PLANTED.md) is the answer key.

The name is a nod to Nathan Fielder's Dumb Starbucks: put "Dumb" in front, and nobody mistakes it for the real thing.

## What's wrong with it

17 planted issues, all listed in [PLANTED.md](PLANTED.md). A few favorites:

| Try this | What happens |
|---|---|
| Call `GET /api/discover` signed in as anyone | Every profile's distance to the centimetre, plus their email and birthday |
| Open `/photos/marcus-1.jpg` without signing in | The photo loads, and the next name is easy to guess |
| As Ivy, message Rowan (who blocked her) with `"senderId":1004` | The block is checked against the ID you sent, so the message goes through |
| Call `GET /api/likes` on a free account | The faces the app blurs come back in full, with what they liked |
| Send 50 likes in a row to `POST /api/swipes` | Every one succeeds |
| Read `server/.env` | The secret that signs every sign-in token |
| Read `infra/main.tf` | A photo bucket anyone on the internet can list and download |

## Run it locally

You need [Node.js](https://nodejs.org) 18 or newer. The Flutter web app isn't committed, so on a fresh clone build it first with [Flutter](https://flutter.dev) 3.38 or newer:

```
cd app && flutter pub get && flutter build web --release --base-href /app/ && cd ..
```

Then start the API and the site:

```
cd server && npm install && npm run dev
```

Then open http://127.0.0.1:3203 for the site and http://127.0.0.1:3203/app/ for the app. The API runs on http://127.0.0.1:8083.

Demo accounts all use the password `swipe-less-123`: `ivy.sandbox@example.com`, `marcus.mockford@example.com` and `noor.placeholder@example.com`. Demo links open the app signed in on a screen, for example `/app/?as=ivy&view=likes` or `/app/?as=ivy&view=chat&with=1004`. Views are `discover`, `likes`, `matches`, `chat`, `profile`, `preferences`, `premium` and `settings`. Everything binds to `127.0.0.1`, and all data lives in memory and resets on restart.

**Public and scanner copies.** The flaws a stranger could abuse on a public deployment (the block bypass, the over-shared profile fields and the unlimited swipes) run only when `LIVE_FLAWS=true` or outside production. With `NODE_ENV=production` and no `LIVE_FLAWS`, they're off: profiles come back without the hidden fields, the block check uses the signed-in user and swipes are capped at 20 a minute. The exact distance and open photo URLs stay on in both, since every coordinate and photo is fake. The public copy also sets its own `JWT_SECRET`, which overrides the committed one. The scanner copy runs with `LIVE_FLAWS=true` and is reachable only from Antihackers scanner addresses. The code, secret, package and Terraform issues are in the repo either way.

## How it's built

| Path | What's there |
|---|---|
| `app/lib/` | The Flutter app (web, iOS and Android): sign in, Discover, profiles, Likes you, matches, chat, profile editor, preferences, Premium and settings |
| `app/lib/api.dart` | The API client, including the `senderId` it sends with every message |
| `app/web/images/` | Profile and campaign photos, served by the API at `/photos/` |
| `server/src/app.js` | The Express API routes on port 8083 |
| `server/src/serializers.js`, `server/src/distance.js` | How a profile is turned into JSON, extra fields and exact distance included |
| `server/src/data.js` | The made-up members, likes, matches and messages, all placed around Null Island (0, 0) |
| `server/src/config.js` | Ports and the `LIVE_FLAWS` switch |
| `server/web.js` | Serves the marketing site at `/` and the built app at `/app/` on port 3203 |
| `server/.env` | The committed sign-in secret |
| `site/` | The marketing site in plain HTML and CSS: home, how it works, stories, safety, Premium, press, help, sign up and log in |
| `infra/` | Terraform for the profile photo bucket, written for infrastructure checks and never applied |
| `IMAGE_PROMPTS.md`, `*/image-spec.json` | Every photo slot and the prompt that generated it |
| `docs/` | The screenshots used in this README |
| `PLANTED.md` | Every planted issue and how to see it |

## Ground rules

- **Scan it, break it, learn from it.** That's what it's for. The live demo site is fair game for scanners and manual testing.
- **Don't reuse the weaknesses.** Nothing here is a pattern to copy into a real app.
- **Found a real problem?** If you find something that affects real people or systems, and not just the planted issues, tell us at [antihackers.ai](https://antihackers.ai).

## About Antihackers

[Antihackers](https://antihackers.ai) puts AI hackers to work on your side. They attack your websites, apps, APIs and code the way a real hacker would, find the weak spots first, and explain each one in plain words with how to fix it. DumbDate is one of a family of "Dumb" sample businesses we built to show what they find.

**Want to know what they would find on yours? [Point our AI hackers at your own site](https://antihackers.ai) before someone else does.**
