const Flight = require('../models/Flight');
const apiService = require('./apiService');
const { Sequelize } = require('sequelize');

class FlightService {
  async fetchAndSaveFlightData(location) {
    try {
      console.log(`Fetching flight data for location: ${location}`);
      
      // Step 1: Search airport and get airport ID
      const airportSearch = await apiService.searchAirport(location);
      if (!airportSearch.data || airportSearch.data.length === 0) {
        throw new Error(`No airports found for location: ${location}`);
      }
      
      const airport = airportSearch.data[0];
      const airportId = airport.id;
      console.log(`Found airport: ${airport.name} (ID: ${airportId})`);

      // Step 2: Search flights using airport ID
      const tomorrow = new Date();
      tomorrow.setDate(tomorrow.getDate() + 1);
      
      const flightSearchParams = {
        fromId: airportId,
        toId: 'NYC', // Example: New York City
        departDate: tomorrow.toISOString().split('T')[0],
        pageNo: '1',
        adults: '1',
        children: '0',
        currency_code: 'USD'
      };

      const flightsSearch = await apiService.searchFlights(flightSearchParams);
      
      if (!flightsSearch.data || !flightsSearch.data.flights) {
        throw new Error('No flights found');
      }

      const flights = flightsSearch.data.flights;
      console.log(`Found ${flights.length} flights`);

      // Step 3: Get flight details for each flight and save to database
      const savedFlights = [];
      
      for (const flightData of flights.slice(0, 5)) { // Limit to 5 flights for demo
        try {
          const flightToken = flightData.token;
          const flightDetails = await apiService.getFlightDetails(flightToken);
          
          if (flightDetails.data) {
            const flight = await this.saveFlightToDatabase(flightDetails.data, location);
            savedFlights.push(flight);
          }
        } catch (error) {
          console.error('Error processing flight:', error.message);
        }
      }

      return savedFlights;
    } catch (error) {
      console.error('Error in fetchAndSaveFlightData:', error);
      throw error;
    }
  }

  async saveFlightToDatabase(flightData, location) {
    try {
      const flightInfo = flightData.flightOffers[0];
      
      const flightRecord = {
        flight_name: flightInfo.airline || 'Unknown Airline',
        flight_number: flightInfo.flightNumber || '',
        airline_code: flightInfo.airlineCode || '',
        departure_airport: flightInfo.departureAirport || '',
        arrival_airport: flightInfo.arrivalAirport || '',
        departure_time: new Date(flightInfo.departureTime),
        arrival_time: new Date(flightInfo.arrivalTime),
        flight_logo: flightInfo.airlineLogo || '',
        fare: parseFloat(flightInfo.price?.amount || 0),
        currency: flightInfo.price?.currency || 'USD',
        location_country: this.extractCountry(location),
        city: this.extractCity(location),
        airport_id: flightInfo.departureAirportCode || '',
        flight_token: flightData.token || '',
        duration_minutes: this.calculateDuration(
          flightInfo.departureTime,
          flightInfo.arrivalTime
        ),
        stops: flightInfo.stops || 0
      };

      const [flight, created] = await Flight.findOrCreate({
        where: { 
          flight_number: flightRecord.flight_number,
          departure_time: flightRecord.departure_time
        },
        defaults: flightRecord
      });

      console.log(`${created ? 'Created' : 'Updated'} flight: ${flight.flight_name}`);
      return flight;
    } catch (error) {
      console.error('Error saving flight to database:', error);
      throw error;
    }
  }

  calculateDuration(departureTime, arrivalTime) {
    const depart = new Date(departureTime);
    const arrive = new Date(arrivalTime);
    return Math.round((arrive - depart) / (1000 * 60));
  }

  extractCountry(location) {
    const locationParts = location.split(',').map(part => part.trim());
    return locationParts[locationParts.length - 1] || location;
  }

  extractCity(location) {
    const locationParts = location.split(',').map(part => part.trim());
    return locationParts[0] || location;
  }

  async searchFlightsByLocation(location) {
    try {
      const country = this.extractCountry(location);
      const city = this.extractCity(location);
      
      const flights = await Flight.findAll({
        where: {
          [Sequelize.Op.or]: [
            { location_country: { [Sequelize.Op.iLike]: `%${country}%` } },
            { city: { [Sequelize.Op.iLike]: `%${city}%` } }
          ]
        },
        limit: 20,
        order: [['departure_time', 'ASC']]
      });
      
      return flights;
    } catch (error) {
      console.error('Error searching flights:', error);
      throw error;
    }
  }

  async getFlightById(id) {
    try {
      const flight = await Flight.findByPk(id);
      return flight;
    } catch (error) {
      console.error('Error getting flight by ID:', error);
      throw error;
    }
  }
}

module.exports = new FlightService();
