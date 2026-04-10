<script setup>
import { ref, onMounted } from 'vue'
import apiClient from '../services/api'

// --- STATE: Data & UI ---
const records = ref([])
const isLoading = ref(true)
const pageMessage = ref({ text: '', type: '' }) // To show success/error feedback

// --- STATE: Form Data ---
const newRecord = ref({
  property_id: '',
  income_id: '',
  amount: '',
  date: '',
  description: ''
})

// --- HELPER: Show Feedback Message ---
const showMessage = (text, type) => {
  pageMessage.value = { text, type }
  // Auto-hide the message after 5 seconds
  setTimeout(() => { pageMessage.value.text = '' }, 5000)
}

// --- API: GET Records ---
const fetchIncomeRecords = async () => {
  try {
    isLoading.value = true
    const response = await apiClient.get('/income')
    records.value = response.data
  } catch (error) {
    console.error(error)
    showMessage('Failed to load records from the database.', 'error')
  } finally {
    isLoading.value = false
  }
}

// --- API: POST (Add) Record ---
const submitIncome = async () => {
  try {
    // 1. Separate the property_id from the JSON body
    const propId = newRecord.value.property_id

    // 2. Build the payload matching your Python Pydantic model
    const payload = {
      income_id: parseInt(newRecord.value.income_id),
      amount: parseFloat(newRecord.value.amount),
      date: newRecord.value.date,
      description: String(newRecord.value.description)
    }

    // 3. Send the POST request to your backend URL: /income/{property_id}
    await apiClient.post(`/income/${propId}`, payload)

    // 4. Show success feedback
    showMessage(`Success! Income record ${payload.income_id} added.`, 'success')

    // 5. Clear the form
    newRecord.value = { property_id: '', income_id: '', amount: '', date: '', description: '' }

    // 6. Refresh the table to show the new data
    await fetchIncomeRecords()

  } catch (error) {
    console.error(error)
    // Extract the detail message from FastAPI if it exists
    const errorMsg = error.response?.data?.detail || 'Failed to add record.'
    showMessage(`Error: ${errorMsg}`, 'error')
  }
}

// --- API: DELETE Record ---
const deleteIncome = async (incomeId) => {
  // Confirm before deleting
  if (!confirm(`Are you sure you want to delete income record ${incomeId}?`)) return;

  try {
    // Call your DELETE /delete/{income_id} endpoint
    await apiClient.delete(`/delete/${incomeId}`)

    showMessage(`Income record ${incomeId} successfully deleted.`, 'success')
    await fetchIncomeRecords() // Refresh the table

  } catch (error) {
    console.error(error)
    const errorMsg = error.response?.data?.detail || 'Failed to delete record.'
    showMessage(`Delete Error: ${errorMsg}`, 'error')
  }
}

// Load data on page load
onMounted(() => {
  fetchIncomeRecords()
})
</script>

<template>
  <main class="container">

    <div v-if="pageMessage.text" :class="['feedback-banner', pageMessage.type]">
      {{ pageMessage.text }}
    </div>

    <section class="form-section">
      <h2>Add New Income</h2>
      <form @submit.prevent="submitIncome" class="add-form">
        <div class="form-group">
          <label>Property ID</label>
          <input type="number" v-model="newRecord.property_id" required placeholder="e.g., 2">
        </div>
        <div class="form-group">
          <label>Income ID</label>
          <input type="number" v-model="newRecord.income_id" required>
        </div>
        <div class="form-group">
          <label>Amount ($)</label>
          <input type="number" step="0.01" v-model="newRecord.amount" required>
        </div>
        <div class="form-group">
          <label>Date</label>
          <input type="date" v-model="newRecord.date" required>
        </div>
        <div class="form-group">
          <label>Description</label>
          <input type="text" v-model="newRecord.description" required>
        </div>
        <button type="submit" class="submit-btn">Save Record</button>
      </form>
    </section>

    <hr />

    <h2>Income Records</h2>
    <div v-if="isLoading">Loading data...</div>
    <div v-else-if="records.length === 0">No records found.</div>
    <table v-else class="data-table">
      <thead>
        <tr>
          <th>Income ID</th>
          <th>Amount ($)</th>
          <th>Date</th>
          <th>Description</th>
          <th>Actions</th> </tr>
      </thead>
      <tbody>
        <tr v-for="record in records" :key="record.income_id">
          <td>{{ record.income_id }}</td>
          <td>{{ record.amount }}</td>
          <td>{{ record.date }}</td>
          <td>{{ record.description }}</td>
          <td>
            <button @click="deleteIncome(record.income_id)" class="delete-btn">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>

  </main>
</template>

<style scoped>
/* Basic wireframe styling */
.container { max-width: 900px; margin: 2rem auto; font-family: sans-serif; }
.form-section { background: #f9f9f9; padding: 1.5rem; border-radius: 8px; margin-bottom: 2rem; }
.add-form { display: flex; flex-wrap: wrap; gap: 1rem; align-items: flex-end; }
.form-group { display: flex; flex-direction: column; }
.form-group input { padding: 8px; width: 140px; }
.submit-btn { padding: 10px 16px; background: #2e7d32; color: white; border: none; cursor: pointer; }
.delete-btn { padding: 6px 10px; background: #c62828; color: white; border: none; cursor: pointer; border-radius: 4px; }
.data-table { width: 100%; border-collapse: collapse; margin-top: 1rem; }
.data-table th, .data-table td { border: 1px solid #ddd; padding: 12px; text-align: left; }
.data-table th { background-color: #f4f4f4; }
.feedback-banner { padding: 1rem; margin-bottom: 1rem; border-radius: 4px; text-align: center; font-weight: bold; }
.success { background-color: #e8f5e9; color: #2e7d32; border: 1px solid #a5d6a7; }
.error { background-color: #ffebee; color: #c62828; border: 1px solid #ef9a9a; }
hr { margin: 2rem 0; border: 0; border-top: 1px solid #ccc; }
</style>
