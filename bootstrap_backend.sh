#!/bin/bash
set -e

mkdir -p backend/config backend/routes backend/services backend/utils

cat > backend/package.json <<'EOF'
{
  "name": "jira-intelligence-backend",
  "version": "1.0.0",
  "description": "Backend service for Jira Intelligence Dashboard OpenClaw Skill",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "axios": "^1.6.0",
    "body-parser": "^1.20.0",
    "cors": "^2.8.5",
    "dotenv": "^16.0.3",
    "express": "^4.18.2",
    "express-session": "^1.17.3",
    "jsonwebtoken": "^9.0.0",
    "morgan": "^1.10.0",
    "pdfkit": "^0.13.0",
    "winston": "^3.8.2"
  },
  "devDependencies": {
    "nodemon": "^3.0.2"
  }
}
EOF

cat > backend/config/default.json <<'EOF'
{
  "jira": {
    "clientId": "YOUR_CLIENT_ID",
    "clientSecret": "YOUR_CLIENT_SECRET",
    "redirectUri": "http://localhost:4000/api/jira/callback",
    "baseUrl": "https://api.atlassian.com"
  },
  "sessionSecret": "change_this_secret"
}
EOF

cat > backend/server.js <<'EOF'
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
EOF

cat > backend/utils/logger.js <<'EOF'
const winston = require('winston');

const logger = winston.createLogger({
    transports: [
        new winston.transports.Console({
            format: winston.format.combine(
                winston.format.colorize(),
                winston.format.simple()
            )
        })
    ]
});

module.exports = logger;
EOF

cat > backend/routes/jira.js <<'EOF'
const express = require('express');
const router = express.Router();

// TODO: Connect to Jira, handle OAuth, pull projects, metrics, etc.

// Example route
router.get('/projects', async (req, res) => {
    // Placeholder: Return project list (real implementation will query Jira API)
    res.json({ projects: [] });
});

module.exports = router;
EOF

cat > backend/README.md <<'EOF'
# Jira Intelligence Dashboard Backend

## Setup
1. `npm install`
2. Add your Jira OAuth app credentials to config/default.json.
3. `npm start`
EOF

echo "Backend bootstrapped! All files are created. Next step:"
echo "  cd backend; npm install"
echo "Then fill out your config and start the backend with: npm start"
