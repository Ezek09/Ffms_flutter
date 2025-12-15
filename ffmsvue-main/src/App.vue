<template>
  <div class="admin-wrapper">
    <!-- Sidebar -->
    <aside class="sidebar">
  
      
      <!-- Menu items -->
      <router-link to="/admin/dashboard" class="menu-item">Dashboard</router-link>
      <router-link to="/admin/users" class="menu-item">Users</router-link>
      <router-link to="/admin/ponds" class="menu-item">Ponds</router-link>
      <router-link to="/admin/nets" class="menu-item">Nets</router-link>
      <router-link to="/admin/requests" class="menu-item">Requests</router-link>
    </aside>

    <!-- Main content -->
    <main class="content">
      <router-view></router-view>
    </main>
  </div>
</template>

<script setup>
// No extra logic needed unless you want to dynamically generate menu
</script>

<style scoped>
/* You can keep your sidebar.css styles here or import it */
</style>
