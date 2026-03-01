const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
const morgan = require("morgan");
const session = require('express-session');
const config = require('config');
const logger = require("./utils/logger");
const jiraRoutes = require("./routes/jira");

const app = express();
const PORT = process.env.PORT || 4000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(morgan("dev"));
app.use(session({
    secret: config.get('sessionSecret'),
    resave: false,
    saveUninitialized: true,
    cookie: { secure: false }
}));

// Health check
app.get("/api/health", (req, res) => res.json({ status: "ok" }));

// Main Jira API routes
app.use("/api/jira", jiraRoutes);

// Error handling
app.use((err, req, res, next) => {
    logger.error(err.message, err);
    res.status(500).json({ error: err.message || "Internal server error" });
});

app.listen(PORT, () => logger.info(`Server running on port ${PORT}`));
