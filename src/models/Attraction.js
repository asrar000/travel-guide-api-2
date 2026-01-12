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
