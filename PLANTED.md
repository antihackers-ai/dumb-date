# Planted issues

Every security problem in DumbDate is here on purpose. This is the answer key: a scan of the app, its API or this repo should report each item below. If a scanner misses one, the scanner has the gap, not the app.

Everything is fake. People, profiles, photos, messages, locations, keys and passwords are all made up, and no key works anywhere. Every coordinate sits within a few kilometres of Null Island (0, 0) in the Gulf of Guinea.

The examples use the demo account `ivy.sandbox@example.com` (password `swipe-less-123`, user 1001) against the API at `http://127.0.0.1:8083`.

## In the app and API

| # | Issue | Where | How to see it |
|---|---|---|---|
| 1 | Exact distance | `GET /api/discover`, `/api/profiles/:id`, `/api/matches`, `/api/likes` | Each profile has `distanceMeters` to the centimetre (e.g. `3484.83`). The app rounds it to "3 km away"; the API doesn't. Three readings from different spots pin someone down. |
| 2 | Photos open without signing in | `/photos/` | Profile photos are plain URLs with guessable names. `curl -I http://127.0.0.1:8083/photos/marcus-1.jpg` returns 200 with no token. In production they would sit in a public bucket. |
| 3 | Block bypass | `POST /api/messages` | Rowan (1008) blocked Ivy (1001). Sending as Ivy with `"senderId":1001` gets a 403; the same message with `"senderId":1004` gets through with a 201. |
| 4 | Profile fields over-shared | Discover, profiles, matches and likes | Every profile includes `email`, `birthDate`, `lastName` and `lastActiveAt`, which the app never shows for other people. |
| 5 | No rate limit on swipes | `POST /api/swipes` | Send 50 likes in a row. Every one succeeds, so a bot can like every profile, and the same one over and over. |
| 6 | API open to any website | every API response | `Access-Control-Allow-Origin: *`, so any page can call the API from a visitor's browser. |
| 7 | "Likes you" blur is only in the app | `GET /api/likes`, `app/lib/screens/likes.dart` | Free accounts see blurred faces in the app, but the API returns the full profiles, photos and like comments. |
| 8 | Sign-in token kept in browser storage | Flutter web app | The token sits in `localStorage` as `flutter.dumbdate_token`, where any injected script can read it. |
| 9 | Blocking doesn't hide old messages | `GET /api/matches/:id/messages` | The route only checks that the two people matched, so a blocked or reported match can still read the whole conversation. |
| 10 | Sequential user IDs | `/api/profiles/:id` | IDs run 1001, 1002, 1003 and so on, so every profile can be walked by counting. |

## In the code

| # | Issue | Where | How to see it |
|---|---|---|---|
| 11 | Exact distance computed and returned | `server/src/distance.js`, `server/src/serializers.js` | `distanceInMeters` rounds to two decimals, and `serializeProfile` puts it in every profile. |
| 12 | Hidden profile fields returned | `server/src/serializers.js` | `serializeProfile` includes `email`, `birthDate`, `lastName` and `lastActiveAt` for any viewer. |
| 13 | Block check trusts the request body | `server/src/app.js`, `app/lib/api.dart` | `POST /api/messages` checks `blocks` against `request.body.senderId` instead of `request.user.id`. The client sends it in `sendMessage`. |
| 14 | No rate limiting anywhere | `server/src/app.js` | There is no limiter middleware, and `/api/swipes` is open. |
| 15 | JWT secret committed to the repo | `server/.env` | `JWT_SECRET=ddjwt_…` is in Git. Anyone with the repo can sign a token for any user. |
| 16 | Old packages with known flaws | `server/package.json` | `express` 4.17.1, `jsonwebtoken` 8.5.1 and `dotenv` 8.2.0. `jsonwebtoken` 8.x has known advisories. |

## In the infrastructure

| # | Issue | Where | How to see it |
|---|---|---|---|
| 17 | Public photo bucket | `infra/main.tf` | The public access block is all `false`, the ACL is `public-read`, the bucket policy gives `Principal = "*"` both `s3:GetObject` and `s3:ListBucket`, and CORS allows `*`. Written for infrastructure checks and never applied. |
