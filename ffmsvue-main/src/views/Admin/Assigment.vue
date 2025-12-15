<template>
<div class="p-6">
<h1 class="text-2xl font-bold mb-4">Assignments</h1>


<table class="table">
<thead>
<tr>
<th>ID</th>
<th>Worker</th>
<th>Pond</th>
<th>Date Assigned</th>
</tr>
</thead>
<tbody>
<tr v-for="a in assignments" :key="a.id">
<td>{{ a.id }}</td>
<td>{{ a.worker.name }}</td>
<td>{{ a.pond.name }}</td>
<td>{{ a.date }}</td>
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
assignments: []
};
},
async mounted() {
const res = await axios.get("http://127.0.0.1:8000/api/assignments");
this.assignments = res.data;
}
};
</script>