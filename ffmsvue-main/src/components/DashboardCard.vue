<template>
  <div class="dashboard-card" @click="$emit('click')">
    <div class="icon">{{ icon }}</div>
    <h3>{{ title }}</h3>
    <p>{{ description }}</p>
  </div>
</template>

<script>
export default {
  name: 'DashboardCard',
  props: ['title', 'description', 'icon'],
}
</script>

<style scoped>
.dashboard-card {
  background: white;
  padding: 20px;
  border-radius: 6px;
  box-shadow: 0 0 8px rgba(0,0,0,0.1);
  cursor: pointer;
  transition: transform 0.2s;
}
.dashboard-card:hover {
  transform: translateY(-4px);
}
.icon {
  font-size: 24px;
  margin-bottom: 10px;
}
</style>
