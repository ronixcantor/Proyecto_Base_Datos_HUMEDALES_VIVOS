const express = require("express");
const path = require("path");
const wetlandRoutes = require("./routes/wetland.routes");
const speciesRoutes = require("./routes/species.routes");
const reportRoutes = require("./routes/report.routes");
const userRoutes = require("./routes/user.routes");

const PORT = 5000;
const api = express();

api.use((req, res, next) => {
    res.setHeader("Access-Control-Allow-Origin", "*");
    res.setHeader("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS");
    res.setHeader("Access-Control-Allow-Headers", "Content-Type");
    if (req.method === "OPTIONS") return res.sendStatus(204);
    next();
});

api.use(express.json());

api.use("/api/wetlands", wetlandRoutes);
api.use("/api/species", speciesRoutes);
api.use("/api/reports", reportRoutes);
api.use("/api/users", userRoutes);

api.use("/assets", express.static(path.join(__dirname, "assets")));
api.get("/styles.css", (_, res) => res.sendFile(path.join(__dirname, "styles.css")));
api.use((_, res) => res.sendFile(path.join(__dirname, "index.html")));

api.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});
