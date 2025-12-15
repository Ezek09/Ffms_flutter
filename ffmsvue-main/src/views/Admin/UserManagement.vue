<template>
  <div class="container">
    <h2 class="mb-4">User Management</h2>

    <!-- Tabs -->
    <div class="tabs mb-4">
      <button
        :class="{ active: activeTab === 'pending' }"
        @click="activeTab = 'pending'"
      >
        Pending Users
      </button>
      <button
        :class="{ active: activeTab === 'approved' }"
        @click="activeTab = 'approved'"
      >
        Approved Workers
      </button>
    </div>

    <!-- Pending Users Table -->
    <div v-if="activeTab === 'pending'">
      <div v-if="loadingPending" class="loading">Loading...</div>

      <table v-else class="users-table">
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
          <tr v-for="user in pendingUsers" :key="user.id">
            <td>{{ user.fullname }}</td>
            <td>{{ user.username }}</td>
            <td>{{ user.email }}</td>
            <td>{{ user.role }}</td>
            <td>{{ user.status }}</td>
            <td>
              <button class="approve" @click="approveUser(user.id)">APPROVE</button>
              <button class="reject" @click="rejectUser(user.id)">REJECT</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Approved Workers Table -->
    <div v-if="activeTab === 'approved'">
      <div v-if="loadingApproved" class="loading">Loading...</div>

      <table v-else class="users-table">
        <thead>
          <tr>
            <th>Fullname</th>
            <th>Username</th>
            <th>Email</th>
            <th>Phone</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="worker in approvedWorkers" :key="worker.id">
            <td>{{ worker.fullname }}</td>
            <td>{{ worker.username }}</td>
            <td>{{ worker.email }}</td>
            <td>{{ worker.phone }}</td>
            <td>{{ worker.status }}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script>
import axios from "axios";

export default {
  name: "UserManagement",

  data() {
    return {
      activeTab: "pending", // 'pending' or 'approved'
      pendingUsers: [],
      approvedWorkers: [],
      loadingPending: true,
      loadingApproved: true,
      baseURL: "http://127.0.0.1:8000/api",
    };
  },

  methods: {
    async loadPendingUsers() {
      this.loadingPending = true;
      try {
        const response = await axios.get(`${this.baseURL}/users/pending`);
        this.pendingUsers = response.data;
      } catch (error) {
        console.error("Error loading pending users:", error);
        alert("Failed to load pending users. Check console.");
      }
      this.loadingPending = false;
    },

    async loadApprovedWorkers() {
      this.loadingApproved = true;
      try {
        const response = await axios.get(`${this.baseURL}/users/workers/approved`);
        this.approvedWorkers = response.data;
      } catch (error) {
        console.error("Error loading approved workers:", error);
        alert("Failed to load approved workers. Check console.");
      }
      this.loadingApproved = false;
    },

    async approveUser(id) {
      try {
        await axios.put(`${this.baseURL}/users/${id}/approve`);
        alert("User approved!");
        this.loadPendingUsers();
        this.loadApprovedWorkers();
      } catch (error) {
        console.error("Approve failed:", error);
        alert("Failed to approve user. Check console.");
      }
    },

    async rejectUser(id) {
      try {
        await axios.put(`${this.baseURL}/users/${id}/reject`);
        alert("User rejected!");
        this.loadPendingUsers();
      } catch (error) {
        console.error("Reject failed:", error);
        alert("Failed to reject user. Check console.");
      }
    },
  },

  mounted() {
    this.loadPendingUsers();
    this.loadApprovedWorkers();
  },
};
</script>

<style scoped>
.container {
  padding: 20px;
}

.users-table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 20px;
}

.users-table th,
.users-table td {
  border: 1px solid #ddd;
  padding: 10px;
}

.approve {
  background: green;
  color: white;
  padding: 5px 10px;
  margin-right: 5px;
  cursor: pointer;
}

.reject {
  background: red;
  color: white;
  padding: 5px 10px;
  cursor: pointer;
}

.tabs {
  display: flex;
  gap: 10px;
}

.tabs button {
  padding: 8px 16px;
  border: 1px solid #ddd;
  background: #f8f8f8;
  cursor: pointer;
}

.tabs button.active {
  background: #007bff;
  color: white;
  border-color: #007bff;
}
</style>
