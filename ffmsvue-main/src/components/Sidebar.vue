<template>
  <aside class="sidebar shadow-lg">
    <div class="sidebar-header text-center mb-4">
  
      <h4 class="mt-2 fw-bold text-primary">Admin Panel</h4>
    </div>

    <ul class="list-unstyled">
      <!-- Dashboard -->
      <li>
        <router-link to="/admin/dashboard" class="menu-item">
          Dashboard
        </router-link>
      </li>

      <!-- User Management -->
      <small class="section-title mt-3">USER MANAGEMENT</small>
      <li>
        <router-link to="/admin/users" class="submenu-item">
          Users
        </router-link>
      </li>

      <!-- Farm Operations -->
      <small class="section-title mt-3">FARM OPERATIONS</small>
      <li>
        <router-link to="/admin/ponds" class="menu-item">
          <i class="bi bi-droplet-fill me-2"></i>
          Manage Ponds
        </router-link>
      </li>

      <!-- Requests -->
      <small class="section-title mt-3">REQUESTS</small>
      <li>
        <router-link to="/admin/requests" class="menu-item">
          <i class="bi bi-arrow-left-right me-2"></i>
          Stock & Transfer Requests
        </router-link>
      </li>
    </ul>
  </aside>
</template>

<script setup>
// Static sidebar, no JS needed
</script>

<style scoped>
.sidebar {
  width: 220px;
  background-color: #2c3e50;
  color: white;
  padding: 20px;
  min-height: 100vh;
}

.sidebar-header {
  margin-bottom: 20px;
}

.sidebar-header img.logo {
  max-width: 80px;
  display: block;
  margin: 0 auto;
}

.sidebar ul {
  list-style: none;
  padding: 0;
}

.sidebar li {
  margin: 15px 0;
}

.sidebar a {
  color: white;
  text-decoration: none;
}

.sidebar a.router-link-active {
  font-weight: bold;
}

.section-title {
  font-size: 0.8rem;
  color: #ccc;
  margin: 10px 0 5px 0;
  display: block;
  text-transform: uppercase;
}
</style>
