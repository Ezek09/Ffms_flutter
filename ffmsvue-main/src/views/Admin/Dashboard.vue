<template>
  <div class="d-flex admin-wrapper">

    <!-- SIDEBAR -->
    <aside class="sidebar shadow-lg">
      <div class="sidebar-header text-center mb-4">
        <img src="" class="logo" alt="Logo" />
        <h4 class="mt-2 fw-bold text-primary">Admin Panel</h4>
      </div>

      <ul class="list-unstyled">

        <!-- User Management -->
        <small class="section-title">USER MANAGEMENT</small>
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

    <!-- MAIN CONTENT -->
    <main class="content">
      <router-view />
    </main>

  </div>
</template>

<script setup>
// Static sidebar, no JS needed
</script>

<style src="./assets/css/sidebar.css"></style>
