const Attraction = require('../models/Attraction');
const apiService = require('./apiService');
const { Sequelize } = require('sequelize');

class AttractionService {
  async fetchAndSaveAttractionData(location) {
    try {
      console.log(`Fetching attraction data for location: ${location}`);
      
      // Step 1: Search location and get slug list
      const locationSearch = await apiService.searchAttractionLocation(location);
      
      if (!locationSearch.data || locationSearch.data.length === 0) {
        throw new Error(`No locations found for: ${location}`);
      }
      
      const locationData = locationSearch.data[0];
      const locationId = locationData.id;
      console.log(`Found location: ${locationData.name} (ID: ${locationId})`);

      // Step 2: Search attractions in this location
      const attractionsSearch = await apiService.searchAttractions(locationId);
      
      if (!attractionsSearch.data || !attractionsSearch.data.attractions) {
        throw new Error('No attractions found in this location');
      }

      const attractions = attractionsSearch.data.attractions;
      console.log(`Found ${attractions.length} attractions`);

      // Step 3: Get details for each attraction and save to database
      const savedAttractions = [];
      
      for (const attraction of attractions.slice(0, 10)) {
        try {
          if (attraction.slug) {
            const attractionDetails = await apiService.getAttractionBySlug(attraction.slug);
            
            if (attractionDetails.data) {
              const savedAttraction = await this.saveAttractionToDatabase(
                attractionDetails.data,
                location
              );
              savedAttractions.push(savedAttraction);
            }
          }
        } catch (error) {
          console.error('Error processing attraction:', error.message);
        }
      }

      return savedAttractions;
    } catch (error) {
      console.error('Error in fetchAndSaveAttractionData:', error);
      throw error;
    }
  }

  async saveAttractionToDatabase(attractionData, location) {
    try {
      const attractionRecord = {
        attraction_name: attractionData.name || 'Unknown Attraction',
        attraction_slug: attractionData.slug || '',
        description: attractionData.description || '',
        additional_info: attractionData.additionalInfo || {},
        cancellation_policy: attractionData.cancellationPolicy || '',
        images: attractionData.images || [],
        price: parseFloat(attractionData.price?.amount || 0),
        currency: attractionData.price?.currency || 'USD',
        whats_includes: attractionData.whatsIncludes || [],
        country: this.extractCountry(location),
        city: this.extractCity(location),
        address: attractionData.address || '',
        rating: parseFloat(attractionData.rating || 0),
        total_reviews: parseInt(attractionData.totalReviews || 0),
        location_slug: attractionData.locationSlug || '',
        categories: attractionData.categories || []
      };

      const [attraction, created] = await Attraction.findOrCreate({
        where: { attraction_slug: attractionRecord.attraction_slug },
        defaults: attractionRecord
      });

      console.log(`${created ? 'Created' : 'Updated'} attraction: ${attraction.attraction_name}`);
      return attraction;
    } catch (error) {
      console.error('Error saving attraction to database:', error);
      throw error;
    }
  }

  extractCountry(location) {
    const locationParts = location.split(',').map(part => part.trim());
    return locationParts[locationParts.length - 1] || location;
  }

  extractCity(location) {
    const locationParts = location.split(',').map(part => part.trim());
    return locationParts[0] || location;
  }

  async searchAttractionsByLocation(location) {
    try {
      const country = this.extractCountry(location);
      const city = this.extractCity(location);
      
      const attractions = await Attraction.findAll({
        where: {
          [Sequelize.Op.or]: [
            { country: { [Sequelize.Op.iLike]: `%${country}%` } },
            { city: { [Sequelize.Op.iLike]: `%${city}%` } }
          ]
        },
        limit: 20,
        order: [['attraction_name', 'ASC']]
      });
      
      return attractions;
    } catch (error) {
      console.error('Error searching attractions:', error);
      throw error;
    }
  }

  async getAttractionById(id) {
    try {
      const attraction = await Attraction.findByPk(id);
      return attraction;
    } catch (error) {
      console.error('Error getting attraction by ID:', error);
      throw error;
    }
  }
}

module.exports = new AttractionService();
