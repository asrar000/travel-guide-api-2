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
