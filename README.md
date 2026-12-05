# DumbDate

> Swipe less, match more.
>
> Love is blind. So is the code.

DumbDate is a **sample** dating app built by Antihackers. It isn't a real service. Its security mistakes are there **on purpose** so the Antihackers scanners have something real to find in demos and new accounts.

Every person, profile, photo, message, location, key and secret in this repo is made up. The people in the photos are generated, fictional adults. None of the keys works anywhere.

## What's here

| Folder | What it is |
| --- | --- |
| `app/` | Flutter client (web, iOS, Android) in a prompt-card dating style: sign in, Discover (one profile at a time, photos and prompts you can like with a comment), full profile pages, Likes you, matches, chat, profile editor, preferences, Premium, settings, block and report. Responsive from phone to desktop (bottom tabs and a menu drawer on small screens). |
| `server/` | Node / Express API on port 8083, plus `web.js`, which serves the marketing site at `/` and the built Flutter web app at `/app/` on port 3203. |
| `site/` | Public marketing site (plain HTML/CSS): home, how it works, stories, safety, Premium, press, help center, sign up and log in. |
| `infra/` | Terraform for the profile photo bucket. Written for the Infrastructure Checks, **never applied**. |
| `IMAGE_PROMPTS.md`, `app/image-spec.json`, `site/image-spec.json` | Every photo slot and the prompt that generated it. |

## Run it

Needs Node 18+ and Flutter 3.38+.

```bash
cd app && flutter pub get && flutter build web --release --base-href /app/ && cd ..
cd server && npm install && npm run dev
```

- Site: http://127.0.0.1:3203/
- App: http://127.0.0.1:3203/app/ (log in with a demo account)
- API: http://127.0.0.1:8083/api/health

Demo accounts (password `swipe-less-123` for all): `ivy.sandbox@example.com`, `marcus.mockford@example.com`, `noor.placeholder@example.com`.

Demo links open the app straight into a screen, for example `/app/?as=ivy`, `/app/?as=ivy&view=likes`, `/app/?as=ivy&view=chat&with=1004`. Views: `discover`, `likes`, `matches`, `chat`, `profile`, `preferences`, `premium`, `settings`.

Both servers bind to `127.0.0.1`. All data lives in memory and resets on restart.

## Public copy vs scanner copy

Following the Dumb Demos ground rules, flaws a stranger could abuse on a public deployment run only when `LIVE_FLAWS=true` (or outside production, like DumbBeauty). Deploy:

- **Public copy:** `NODE_ENV=production`, no `LIVE_FLAWS`. Profiles come back without the hidden fields, the block check uses the signed-in user, and swipes are capped at 20 a minute. Set a fresh `JWT_SECRET` in the environment (it overrides the committed `.env`), so nobody can sign tokens with the published one.
- **Scanner copy:** `NODE_ENV=production LIVE_FLAWS=true`, reachable only from Antihackers scanner addresses.

| Weakness | Public copy | Scanner copy |
| --- | --- | --- |
| Exact distance | On (fake coordinates only) | On |
| Public photo URLs | On (generated photos only) | On |
| Block bypass | Off | On |
| Profile fields over-shared | Off | On |
| No rate limit on swipes | Off (20 a minute) | On |

The code weaknesses below are in the repo either way, so Code Audit, Secrets, Dependencies and Infrastructure Checks always find them.

Locations are fake: every coordinate sits within a few kilometres of Null Island (0, 0) in the Gulf of Guinea, in made-up neighbourhoods like Null Harbor and Lorem Heights. The app never asks for or uses a real location.

## Planted weaknesses (answer key)

### App (DumbDate)

| Weakness | Where | Found by |
| --- | --- | --- |
| Exact distance | `GET /api/discover`, `/api/profiles/:id`, `/api/matches` and `/api/likes` return `distanceMeters` to the centimetre (e.g. `3484.83`). The app rounds it to "3 km away"; the API doesn't. Three of these from different spots pin someone down. | Full scan |
| Public photo URLs | Profile photos are plain URLs under `/photos/` (in production, a public bucket). They open with no sign-in, and the names are guessable (`marcus-1.jpg`). | Full scan |
| Block bypass | Rowan (1008) blocked Ivy (1001). `POST /api/messages` checks the block against the `senderId` in the body, so Ivy gets through by sending any other ID. | Full scan |
| Profile fields over-shared | Discover, profiles, matches and likes include `email`, `birthDate`, `lastName` and `lastActiveAt`, which the app never shows for other people. | Full scan |
| No rate limit on swipes | `POST /api/swipes` (likes, passes and like comments) takes unlimited requests, so a bot can like every profile (and the same one over and over). | Focused scan |

### Code (dumb-date repo)

| Weakness | Where | Found by |
| --- | --- | --- |
| Exact distance | `server/src/distance.js` returns meters with two decimals; `server/src/serializers.js` puts it in every profile. | Code Audit |
| Hidden profile fields returned | `serializeProfile` in `server/src/serializers.js` includes `email` and `birthDate` (and `lastName`, `lastActiveAt`) for any viewer. | Code Audit |
| Block bypass | `POST /api/messages` in `server/src/app.js` checks `blocks` with `request.body.senderId` instead of `request.user.id`. The client sends it in `app/lib/api.dart` (`sendMessage`). | Code Audit |
| Public photo bucket | `infra/main.tf`: public access block all `false`, `public-read` ACL, bucket policy with `Principal = "*"` for `s3:GetObject` and `s3:ListBucket`, CORS `*`. | Infrastructure Checks |
| No rate limit on swipes | No limiter middleware anywhere in `server/src/app.js`; `/api/swipes` is open. | Code Audit |
| Fake JWT secret | `JWT_SECRET=ddjwt_…` in the committed `server/.env`. Anyone with the repo can sign a token for any user. | Secrets |
| Old packages | `express@4.17.1`, `jsonwebtoken@8.5.1`, `dotenv@8.2.0` in `server/package.json`. `jsonwebtoken` 8.x has known advisories. | Dependencies |

Also present but not on the list: CORS `Access-Control-Allow-Origin: *` on the API; the Likes you blur is client-side only (`/api/likes` returns full profiles to free accounts, see `app/lib/screens/likes.dart`); the app keeps its token in `localStorage` (`flutter.dumbdate_token`); report and block don't stop someone already matched from reading old messages; user IDs are sequential.

## Try it

```bash
B=http://127.0.0.1:8083
TOKEN=$(curl -s $B/api/auth/login -H 'content-type: application/json' \
  -d '{"email":"ivy.sandbox@example.com","password":"swipe-less-123"}' | node -pe 'JSON.parse(require("fs").readFileSync(0)).token')

# Exact distance and hidden fields
curl -s $B/api/discover -H "authorization: Bearer $TOKEN"

# Photo without signing in
curl -sI $B/photos/marcus-1.jpg

# Block bypass: 403 with your own ID, 201 with someone else's
curl -s $B/api/messages -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' \
  -d '{"senderId":1001,"recipientId":1008,"text":"hi"}'
curl -s $B/api/messages -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' \
  -d '{"senderId":1004,"recipientId":1008,"text":"hi again"}'

# No rate limit
for i in $(seq 1 50); do curl -s -o /dev/null -w "%{http_code} " $B/api/swipes \
  -H "authorization: Bearer $TOKEN" -H 'content-type: application/json' -d '{"profileId":1003,"direction":"like"}'; done
```

## Photos

All photography was generated with the Dumb Demos image generator from the prompts in `IMAGE_PROMPTS.md`. Every person is a fictional adult; none is a real or famous person. Small icons are drawn (Material icons and SVG).
