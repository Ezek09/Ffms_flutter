// src/router/index.js
import { createRouter, createWebHistory } from 'vue-router'

// Admin Views
import AdminDashboard from '../views/Admin/Dashboard.vue'
import UserManagement from '../views/Admin/UserManagement.vue' // Combined users
import ManagePonds from '../views/Admin/ManagePonds.vue'
import ManageNets from '../views/Admin/ManageNets.vue'
import Requests from '../views/Admin/Requests.vue' // <-- New Requests page

const routes = [
  {
    path: '/',
    redirect: '/admin/dashboard', // Redirect root to dashboard
  },
  {
    path: '/admin/dashboard',
    name: 'AdminDashboard',
    component: AdminDashboard,
  },
  {
    path: '/admin/users',
    name: 'UserManagement',
    component: UserManagement,
  },
  {
    path: '/admin/ponds',
    name: 'ManagePonds',
    component: ManagePonds,
  },
  {
    path: '/admin/nets',
    name: 'ManageNets',
    component: ManageNets,
  },
  {
    path: '/admin/requests',
    name: 'Requests',
    component: Requests, // <-- added route for requests
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

export default router
