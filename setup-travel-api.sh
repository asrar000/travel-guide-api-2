#!/bin/bash

# Create the project directory structure and files for travel-guide-api-2

# Create main directories
mkdir -p travel-guide-api-2/src/{config,models,services,controllers,routes,scripts,utils}
mkdir -p travel-guide-api-2/database

# Change to project directory
cd travel-guide-api-2

# 1. Create package.json
cat > package.json << 'EOF'
{
  "name": "travel-guide-api",
  "version": "2.0.0",
  "description": "Travel Guide API with Flight and Attraction data",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js",
    "fetch-flights": "node src/scripts/fetchFlights.js",
    "fetch-attractions": "node src/scripts/fetchAttractions.js",
    "seed-data": "node src/scripts/seedData.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "axios": "^1.6.0",
    "pg": "^8.11.3",
    "sequelize": "^6.33.0",
    "dotenv": "^16.3.1",
    "cors": "^2.8.5",
    "helmet": "^7.0.0",
    "morgan": "^1.10.0"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  }
}
EOF

# 2. Create docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  postgres:
    image: postgres:15-alpine
    container_name: travel_guide_postgres
    environment:
      POSTGRES_DB: travel_guide_db
      POSTGRES_USER: travel_user
      POSTGRES_PASSWORD: travel_pass
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./database/init.sql:/docker-entrypoint-initdb.d/init.sql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U travel_user -d travel_guide_db"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
EOF

# 3. Create database initialization script
cat > database/init.sql << 'EOF'
-- Create flights table
CREATE TABLE IF NOT EXISTS flights (
    id SERIAL PRIMARY KEY,
    flight_name VARCHAR(255) NOT NULL,
    flight_number VARCHAR(50),
    airline_code VARCHAR(10),
    departure_airport VARCHAR(255) NOT NULL,
    arrival_airport VARCHAR(255) NOT NULL,
    departure_time TIMESTAMP NOT NULL,
    arrival_time TIMESTAMP NOT NULL,
    flight_logo TEXT,
    fare DECIMAL(10, 2),
    currency VARCHAR(10) DEFAULT 'USD',
    location_country VARCHAR(100),
    city VARCHAR(100),
    airport_id VARCHAR(100),
    flight_token TEXT,
    duration_minutes INTEGER,
    stops INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create attractions table
CREATE TABLE IF NOT EXISTS attractions (
    id SERIAL PRIMARY KEY,
    attraction_name VARCHAR(255) NOT NULL,
    attraction_slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    additional_info JSONB,
    cancellation_policy TEXT,
    images TEXT[],
    price DECIMAL(10, 2),
    currency VARCHAR(10) DEFAULT 'USD',
    whats_includes TEXT[],
    country VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address TEXT,
    rating DECIMAL(3, 2),
    total_reviews INTEGER DEFAULT 0,
    location_slug VARCHAR(255),
    categories TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX idx_flights_location ON flights(location_country, city);
CREATE INDEX idx_flights_dates ON flights(departure_time, arrival_time);
CREATE INDEX idx_attractions_location ON attractions(country, city);
CREATE INDEX idx_attractions_slug ON attractions(attraction_slug);
CREATE INDEX idx_flights_departure ON flights(departure_airport);
CREATE INDEX idx_flights_arrival ON flights(arrival_airport);
EOF

# 4. Create .env file
cat > .env << 'EOF'
# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=travel_guide_db
DB_USER=travel_user
DB_PASSWORD=travel_pass

# Server Configuration
PORT=3000
NODE_ENV=development

# RapidAPI Configuration
RAPIDAPI_KEY=your_rapidapi_key_here
RAPIDAPI_HOST=booking-com15.p.rapidapi.com
RAPIDAPI_FLIGHT_HOST=booking-com15.p.rapidapi.com
RAPIDAPI_ATTRACTION_HOST=booking-com15.p.rapidapi.com
EOF

# 5. Create .gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Runtime data
pids
*.pid
*.seed
*.pid.lock

# Database
*.db
*.sqlite
*.sqlite3

# Docker
docker-compose.override.yml

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo

# Logs
logs
*.log

# Coverage
coverage/
.nyc_output/

# Backup files
*.backup
EOF

# 6. Create server.js
cat > server.js << 'EOF'
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const apiRoutes = require('./src/routes/api');
const { testConnection } = require('./src/config/database');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api', apiRoutes);

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    message: 'Travel Guide API Service',
    version: '2.0.0',
    endpoints: {
      search: 'GET /api/search/:locationname',
      details: 'GET /api/details/:id?searchtype=flight/attraction',
      health: 'GET /api/health'
    }
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Endpoint not found'
  });
});

// Start server
async function startServer() {
  try {
    // Test database connection
    await testConnection();
    
    app.listen(PORT, () => {
      console.log(`🚀 Server is running on port ${PORT}`);
      console.log(`📚 API Documentation:`);
      console.log(`   GET http://localhost:${PORT}/api/search/:locationname`);
      console.log(`   GET http://localhost:${PORT}/api/details/:id?searchtype=flight/attraction`);
      console.log(`   GET http://localhost:${PORT}/api/health`);
    });
  } catch (error) {
    console.error('❌ Failed to start server:', error);
    process.exit(1);
  }
}

startServer();
EOF

# 7. Create database configuration
cat > src/config/database.js << 'EOF'
const { Sequelize } = require('sequelize');
require('dotenv').config();

const sequelize = new Sequelize(
  process.env.DB_NAME,
  process.env.DB_USER,
  process.env.DB_PASSWORD,
  {
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    dialect: 'postgres',
    logging: process.env.NODE_ENV === 'development' ? console.log : false,
    pool: {
      max: 10,
      min: 0,
      acquire: 30000,
      idle: 10000
    }
  }
);

