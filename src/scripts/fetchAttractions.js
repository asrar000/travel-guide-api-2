require('dotenv').config();
const attractionService = require('../services/attractionService');
const { testConnection } = require('../config/database');

async function fetchAttractions() {
  try {
    console.log('🏛️ Starting attraction data retrieval...');
    
    // Test database connection
    await testConnection();
    
    // Example locations to fetch attractions for
    const locations = [
      'London, UK',
      'Paris, France',
      'New York, USA',
      'Tokyo, Japan',
      'Rome, Italy'
    ];
    
    for (const location of locations) {
      try {
        console.log(`\n📍 Fetching attractions for: ${location}`);
        const attractions = await attractionService.fetchAndSaveAttractionData(location);
        console.log(`✅ Successfully saved ${attractions.length} attractions for ${location}`);
        
        // Add delay to avoid rate limiting
        await new Promise(resolve => setTimeout(resolve, 2000));
      } catch (error) {
        console.error(`❌ Error fetching attractions for ${location}:`, error.message);
      }
    }
    
    console.log('\n🎉 Attraction data retrieval completed!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error in attraction data retrieval:', error);
    process.exit(1);
  }
}

fetchAttractions();
