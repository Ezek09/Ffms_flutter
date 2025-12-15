<template>
  <div class="page-content">
    <h1>Stock & Transfer Requests</h1>

    <h2 class="mt-3">Stock Requests</h2>
    <table class="table table-bordered">
      <thead>
        <tr>
          <th>ID</th>
          <th>Pond</th>
          <th>User</th>
          <th>Species</th>
          <th>Quantity</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="req in stockRequests" :key="req.id">
          <td>{{ req.id }}</td>
          <td>{{ req.pond_name }}</td>
          <td>{{ req.user_name }}</td>
          <td>{{ req.species }}</td>
          <td>{{ req.quantity }}</td>
          <td>{{ req.status }}</td>
          <td>
            <button @click="approveStock(req.id)" class="btn btn-success btn-sm">Approve</button>
            <button @click="rejectStock(req.id)" class="btn btn-danger btn-sm">Reject</button>
          </td>
        </tr>
      </tbody>
    </table>

    <h2 class="mt-5">Transfer Requests</h2>
    <table class="table table-bordered">
      <thead>
        <tr>
          <th>ID</th>
          <th>From User</th>
          <th>To User</th>
          <th>From Net</th>
          <th>To Net</th>
          <th>Species</th>
          <th>Quantity</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="req in transferRequests" :key="req.id">
          <td>{{ req.id }}</td>
          <td>{{ req.from_user_name }}</td>
          <td>{{ req.to_user_name }}</td>
          <td>{{ req.from_net_name }}</td>
          <td>{{ req.to_net_name }}</td>
          <td>{{ req.species }}</td>
          <td>{{ req.quantity }}</td>
          <td>{{ req.status }}</td>
          <td>
            <button @click="approveTransfer(req.id)" class="btn btn-success btn-sm">Approve</button>
            <button @click="rejectTransfer(req.id)" class="btn btn-danger btn-sm">Reject</button>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script>
import axios from 'axios'

export default {
  name: 'Requests',
  data() {
    return {
      stockRequests: [],
      transferRequests: [],
      baseURL: 'http://127.0.0.1:8000/api',
    }
  },
  methods: {
    async loadStockRequests() {
      try {
        const res = await axios.get(`${this.baseURL}/stock-requests`)
        this.stockRequests = res.data
      } catch (err) {
        console.error('Error loading stock requests', err)
      }
    },
    async loadTransferRequests() {
      try {
        const res = await axios.get(`${this.baseURL}/transfer-requests`)
        this.transferRequests = res.data
      } catch (err) {
        console.error('Error loading transfer requests', err)
      }
    },
    async approveStock(id) {
      try {
        await axios.put(`${this.baseURL}/stock-requests/${id}`, { status: 'approved' })
        this.loadStockRequests()
      } catch (err) {
        console.error(err)
        alert('Failed to approve stock request')
      }
    },
    async rejectStock(id) {
      try {
        await axios.delete(`${this.baseURL}/stock-requests/${id}`)
        this.loadStockRequests()
      } catch (err) {
        console.error(err)
        alert('Failed to reject stock request')
      }
    },
    async approveTransfer(id) {
      try {
        await axios.put(`${this.baseURL}/transfer-requests/${id}`, { status: 'approved' })
        this.loadTransferRequests()
      } catch (err) {
        console.error(err)
        alert('Failed to approve transfer request')
      }
    },
    async rejectTransfer(id) {
      try {
        await axios.delete(`${this.baseURL}/transfer-requests/${id}`)
        this.loadTransferRequests()
      } catch (err) {
        console.error(err)
        alert('Failed to reject transfer request')
      }
    },
  },
  mounted() {
    this.loadStockRequests()
    this.loadTransferRequests()
  },
}
</script>

<style scoped>
.page-content {
  margin-left: 240px;
  padding: 20px;
}
.table {
  margin-top: 15px;
}
.btn-sm {
  padding: 2px 8px;
  font-size: 0.75rem;
}
</style>
