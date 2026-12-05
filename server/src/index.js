const app = require("./app");
const { port, host, liveFlaws } = require("./config");

app.listen(port, host, () => {
  console.log(`DumbDate API on http://${host}:${port} (live flaws ${liveFlaws ? "on" : "off"})`);
});
