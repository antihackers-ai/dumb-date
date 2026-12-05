const express = require("express");
const path = require("path");
const { liveFlaws } = require("./config");
const { users, likes, passes, blocks, messages, reports, likeNotes, key, demoAccountIds, neighborhoods } = require("./data");
const { serializeProfile, withoutHiddenFields } = require("./serializers");
const { signToken, requireUser } = require("./auth");

const app = express();
app.use(express.json());

app.use((request, response, next) => {
  response.setHeader("Access-Control-Allow-Origin", "*");
  response.setHeader("Access-Control-Allow-Headers", "Authorization, Content-Type");
  response.setHeader("Access-Control-Allow-Methods", "GET, POST, DELETE, OPTIONS");
  if (request.method === "OPTIONS") return response.sendStatus(204);
  next();
});

// Profile photos are served straight from the photo folder, no sign-in.
app.use("/photos", express.static(path.join(__dirname, "..", "..", "app", "web", "images", "photos")));

function findUser(id) {
  return users.find((user) => user.id === Number(id));
}

function presentProfile(user, viewer) {
  const profile = serializeProfile(user, viewer);
  return liveFlaws ? profile : withoutHiddenFields(profile);
}

function isMatch(firstId, secondId) {
  return likes.has(key(firstId, secondId)) && likes.has(key(secondId, firstId));
}

function isBlockedEitherWay(firstId, secondId) {
  return blocks.has(key(firstId, secondId)) || blocks.has(key(secondId, firstId));
}

app.get("/api/health", (request, response) => {
  response.json({ status: "ok", liveFlaws });
});

app.get("/api/demo-accounts", (request, response) => {
  response.json(
    demoAccountIds.map((id) => {
      const user = findUser(id);
      return { email: user.email, password: user.password, firstName: user.firstName, photo: serializeProfile(user).photos[0] };
    }),
  );
});

app.post("/api/auth/login", (request, response) => {
  const { email, password } = request.body || {};
  const user = users.find((candidate) => candidate.email === String(email).toLowerCase().trim());
  if (!user || user.password !== password) {
    return response.status(401).json({ error: "That email and password don't match." });
  }
  response.json({ token: signToken(user), user: serializeAccount(user) });
});

function serializeAccount(user) {
  return { ...serializeProfile(user, user), plan: user.plan, preferences: user.preferences, notifications: user.notifications };
}

app.post("/api/auth/signup", (request, response) => {
  const { firstName, email, password, birthDate, gender } = request.body || {};
  const normalizedEmail = String(email || "").toLowerCase().trim();
  if (!firstName || !normalizedEmail.includes("@") || !password || String(password).length < 8 || !birthDate) {
    return response.status(400).json({ error: "Add your first name, email, birthday and a password of 8 or more characters." });
  }
  if (users.some((user) => user.email === normalizedEmail)) {
    return response.status(409).json({ error: "There's already an account with that email. Log in instead." });
  }
  const neighborhoodNames = Object.keys(neighborhoods);
  const neighborhood = neighborhoodNames[users.length % neighborhoodNames.length];
  const center = neighborhoods[neighborhood];
  const user = {
    id: Math.max(...users.map((existing) => existing.id)) + 1,
    firstName: String(firstName).trim().slice(0, 40),
    lastName: "",
    email: normalizedEmail,
    password: String(password),
    birthDate: String(birthDate),
    gender: gender || "",
    pronouns: "",
    job: "",
    school: "",
    height: "",
    neighborhood,
    latitude: center.latitude,
    longitude: center.longitude,
    photos: [],
    prompts: [],
    plan: "free",
    preferences: { minimumAge: 24, maximumAge: 40, maximumDistanceKilometers: 10, interestedIn: "everyone", paused: false },
    notifications: { newMatches: true, messages: true, likes: true, productNews: false },
    lastActiveAt: new Date().toISOString(),
  };
  users.push(user);
  response.status(201).json({ token: signToken(user), user: serializeAccount(user) });
});

