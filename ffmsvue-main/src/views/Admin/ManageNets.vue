<template>
  <div>
    <h2>Manage Nets</h2>
    <table>
      <thead>
        <tr>
          <th>Pond</th>
          <th>Identifier</th>
          <th>Quantity</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="net in nets" :key="net.id">
          <td>{{ net.pond_name }}</td>
          <td>{{ net.identifier }}</td>
          <td>{{ net.quantity }}</td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'

const nets = ref([])

const fetchNets = async () => {
  const res = await axios.get('http://127.0.0.1:8000/api/nets')
  nets.value = res.data
}

onMounted(fetchNets)
</script>
