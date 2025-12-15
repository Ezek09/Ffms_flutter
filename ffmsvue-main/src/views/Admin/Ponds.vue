<template>
<div class="p-6">
<h1 class="text-2xl font-bold mb-4">Ponds</h1>


<table class="table">
<thead>
<tr>
<th>ID</th>
<th>Pond Name</th>
<th>Status</th>
</tr>
</thead>
<tbody>
<tr v-for="p in ponds" :key="p.id">
<td>{{ p.id }}</td>
<td>{{ p.name }}</td>
<td>{{ p.status }}</td>
</tr>
</tbody>
</table>
</div>
</template>


<script>
import axios from "axios";
export default {
data() {
return {
ponds: []
};
},
async mounted() {
const res = await axios.get("http://127.0.0.1:8000/api/ponds");
this.ponds = res.data;
}
};
</script>