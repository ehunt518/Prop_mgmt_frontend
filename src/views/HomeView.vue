<script setup>
import { ref, onMounted } from 'vue'
import apiClient from '../services/api'

// --- STATE ---
const properties = ref([])
const isLoading = ref(true)
const pageMessage = ref({ text: '', type: '' })

// --- HELPER ---
const showMessage = (text, type) => {
  pageMessage.value = { text, type }
  setTimeout(() => { pageMessage.value.text = '' }, 5000)
}

// --- API: GET Properties ---
const fetchProperties = async () => {
  try {
    isLoading.value = true
    // Asking the backend for property data instead of income
    const response = await apiClient.get('/properties')
    properties.value = response.data
  } catch (error) {
    console.error(error)
    showMessage('Failed to load properties. Make sure your Python /properties endpoint is working!', 'error')
  } finally {
    isLoading.value = false
  }
}

// Load data on page load
onMounted(() => {
  fetchProperties()
})
</script>

<template>
  <header class="app-header">
    <h1>Property Mgmt Dashboard</h1>
  </header>

  <main class="container">

    <div v-if="pageMessage.text" :class="['feedback-banner', pageMessage.type]">
      {{ pageMessage.text }}
    </div>

    <div v-if="isLoading" class="system-text">Loading property database...</div>
    <div v-else-if="properties.length === 0" class="system-text">No properties found.</div>

    <div v-else class="property-grid">

      <div v-for="prop in properties" :key="prop.property_id" class="property-card">

        <h3 class="property-name">{{ prop.name }}</h3>

        <p class="property-address">{{ prop.address }}</p>

        <div class="blank-row"></div>

        <p class="property-tenant">
          <span class="label">Tenant:</span> {{ prop.tenant_name }}
        </p>

      </div>

    </div>

  </main>
</template>

<style scoped>
<style scoped>
/* --- 1. GLOBAL LAYOUT --- */
/* Target both the browser body AND Vue's master #app container */
:global(body), :global(#app) {
  margin: 0 !important;
  padding: 0 !important;
  max-width: 100% !important;
  width: 100%;
  background-color: #050505;
}

/* ... keep the rest of your CSS exactly the same ... */

.container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 2rem 2rem 2rem;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

/* --- 2. THE GOLDEN HEADER --- */
.app-header {
  background-color: #D4AF37; /* Gold accent */
  width: 100%;
  padding: 2.5rem 0;
  text-align: center;
  box-shadow: 0 4px 15px rgba(0,0,0,0.5);
  margin-bottom: 3rem;
}

.app-header h1 {
  margin: 0;
  color: #000000; /* Black text for contrast */
  font-size: 3rem;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 2px;
}

/* --- 3. THE GRID SYSTEM --- */
.property-grid {
  display: grid;
  /* This automatically creates as many columns as fit, making it fully responsive */
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 2.5rem;
}

/* --- 4. THE PROPERTY BOXES (CARDS) --- */
.property-card {
  background-color: #121212; /* Deep black surface */
  border: 1px solid #222;
  border-top: 5px solid #D4AF37; /* Thick Gold Accent Line */
  border-radius: 8px;
  padding: 1.8rem;
  box-shadow: 0 8px 16px rgba(0,0,0,0.4);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

/* Optional: Makes the box lift up slightly when you hover over it with a mouse */
.property-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 10px 25px rgba(212, 175, 55, 0.15); /* Very subtle gold glow */
}

/* --- 5. BOX TEXT STYLING --- */
.property-name {
  color: #D4AF37; /* White text accented with gold */
  font-size: 1.5rem;
  font-weight: bold;
  margin: 0 0 0.25rem 0;
}

.property-address {
  color: #aaaaaa; /* Slightly smaller/grey to create visual hierarchy */
  font-size: 0.95rem;
  margin: 0;
}

.blank-row {
  height: 2rem; /* Creates the requested physical space */
}

.property-tenant {
  color: #ffffff; /* Pure white text for the tenant */
  font-size: 1.15rem;
  margin: 0;
  border-top: 1px solid #333; /* A subtle line to separate the tenant data */
  padding-top: 1rem;
}

.property-tenant .label {
  color: #666;
  font-size: 0.8rem;
  text-transform: uppercase;
  letter-spacing: 1px;
}

/* System Alerts */
.system-text { color: white; text-align: center; font-size: 1.2rem; margin-top: 2rem; }
.feedback-banner { padding: 1rem; margin-bottom: 2rem; border-radius: 4px; text-align: center; font-weight: bold; }
.error { background-color: rgba(198, 40, 40, 0.2); color: #e57373; border: 1px solid #c62828; }
</style>
