import { defineStore } from 'pinia'
import axios from 'axios'
import { useProfilesStore } from './profiles'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    user: null,
    token: null,
    isAuthenticated: false
  }),

  getters: {
    currentProfileId: () => {
      const profilesStore = useProfilesStore()
      return profilesStore.activeProfileId
    }
  },

  actions: {

    async login(username, password) {
      try {
        const response = await axios.post('/api/auth/login', {
          username,
          password
        })

        this.token = response.data.token
        this.user = response.data.user

        localStorage.setItem('token', this.token)

        axios.defaults.headers.common['Authorization'] = `Bearer ${this.token}`

        this.isAuthenticated = true

        const profilesStore = useProfilesStore()
        await profilesStore.fetchProfiles()

        return { success: true }
      } catch (error) {
        console.error('Error en login:', error)
        return {
          success: false,
          message: error.response?.data?.error || 'Error al iniciar sesión'
        }
      }
    },

    async register(username, password) {
      try {
        const response = await axios.post('/api/auth/register', {
          username,
          password
        })

        this.token = response.data.token
        this.user = response.data.user

        localStorage.setItem('token', this.token)

        axios.defaults.headers.common['Authorization'] = `Bearer ${this.token}`

        this.isAuthenticated = true

        const profilesStore = useProfilesStore()
        await profilesStore.fetchProfiles()

        return { success: true }
      } catch (error) {
        console.error('Error en registro:', error)
        return {
          success: false,
          message: error.response?.data?.error || 'Error al registrar usuario'
        }
      }
    },

    logout() {
      this.user = null
      this.token = null
      this.isAuthenticated = false

      const profilesStore = useProfilesStore()
      profilesStore.resetState()

      localStorage.removeItem('token')

      delete axios.defaults.headers.common['Authorization']
    },

    async checkAuth() {
      const token = localStorage.getItem('token')

      if (!token) {
        return false
      }

      try {
        axios.defaults.headers.common['Authorization'] = `Bearer ${token}`

        const response = await axios.get('/api/auth/verify')

        this.token = token
        this.user = response.data.user
        this.isAuthenticated = true

        const profilesStore = useProfilesStore()
        await profilesStore.fetchProfiles()

        return true
      } catch (error) {
        console.error('Token inválido:', error)
        this.logout()
        return false
      }
    }
  }
})
