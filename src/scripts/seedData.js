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
