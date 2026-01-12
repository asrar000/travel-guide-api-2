const axios = require('axios');
require('dotenv').config();

class ApiService {
  constructor() {
    this.flightApi = axios.create({
      baseURL: 'https://booking-com15.p.rapidapi.com/api/v1',
      headers: {
        'X-RapidAPI-Key': process.env.RAPIDAPI_KEY,
        'X-RapidAPI-Host': process.env.RAPIDAPI_FLIGHT_HOST
      }
    });

    this.attractionApi = axios.create({
      baseURL: 'https://booking-com15.p.rapidapi.com/api/v1',
      headers: {
        'X-RapidAPI-Key': process.env.RAPIDAPI_KEY,
        'X-RapidAPI-Host': process.env.RAPIDAPI_ATTRACTION_HOST
      }
    });
  }

  // Flight-related API calls
  async searchAirport(location) {
    try {
      const response = await this.flightApi.get('/flights/searchAirport', {
        params: { query: location }
      });
      return response.data;
    } catch (error) {
      console.error('Error searching airport:', error.message);
      throw error;
    }
  }

  async searchFlights(params) {
    try {
      const response = await this.flightApi.get('/flights/searchFlights', { params });
      return response.data;
    } catch (error) {
      console.error('Error searching flights:', error.message);
      throw error;
    }
  }

  async getFlightDetails(token) {
    try {
      const response = await this.flightApi.get('/flights/getFlightDetails', {
        params: { token }
      });
      return response.data;
    } catch (error) {
      console.error('Error getting flight details:', error.message);
      throw error;
    }
  }

  // Attraction-related API calls
  async searchAttractionLocation(location) {
    try {
      const response = await this.attractionApi.get('/attractions/searchLocation', {
        params: { query: location }
      });
      return response.data;
    } catch (error) {
      console.error('Error searching attraction location:', error.message);
      throw error;
    }
  }

  async getAttractionBySlug(slug) {
    try {
      const response = await this.attractionApi.get('/attractions/getAttractionDetails', {
        params: { slug }
      });
      return response.data;
    } catch (error) {
      console.error('Error getting attraction details:', error.message);
      throw error;
    }
  }

  async searchAttractions(locationId) {
    try {
      const response = await this.attractionApi.get('/attractions/searchAttractions', {
        params: { location_id: locationId }
      });
      return response.data;
    } catch (error) {
      console.error('Error searching attractions:', error.message);
      throw error;
    }
  }
}

module.exports = new ApiService();
