const express = require('express');
const router = express.Router();

// TODO: Connect to Jira, handle OAuth, pull projects, metrics, etc.

// Example route
router.get('/projects', async (req, res) => {
    // Placeholder: Return project list (real implementation will query Jira API)
    res.json({ projects: [] });
});

module.exports = router;
