<template>
  <header class="admin-navbar">
    <div>Welcome, {{ username }}</div>
    <button @click="$emit('logout')">Logout</button>
  </header>
</template>

<script>
export default {
  name: 'AdminNavbar',
  props: ['username'],
}
</script>

<style scoped>
.admin-navbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 20px;
  background: #42b983;
  color: white;
  border-radius: 6px;
}
button {
  background: #fff;
  color: #42b983;
  border: none;
  padding: 6px 12px;
  border-radius: 4px;
  cursor: pointer;
}
button:hover {
  background: #f0f0f0;
}
</style>
