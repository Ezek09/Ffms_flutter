<template>
  <div class="container">
    <h2 class="my-3">Manage Ponds</h2>

    <!-- Toggle Pond Creation Form -->
    <button @click="showCreateForm = !showCreateForm" class="btn btn-primary my-3">
      {{ showCreateForm ? "Cancel" : "Add Pond" }}
    </button>

    <!-- Pond Creation Form -->
    <div v-if="showCreateForm" class="form-container border p-3 rounded bg-light">
      <input v-model="newPond.name" placeholder="Pond Name" class="form-control mb-2" required />

      <select v-model="newPond.type" class="form-select mb-2" required>
        <option value="growout">Growout</option>
        <option value="fingerlings">Fingerlings</option>
        <option value="breeders">Breeders</option>
      </select>

      <select v-model="newPond.category" class="form-select mb-2" required>
        <option value="mud">Mud</option>
        <option value="concrete">Concrete</option>
      </select>

      <input v-model.number="newPond.area" type="number" placeholder="Area" class="form-control mb-2" required />
      <input v-model="newPond.location" placeholder="Location" class="form-control mb-2" />

      <!-- Assign Worker -->
      <select v-model="newPond.worker_id" class="form-select mb-2">
        <option disabled value="">Assign Worker (optional)</option>
        <option v-for="worker in workers" :key="worker.id" :value="worker.id">
          {{ worker.fullname }}
        </option>
      </select>

      <button @click="createPond" class="btn btn-success">Save</button>
      <div v-if="formError" class="text-danger mt-2">{{ formError }}</div>
    </div>

    <!-- Loading -->
    <div v-if="loading" class="my-3">Loading ponds...</div>

    <!-- Ponds Table -->
    <table v-else class="table table-bordered mt-3">
      <thead class="table-light">
        <tr>
          <th>Name</th>
          <th>Type</th>
          <th>Category</th>
          <th>Area</th>
          <th>Location</th>
          <th>Assign Worker</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="pond in ponds" :key="pond.id">
          <td>{{ pond.name }}</td>
          <td>{{ pond.type }}</td>
          <td>{{ pond.category }}</td>
          <td>{{ pond.area }}</td>
          <td>{{ pond.location }}</td>
          <td>
            <select v-model="assignedWorker[pond.id]" class="form-select">
              <option disabled value="">Select Worker</option>
              <option v-for="worker in workers" :key="worker.id" :value="worker.id">
                {{ worker.fullname }}
              </option>
            </select>
            <button @click="assignWorker(pond.id)" class="btn btn-sm btn-primary mt-1">Assign</button>
          </td>
          <td>
            <button @click="editPond(pond)" class="btn btn-sm btn-warning">Edit</button>
            <button @click="deletePond(pond.id)" class="btn btn-sm btn-danger">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script>
import axios from "axios";

export default {
  name: "ManagePonds",
  data() {
    return {
      ponds: [],
      workers: [],
      loading: true,
      showCreateForm: false,
      formError: "",
      assignedWorker: {},
      newPond: {
        name: "",
        type: "growout",
        category: "mud",
        area: null,
        location: "",
        worker_id: "", // optional worker assignment
      },
      baseURL: "http://127.0.0.1:8000/api",
    };
  },
  methods: {
    async loadPonds() {
      this.loading = true;
      try {
        const response = await axios.get(`${this.baseURL}/ponds`);
        this.ponds = Array.isArray(response.data)
          ? response.data
          : response.data.data || [];
      } catch (error) {
        console.error("Error loading ponds:", error);
        alert("Failed to load ponds.");
      } finally {
        this.loading = false;
      }
    },
    async loadWorkers() {
      try {
        const response = await axios.get(`${this.baseURL}/users/workers/approved`);
        this.workers = response.data;
      } catch (error) {
        console.error("Error loading workers:", error);
      }
    },
    async createPond() {
      this.formError = "";
      try {
        const payload = { ...this.newPond, area: Number(this.newPond.area) };
        const response = await axios.post(`${this.baseURL}/ponds`, payload);
        const createdPond = response.data.pond ?? response.data;
        this.ponds.push(createdPond);

        // Assign worker immediately if selected
        if (this.newPond.worker_id) {
          await axios.post(`${this.baseURL}/assignments`, {
            user_id: this.newPond.worker_id,
            pond_id: createdPond.id,
            task: "Assigned to pond",
          });
        }

        this.newPond = { name: "", type: "growout", category: "mud", area: null, location: "", worker_id: "" };
        this.showCreateForm = false;
        alert("Pond created successfully" + (payload.worker_id ? " and worker assigned!" : ""));
      } catch (error) {
        console.error("Error creating pond:", error.response || error);
        this.formError = error.response?.data?.message || "Unknown error occurred";
      }
    },
    async assignWorker(pondId) {
      const workerId = this.assignedWorker[pondId];
      if (!workerId) return alert("Select a worker first");
      try {
        await axios.post(`${this.baseURL}/assignments`, {
          user_id: workerId,
          pond_id: pondId,
          task: "Assigned to pond",
        });
        alert("Worker assigned successfully");
      } catch (error) {
        console.error("Error assigning worker:", error);
        alert("Failed to assign worker.");
      }
    },
    editPond(pond) {
      alert("Edit feature not implemented yet for " + pond.name);
    },
    async deletePond(id) {
      if (!confirm("Are you sure to delete this pond?")) return;
      try {
        await axios.delete(`${this.baseURL}/ponds/${id}`);
        this.ponds = this.ponds.filter(p => p.id !== id);
      } catch (error) {
        console.error("Error deleting pond:", error);
        alert("Failed to delete pond.");
      }
    },
  },
  mounted() {
    this.loadPonds();
    this.loadWorkers();
  },
};
</script>

<style scoped>
.container {
  padding: 20px;
}
.form-container {
  margin: 20px 0;
}
.table {
  margin-top: 20px;
}
</style>
