const express = require('express');
const router = express.Router();
const searchController = require('../controllers/searchController');
const detailController = require('../controllers/detailController');

// GET /search/:locationname
router.get('/search/:locationname', searchController.searchByLocation);

// GET /details/:id?searchtype=flight/attraction
router.get('/details/:id', detailController.getDetails);

// Health check endpoint
router.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'API is running',
    timestamp: new Date().toISOString()
  });
});

module.exports = router;
