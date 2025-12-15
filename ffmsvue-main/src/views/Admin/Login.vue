<template>
  <div class="login-container">
    <!-- Logo -->
    <img
      src="https://i.pinimg.com/736x/b9/cd/67/b9cd67438e6a0377ecbd6e8054279401.jpg"
      alt="Logo"
    />

    <h2>Pond Management System</h2>
    <p>Welcome back! Please log in to continue.</p>

    <p v-if="errorMsg" class="error-msg">❌ {{ errorMsg }}</p>

    <form @submit.prevent="handleLogin">
      <input
        type="text"
        v-model="username"
        placeholder="Username"
        required
        autocomplete="username"
      />
      <input
        type="password"
        v-model="password"
        placeholder="Password"
        required
        autocomplete="current-password"
      />
      <button type="submit">Login</button>
    </form>

    <footer>
      Don’t have an account? <a href="/signup">Register</a>
    </footer>
  </div>
</template>

<script>
import { login } from "../api/api.js"; // import your api.js

export default {
  name: "Login",
  data() {
    return {
      username: "",
      password: "",
      errorMsg: "",
    };
  },
  methods: {
    async handleLogin() {
      this.errorMsg = "";
      try {
        const response = await login({
          username: this.username,
          password: this.password,
        });

        const result = response.data;

        if (result.user && result.token) {
          // Save data in localStorage or Pinia store
          localStorage.setItem("user_id", result.user.id);
          localStorage.setItem("role", result.user.role);
          localStorage.setItem("fullname", result.user.fullname);
          localStorage.setItem("token", result.token);

          // Set default Authorization header for future requests
          import.meta.env.VITE_API_TOKEN = result.token;

          // Redirect based on role
          if (result.user.role === "admin") {
            this.$router.push("/analytics");
          } else {
            this.$router.push("/worker-dashboard");
          }
        } else {
          this.errorMsg = result.message || "Login failed.";
        }
      } catch (err) {
        this.errorMsg = err.response?.data?.message || "Login failed.";
      }
    },
  },
};
</script>

<style scoped>
.login-container {
  background: #ffffff;
  padding: 2.5rem;
  border-radius: 15px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
  width: 370px;
  text-align: center;
  animation: fadeIn 0.5s ease;
}
@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(15px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}
.login-container img {
  width: 110px;
  height: 110px;
  margin-bottom: 20px;
  border-radius: 50%;
  object-fit: cover;
  border: 3px solid #0077b6;
  box-shadow: 0 0 10px rgba(0, 119, 182, 0.3);
}
.login-container h2 {
  margin-bottom: 1rem;
  font-size: 26px;
  color: #023e8a;
  font-weight: 600;
}
.login-container p {
  color: #666;
  font-size: 14px;
  margin-bottom: 20px;
}
.login-container input {
  width: 100%;
  padding: 12px;
  margin: 10px 0;
  border: 1px solid #ccc;
  border-radius: 8px;
  outline: none;
  font-size: 14px;
  transition: all 0.3s;
}
.login-container input:focus {
  border: 1px solid #0077b6;
  box-shadow: 0 0 5px rgba(0, 119, 182, 0.3);
}
.login-container button {
  width: 100%;
  padding: 12px;
  margin-top: 15px;
  background: #0077b6;
  color: white;
  font-size: 16px;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
}
.login-container button:hover {
  background: #005f8a;
  transform: translateY(-1px);
}
.login-container a {
  color: #0077b6;
  text-decoration: none;
  font-weight: 500;
}
.login-container a:hover {
  text-decoration: underline;
}
.error-msg {
  color: red;
  text-align: center;
  margin-top: 15px;
  background: #ffe5e5;
  padding: 8px;
  border-radius: 6px;
}
footer {
  text-align: center;
  margin-top: 20px;
  font-size: 13px;
  color: #777;
}
</style>
