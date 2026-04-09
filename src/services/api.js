import axios from 'axios';

// Create a custom axios instance
const apiClient = axios.create({
  // This is your live Python Cloud Run API
  baseURL: 'https://prop-mgmt-backend-1086403645024.us-central1.run.app',
  headers: {
    'Content-Type': 'application/json',
  },
});

export default apiClient;