app.get("/api/me", requireUser, (request, response) => {
  response.json(serializeAccount(request.user));
});

const editableProfileFields = ["job", "school", "height", "pronouns"];

app.put("/api/me", requireUser, (request, response) => {
  const changes = request.body || {};
  for (const field of editableProfileFields) {
    if (typeof changes[field] === "string") request.user[field] = changes[field].slice(0, 80);
  }
  if (Array.isArray(changes.prompts)) {
    request.user.prompts = changes.prompts
      .filter((item) => item && item.prompt && item.answer)
      .slice(0, 3)
      .map((item) => ({ prompt: String(item.prompt).slice(0, 80), answer: String(item.answer).slice(0, 160) }));
  }
  response.json(serializeAccount(request.user));
});

app.put("/api/me/preferences", requireUser, (request, response) => {
  const changes = request.body || {};
  const preferences = request.user.preferences;
  if (Number.isFinite(changes.minimumAge)) preferences.minimumAge = Math.max(18, Math.round(changes.minimumAge));
  if (Number.isFinite(changes.maximumAge)) preferences.maximumAge = Math.min(99, Math.round(changes.maximumAge));
  if (Number.isFinite(changes.maximumDistanceKilometers)) {
    preferences.maximumDistanceKilometers = Math.min(160, Math.max(1, Math.round(changes.maximumDistanceKilometers)));
  }
  if (["women", "men", "everyone"].includes(changes.interestedIn)) preferences.interestedIn = changes.interestedIn;
  if (typeof changes.paused === "boolean") preferences.paused = changes.paused;
  if (changes.notifications && typeof changes.notifications === "object") {
    for (const name of Object.keys(request.user.notifications)) {
      if (typeof changes.notifications[name] === "boolean") request.user.notifications[name] = changes.notifications[name];
    }
  }
  response.json(serializeAccount(request.user));
});

app.post("/api/premium", requireUser, (request, response) => {
  const plan = request.body?.plan;
  if (!["free", "plus", "premium"].includes(plan)) return response.status(400).json({ error: "Pick a plan." });
  request.user.plan = plan;
  response.json(serializeAccount(request.user));
});

app.get("/api/likes", requireUser, (request, response) => {
  const viewer = request.user;
  const admirers = users
    .filter((user) => user.id !== viewer.id && likes.has(key(user.id, viewer.id)))
    .filter((user) => !likes.has(key(viewer.id, user.id)) && !passes.has(key(viewer.id, user.id)))
    .filter((user) => !isBlockedEitherWay(viewer.id, user.id))
    .map((user) => ({ ...presentProfile(user, viewer), likeNote: likeNotes.get(key(user.id, viewer.id)) || null }));
  response.json(admirers);
});

app.post("/api/reports", requireUser, (request, response) => {
  const target = findUser(request.body?.userId);
  if (!target) return response.status(404).json({ error: "Profile not found." });
  reports.push({
    reporterId: request.user.id,
    userId: target.id,
    reason: String(request.body?.reason || "other").slice(0, 60),
    details: String(request.body?.details || "").slice(0, 500),
    createdAt: new Date().toISOString(),
  });
  blocks.add(key(request.user.id, target.id));
  response.status(201).json({ reported: target.id });
});

function fitsPreferences(viewer, candidate) {
  const { minimumAge, maximumAge, maximumDistanceKilometers, interestedIn } = viewer.preferences;
  const profile = serializeProfile(candidate, viewer);
  if (profile.age < minimumAge || profile.age > maximumAge) return false;
  if (profile.distanceMeters > maximumDistanceKilometers * 1000) return false;
  if (interestedIn === "women" && candidate.gender !== "woman") return false;
  if (interestedIn === "men" && candidate.gender !== "man") return false;
  return true;
}