const testConnection = async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ Database connection established successfully.');
    await sequelize.sync({ alter: true });
    console.log('✅ Database synchronized.');
  } catch (error) {
    console.error('❌ Unable to connect to the database:', error);
    process.exit(1);
  }
};

module.exports = { sequelize, testConnection };
EOF

# 8. Create models
cat > src/models/Flight.js << 'EOF'
const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Flight = sequelize.define('Flight', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  flight_name: {
    type: DataTypes.STRING(255),
    allowNull: false
  },
  flight_number: {
    type: DataTypes.STRING(50)
  },
  airline_code: {
    type: DataTypes.STRING(10)
  },
  departure_airport: {
    type: DataTypes.STRING(255),
    allowNull: false
  },
  arrival_airport: {
    type: DataTypes.STRING(255),
    allowNull: false
  },
  departure_time: {
    type: DataTypes.DATE,
    allowNull: false
  },
  arrival_time: {
    type: DataTypes.DATE,
    allowNull: false
  },
  flight_logo: {
    type: DataTypes.TEXT
  },
  fare: {
    type: DataTypes.DECIMAL(10, 2)
  },
  currency: {
    type: DataTypes.STRING(10),
    defaultValue: 'USD'
  },
  location_country: {
    type: DataTypes.STRING(100)
  },
  city: {
    type: DataTypes.STRING(100)
  },
  airport_id: {
    type: DataTypes.STRING(100)
  },
  flight_token: {
    type: DataTypes.TEXT
  },
  duration_minutes: {
    type: DataTypes.INTEGER
  },
  stops: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  }
}, {
  tableName: 'flights',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at'
});

module.exports = Flight;
EOF

cat > src/models/Attraction.js << 'EOF'
const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Attraction = sequelize.define('Attraction', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  attraction_name: {
    type: DataTypes.STRING(255),
    allowNull: false
  },
  attraction_slug: {
    type: DataTypes.STRING(255),
    unique: true,
    allowNull: false
  },
  description: {
    type: DataTypes.TEXT
  },
  additional_info: {
    type: DataTypes.JSONB
  },
  cancellation_policy: {
    type: DataTypes.TEXT
  },
  images: {
    type: DataTypes.ARRAY(DataTypes.TEXT),
    defaultValue: []
  },
  price: {
    type: DataTypes.DECIMAL(10, 2)
  },
  currency: {
    type: DataTypes.STRING(10),
    defaultValue: 'USD'
  },
  whats_includes: {
    type: DataTypes.ARRAY(DataTypes.TEXT),
    defaultValue: []
  },
  country: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  city: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  address: {
    type: DataTypes.TEXT
  },
  rating: {
    type: DataTypes.DECIMAL(3, 2)
  },
  total_reviews: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  location_slug: {
    type: DataTypes.STRING(255)
  },
  categories: {
    type: DataTypes.ARRAY(DataTypes.TEXT),
    defaultValue: []
  }
}, {
  tableName: 'attractions',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at'
});

module.exports = Attraction;
EOF

# 9. Create API service
cat > src/services/apiService.js << 'EOF'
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
EOF

# 10. Create Flight service
cat > src/services/flightService.js << 'EOF'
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
EOF

# 11. Create Attraction service
cat > src/services/attractionService.js << 'EOF'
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
EOF

# 12. Create controllers
cat > src/controllers/searchController.js << 'EOF'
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
EOF

cat > src/controllers/detailController.js << 'EOF'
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
EOF

# 13. Create routes
cat > src/routes/api.js << 'EOF'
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
EOF

# 14. Create data retrieval scripts
cat > src/scripts/fetchFlights.js << 'EOF'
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
EOF

cat > src/scripts/fetchAttractions.js << 'EOF'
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
EOF

cat > src/scripts/seedData.js << 'EOF'
require('dotenv').config();
const { exec } = require('child_process');
const { promisify } = require('util');
const execAsync = promisify(exec);

async function seedData() {
  try {
    console.log('🌱 Starting data seeding process...');
    
    console.log('1. Fetching flight data...');
    await execAsync('npm run fetch-flights');
    
    console.log('\n2. Fetching attraction data...');
    await execAsync('npm run fetch-attractions');
    
    console.log('\n✅ Data seeding completed successfully!');
  } catch (error) {
    console.error('❌ Error in data seeding:', error);
    process.exit(1);
  }
}

seedData();
EOF

# 15. Create utils helpers
cat > src/utils/helpers.js << 'EOF'
// Utility functions

function formatDate(date) {
  return new Date(date).toISOString().split('T')[0];
}

function formatCurrency(amount, currency = 'USD') {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: currency
  }).format(amount);
}

function extractLocationParts(location) {
  const parts = location.split(',').map(part => part.trim());
  return {
    city: parts[0] || location,
    country: parts[parts.length - 1] || location
  };
}

function calculateDuration(start, end) {
  const startTime = new Date(start);
  const endTime = new Date(end);
  const diffMs = endTime - startTime;
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60));
  const diffMinutes = Math.floor((diffMs % (1000 * 60 * 60)) / (1000 * 60));
  
  return `${diffHours}h ${diffMinutes}m`;
}

function validateEmail(email) {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return re.test(email);
}

module.exports = {
  formatDate,
  formatCurrency,
  extractLocationParts,
  calculateDuration,
  validateEmail
};
EOF

echo "✅ Project structure created successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Update your API key in .env file"
echo "2. Run: docker-compose up -d  (to start PostgreSQL)"
echo "3. Run: npm install           (to install dependencies)"
echo "4. Run: npm run seed-data     (to fetch initial data)"
echo "5. Run: npm run dev           (to start the API server)"
echo ""
echo "🌐 API will be available at: http://localhost:3000"