<template>
  <div class="admin-layout">
    <AdminSidebar />
    <div class="page-content">
      <AdminNavbar />

      <h1>Nets</h1>

      <ul class="list">
        <li v-for="net in nets" :key="net.id">
          Net #{{ net.id }} — {{ net.type }}
        </li>
      </ul>
    </div>
  </div>
</template>

<script>
import AdminSidebar from "@/components/AdminSidebar.vue";
import AdminNavbar from "@/components/AdminNavbar.vue";

export default {
  name: "Nets",
  components: { AdminSidebar, AdminNavbar },

  data() {
    return {
      nets: [
        { id: 1, type: "Fine Net" },
        { id: 2, type: "Large Net" },
      ],
    };
  },
};
</script>

<style scoped>
.list {
  margin-top: 20px;
}
</style>