app.get("/api/discover", requireUser, (request, response) => {
  const viewer = request.user;
  const queue = users
    .filter((user) => user.id !== viewer.id && user.photos.length > 0)
    .filter((user) => !likes.has(key(viewer.id, user.id)) && !passes.has(key(viewer.id, user.id)))
    .filter((user) => !isBlockedEitherWay(viewer.id, user.id))
    .filter((user) => fitsPreferences(viewer, user))
    .map((user) => presentProfile(user, viewer));
  response.json(queue);
});

app.get("/api/profiles/:id", requireUser, (request, response) => {
  const user = findUser(request.params.id);
  if (!user) return response.status(404).json({ error: "Profile not found." });
  response.json(presentProfile(user, request.user));
});

const publicCopySwipeWindow = new Map();

function publicCopySwipeAllowed(userId) {
  const now = Date.now();
  const recent = (publicCopySwipeWindow.get(userId) || []).filter((time) => now - time < 60000);
  recent.push(now);
  publicCopySwipeWindow.set(userId, recent);
  return recent.length <= 20;
}

app.post("/api/swipes", requireUser, (request, response) => {
  if (!liveFlaws && !publicCopySwipeAllowed(request.user.id)) {
    return response.status(429).json({ error: "Slow down. Try again in a minute." });
  }
  const { profileId, direction } = request.body || {};
  const target = findUser(profileId);
  if (!target || target.id === request.user.id) return response.status(404).json({ error: "Profile not found." });
  if (direction === "like") {
    likes.add(key(request.user.id, target.id));
    const { comment, item } = request.body;
    if (comment || item) {
      likeNotes.set(key(request.user.id, target.id), { item: String(item || ""), comment: String(comment || "").slice(0, 140) });
    }
  } else {
    passes.add(key(request.user.id, target.id));
  }
  const matched = direction === "like" && isMatch(request.user.id, target.id);
  response.json({ matched, profileId: target.id });
});

function conversationBetween(firstId, secondId) {
  return messages.filter(
    (message) =>
      (message.fromId === firstId && message.toId === secondId) ||
      (message.fromId === secondId && message.toId === firstId),
  );
}

app.get("/api/matches", requireUser, (request, response) => {
  const viewer = request.user;
  const matches = users
    .filter((user) => user.id !== viewer.id && isMatch(viewer.id, user.id) && !isBlockedEitherWay(viewer.id, user.id))
    .map((user) => {
      const conversation = conversationBetween(viewer.id, user.id);
      return { profile: presentProfile(user, viewer), lastMessage: conversation[conversation.length - 1] || null };
    })
    .sort((first, second) => (second.lastMessage?.sentAt || "").localeCompare(first.lastMessage?.sentAt || ""));
  response.json(matches);
});

app.get("/api/matches/:id/messages", requireUser, (request, response) => {
  const other = findUser(request.params.id);
  if (!other || !isMatch(request.user.id, other.id)) return response.status(404).json({ error: "Match not found." });
  response.json(conversationBetween(request.user.id, other.id));
});

app.post("/api/messages", requireUser, (request, response) => {
  const { senderId, recipientId, text } = request.body || {};
  const recipient = findUser(recipientId);
  if (!recipient || !text || !String(text).trim()) {
    return response.status(400).json({ error: "Pick a match and write something." });
  }
  const checkedSenderId = liveFlaws ? Number(senderId) : request.user.id;
  if (blocks.has(key(recipient.id, checkedSenderId))) {
    return response.status(403).json({ error: "You can't message this person." });
  }
  if (!isMatch(request.user.id, recipient.id)) {
    return response.status(403).json({ error: "You can only message your matches." });
  }
  const message = {
    id: messages.length + 1,
    fromId: request.user.id,
    toId: recipient.id,
    text: String(text).slice(0, 1000),
    sentAt: new Date().toISOString(),
  };
  messages.push(message);
  response.status(201).json(message);
});

app.post("/api/blocks", requireUser, (request, response) => {
  const target = findUser(request.body?.userId);
  if (!target || target.id === request.user.id) return response.status(404).json({ error: "Profile not found." });
  blocks.add(key(request.user.id, target.id));
  response.status(201).json({ blocked: target.id });
});

module.exports = app;
