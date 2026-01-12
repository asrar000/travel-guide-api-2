const flightService = require('../services/flightService');
const attractionService = require('../services/attractionService');

class DetailController {
  async getDetails(req, res) {
    try {
      const { id } = req.params;
      const { searchtype } = req.query;

      if (!id || !searchtype) {
        return res.status(400).json({
          success: false,
          message: 'ID and searchtype are required'
        });
      }

      let result;
      let geoInfo;

      if (searchtype === 'flight') {
        const flight = await flightService.getFlightById(id);
        
        if (!flight) {
          return res.status(404).json({
            success: false,
            message: 'Flight not found'
          });
        }

        geoInfo = {
          location: flight.location_country,
          city: flight.city,
          country: flight.location_country,
          type: 'flight_location'
        };

        result = { Flight: flight };

      } else if (searchtype === 'attraction') {
        const attraction = await attractionService.getAttractionById(id);
        
        if (!attraction) {
          return res.status(404).json({
            success: false,
            message: 'Attraction not found'
          });
        }

        geoInfo = {
          location: attraction.country,
          city: attraction.city,
          country: attraction.country,
          type: 'attraction_location'
        };

        result = { Attraction: attraction };

      } else {
        return res.status(400).json({
          success: false,
          message: 'Invalid searchtype. Use "flight" or "attraction"'
        });
      }

      res.json({
        success: true,
        GeoInfo: geoInfo,
        ...result
      });
    } catch (error) {
      console.error('Error in getDetails:', error);
      res.status(500).json({
        success: false,
        message: 'Error fetching details',
        error: error.message
      });
    }
  }
}

module.exports = new DetailController();
