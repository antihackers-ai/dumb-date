const express = require("express");
const path = require("path");

const port = Number(process.env.WEB_PORT || 3203);
const host = process.env.HOST || "127.0.0.1";
const siteFolder = path.join(__dirname, "..", "site");
const appFolder = path.join(__dirname, "..", "app", "build", "web");

const web = express();
web.use("/app", express.static(appFolder));
web.get(["/app", "/app/*"], (request, response) => response.sendFile(path.join(appFolder, "index.html")));
web.use(express.static(siteFolder, { extensions: ["html"] }));
web.use((request, response) => response.status(404).sendFile(path.join(siteFolder, "404.html")));
web.listen(port, host, () => console.log(`DumbDate site on http://${host}:${port} (app at /app/)`));
