<script setup>
import { RouterView } from 'vue-router'
</script>

<template>
  <header>
    <nav class="navbar">
      <h2>Property Mgmt Dashboard</h2>
    </nav>
  </header>

  <RouterView />
</template>

<style scoped>
.navbar {
  background-color: #2c3e50;
  color: white;
  padding: 1rem 2rem;
}
h2 { margin: 0; }
</style>
