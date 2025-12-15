<template>
  <div class="admin-layout">
    <AdminSidebar />
    <div class="page-content">
      <h1>Users</h1>

      <table class="table">
        <thead>
          <tr>
            <th>Fullname</th>
            <th>Username</th>
            <th>Email</th>
            <th>Role</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="user in users" :key="user.id">
            <td>{{ user.fullname }}</td>
            <td>{{ user.username }}</td>
            <td>{{ user.email }}</td>
            <td>{{ user.role || 'Worker' }}</td>
            <td>{{ user.status }}</td>
            <td>
              <button v-if="user.status==='pending'" @click="approveUser(user.id)" class="btn btn-success btn-sm">Approve</button>
              <button v-if="user.status==='pending'" @click="rejectUser(user.id)" class="btn btn-danger btn-sm">Reject</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script>
import axios from "axios";
import AdminSidebar from "@/components/AdminSidebar.vue";

export default {
  name: "Users",
  components: { AdminSidebar },
  data() {
    return {
      users: [],
      baseURL: "http://127.0.0.1:8000/api",
    };
  },
  methods: {
    async loadUsers() {
      try {
        const pending = await axios.get(`${this.baseURL}/users/pending`);
        const approved = await axios.get(`${this.baseURL}/users/workers/approved`);
        this.users = [...pending.data, ...approved.data];
      } catch (error) {
        console.error("Error loading users:", error);
      }
    },
    async approveUser(id) {
      try {
        await axios.put(`${this.baseURL}/users/${id}/approve`);
        this.loadUsers();
      } catch (error) {
        console.error("Failed to approve:", error);
      }
    },
    async rejectUser(id) {
      try {
        await axios.put(`${this.baseURL}/users/${id}/reject`);
        this.loadUsers();
      } catch (error) {
        console.error("Failed to reject:", error);
      }
    },
  },
  mounted() {
    this.loadUsers();
  },
};
</script>

<style scoped>
.page-content {
  margin-left: 240px;
  padding: 20px;
}
.table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 20px;
}
.table th, .table td {
  border: 1px solid #ddd;
  padding: 8px;
}
.btn-sm {
  padding: 2px 8px;
  margin-right: 5px;
}
</style>
