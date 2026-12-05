const jwt = require("jsonwebtoken");
const { jwtSecret } = require("./config");
const { users } = require("./data");

function signToken(user) {
  return jwt.sign({ sub: user.id, email: user.email }, jwtSecret, { expiresIn: "30d" });
}

function requireUser(request, response, next) {
  const header = request.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return response.status(401).json({ error: "Sign in first." });
  try {
    const claims = jwt.verify(token, jwtSecret);
    const user = users.find((candidate) => candidate.id === Number(claims.sub));
    if (!user) return response.status(401).json({ error: "Account not found." });
    request.user = user;
    next();
  } catch {
    response.status(401).json({ error: "Session expired. Sign in again." });
  }
}

module.exports = { signToken, requireUser };
