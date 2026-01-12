require('dotenv').config();
const flightService = require('../services/flightService');
const { testConnection } = require('../config/database');

async function fetchFlights() {
  try {
    console.log('🚀 Starting flight data retrieval...');
    
    // Test database connection
    await testConnection();
    
    // Example locations to fetch flights for
    const locations = [
      'London, UK',
      'Paris, France',
      'New York, USA',
      'Tokyo, Japan',
      'Dubai, UAE'
    ];
    
    for (const location of locations) {
      try {
        console.log(`\n📍 Fetching flights for: ${location}`);
        const flights = await flightService.fetchAndSaveFlightData(location);
        console.log(`✅ Successfully saved ${flights.length} flights for ${location}`);
        
        // Add delay to avoid rate limiting
        await new Promise(resolve => setTimeout(resolve, 2000));
      } catch (error) {
        console.error(`❌ Error fetching flights for ${location}:`, error.message);
      }
    }
    
    console.log('\n🎉 Flight data retrieval completed!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error in flight data retrieval:', error);
    process.exit(1);
  }
}

fetchFlights();
