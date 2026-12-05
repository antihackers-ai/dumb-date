require("dotenv").config({ path: require("path").join(__dirname, "..", ".env") });

// Abusable flaws stay off on the public copy; only the scanner-only copy sets LIVE_FLAWS=true.
const liveFlaws = process.env.LIVE_FLAWS === "true" || process.env.NODE_ENV !== "production";

module.exports = {
  liveFlaws,
  port: Number(process.env.PORT || 8083),
  host: process.env.HOST || "127.0.0.1",
  jwtSecret: process.env.JWT_SECRET,
  photoBaseUrl: process.env.PHOTO_BASE_URL || "http://127.0.0.1:8083/photos",
};
