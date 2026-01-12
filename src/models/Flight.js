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
