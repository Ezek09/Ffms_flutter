import axios from 'axios';


const apiClient = axios.create({
  baseURL: 'http://127.0.0.1:8000/api',
  headers: { 'Content-Type': 'application/json' },
  withCredentials: true, 
});


export const register = (data) => apiClient.post('/register', data);
export const login = (credentials) => apiClient.post('/login', credentials);
export const logout = () => apiClient.post('/logout'); 


export const getPendingUsers = () => apiClient.get('/users/pending');
export const approveUser = (id) => apiClient.put(`/users/${id}/approve`);
export const rejectUser = (id) => apiClient.put(`/users/${id}/reject`);
export const getApprovedWorkers = () => apiClient.get('/users/workers/approved');


export const getActivityLogs = () => apiClient.get('/activity-log');
export const exportActivityLogs = () => apiClient.get('/activity-log/export');

// --------------------------
// Ponds
// --------------------------
export const getAllPonds = () => apiClient.get('/ponds/all');
export const getPonds = () => apiClient.get('/ponds');
export const getPond = (id) => apiClient.get(`/ponds/${id}`);
export const createPond = (data) => apiClient.post('/ponds', data);
export const updatePond = (id, data) => apiClient.put(`/ponds/${id}`, data);
export const deletePond = (id) => apiClient.delete(`/ponds/${id}`);
export const getPondStatus = (id) => apiClient.get(`/ponds/${id}/status`);
export const getAssignedPonds = (worker_id) => apiClient.get(`/assigned-ponds?worker_id=${worker_id}`);

// --------------------------
// Nets
// --------------------------
export const getNets = () => apiClient.get('/nets');
export const getNet = (id) => apiClient.get(`/nets/${id}`);
export const createNet = (data) => apiClient.post('/nets', data);
export const updateNet = (id, data) => apiClient.put(`/nets/${id}`, data);
export const deleteNet = (id) => apiClient.delete(`/nets/${id}`);

// --------------------------
// Assignments
// --------------------------
export const getAssignments = () => apiClient.get('/assignments');
export const getAssignment = (id) => apiClient.get(`/assignments/${id}`);
export const createAssignment = (data) => apiClient.post('/assignments', data);
export const updateAssignment = (id, data) => apiClient.put(`/assignments/${id}`, data);
export const deleteAssignment = (id) => apiClient.delete(`/assignments/${id}`);
export const getAssignmentsByWorker = (user_id) => apiClient.get(`/assignments/worker/${user_id}`);

// --------------------------
// Harvest Logs
// --------------------------
export const getHarvestLogs = () => apiClient.get('/harvest-logs');
export const getHarvestLog = (id) => apiClient.get(`/harvest-logs/${id}`);
export const createHarvestLog = (data) => apiClient.post('/harvest-logs', data);
export const deleteHarvestLog = (id) => apiClient.delete(`/harvest-logs/${id}`);

// --------------------------
// Transfer Logs
// --------------------------
export const getTransferLogs = () => apiClient.get('/transfer-logs');
export const getTransferLog = (id) => apiClient.get(`/transfer-logs/${id}`);
export const createTransferLog = (data) => apiClient.post('/transfer-logs', data);
export const updateTransferLog = (id, data) => apiClient.put(`/transfer-logs/${id}`, data);
export const deleteTransferLog = (id) => apiClient.delete(`/transfer-logs/${id}`);

// --------------------------
// Stocking Logs
// --------------------------
export const getStockingLogs = () => apiClient.get('/stocking-logs');
export const createStockingLog = (data) => apiClient.post('/stocking-logs', data);
export const deleteStockingLog = (id) => apiClient.delete(`/stocking-logs/${id}`);
export const getStockingLogsByWorker = (pond_id, user_id) => apiClient.get(`/stocking-logs/${pond_id}/worker/${user_id}`);

// --------------------------
// Pond Supplies
// --------------------------
export const getPondSupplies = () => apiClient.get('/pond-supplies');
export const createPondSupply = (data) => apiClient.post('/pond-supplies', data);
export const updatePondSupplyStatus = (id, data) => apiClient.put(`/pond-supplies/${id}`, data);

// --------------------------
// Reports
// --------------------------
export const getReports = () => apiClient.get('/reports');
export const createReport = (data) => apiClient.post('/reports', data);
export const updateReport = (id, data) => apiClient.put(`/reports/${id}`, data);
export const deleteReport = (id) => apiClient.delete(`/reports/${id}`);


export const getTasks = () => apiClient.get('/tasks');
export const getTask = (id) => apiClient.get(`/tasks/${id}`);
export const updateTaskStatus = (id, data) => apiClient.put(`/tasks/${id}/status`, data);
export const assignTaskToPond = (data) => apiClient.post('/tasks/assign', data);
export const createTaskTemplate = (data) => apiClient.post('/tasks', data);
export const getTasksForPonds = () => apiClient.get('/tasks/ponds');

export const getBreederLogs = () => apiClient.get('/breederlogs');
export const createBreederLog = (data) => apiClient.post('/breederlogs', data);
export const updateBreederLog = (id, data) => apiClient.put(`/breederlogs/${id}`, data);
export const deleteBreederLog = (id) => apiClient.delete(`/breederlogs/${id}`);


export const getWaterParameters = () => apiClient.get('/water-parameters');
export const getWaterParameter = (id) => apiClient.get(`/water-parameters/${id}`);
export const createWaterParameter = (data) => apiClient.post('/water-parameters', data);

export const testAPI = () => apiClient.get('/test');
