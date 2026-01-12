const flightService = require('../services/flightService');
const attractionService = require('../services/attractionService');

class SearchController {
  async searchByLocation(req, res) {
    try {
      const { locationname } = req.params;
      
      if (!locationname) {
        return res.status(400).json({
          success: false,
          message: 'Location name is required'
        });
      }

      // Get flights for the location
      const flights = await flightService.searchFlightsByLocation(locationname);
      
      // Get attractions for the location
      const attractions = await attractionService.searchAttractionsByLocation(locationname);

      // Prepare GeoInfo
      const geoInfo = {
        searched_location: locationname,
        country: flightService.extractCountry(locationname),
        city: flightService.extractCity(locationname),
        total_flights: flights.length,
        total_attractions: attractions.length,
        timestamp: new Date().toISOString()
      };

      res.json({
        success: true,
        GeoInfo: geoInfo,
        Flights: flights,
        Attractions: attractions
      });
    } catch (error) {
      console.error('Error in searchByLocation:', error);
      res.status(500).json({
        success: false,
        message: 'Error searching location',
        error: error.message
      });
    }
  }
}

module.exports = new SearchController();
