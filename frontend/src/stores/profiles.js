import { defineStore } from 'pinia'
import axios from 'axios'

export const useProfilesStore = defineStore('profiles', {
  state: () => ({
    profiles: [],
    activeProfile: null,
    loading: false,
    error: null
  }),

  getters: {
    activeProfileId: (state) => state.activeProfile?.id || null,

    activeProfileName: (state) => state.activeProfile?.name || '',

    hasMultipleProfiles: (state) => state.profiles.length > 1,

    totalProfiles: (state) => state.profiles.length
  },

  actions: {
    async fetchProfiles() {
      try {
        this.loading = true
        this.error = null

        const response = await axios.get('/api/profiles')
        this.profiles = response.data

        if (!this.activeProfile && this.profiles.length > 0) {
          this.activeProfile = this.profiles[0]
          localStorage.setItem('activeProfileId', this.activeProfile.id)
        }

        return this.profiles
      } catch (error) {
        console.error('Error obteniendo perfiles:', error)
        this.error = error.response?.data?.error || 'Error al obtener los perfiles'
        throw error
      } finally {
        this.loading = false
      }
    },

    async createProfile(name) {
      try {
        this.loading = true
        this.error = null

        if (!name || name.length < 3 || name.length > 50) {
          throw new Error('El nombre debe tener entre 3 y 50 caracteres')
        }

        if (this.profiles.length >= 10) {
          throw new Error('Has alcanzado el límite máximo de 10 perfiles')
        }

        const response = await axios.post('/api/profiles', { name })
        this.profiles.push(response.data)

        return response.data
      } catch (error) {
        console.error('Error creando perfil:', error)
        this.error = error.message || error.response?.data?.error || 'Error al crear el perfil'
        throw error
      } finally {
        this.loading = false
      }
    },

    async updateProfile(profileId, name) {
      try {
        this.loading = true
        this.error = null

        if (!name || name.length < 3 || name.length > 50) {
          throw new Error('El nombre debe tener entre 3 y 50 caracteres')
        }

        const response = await axios.put(`/api/profiles/${profileId}`, { name })

        const index = this.profiles.findIndex(p => p.id === profileId)
        if (index !== -1) {
          this.profiles[index] = response.data
        }

        if (this.activeProfile?.id === profileId) {
          this.activeProfile = response.data
        }

        return response.data
      } catch (error) {
        console.error('Error actualizando perfil:', error)
        this.error = error.message || error.response?.data?.error || 'Error al actualizar el perfil'
        throw error
      } finally {
        this.loading = false
      }
    },

    async deleteProfile(profileId) {
      try {
        this.loading = true
        this.error = null

        if (this.activeProfile?.id === profileId) {
          throw new Error('No puedes eliminar el perfil activo. Cambia a otro perfil primero.')
        }

        if (this.profiles.length <= 1) {
          throw new Error('No puedes eliminar tu único perfil')
        }

        await axios.delete(`/api/profiles/${profileId}`)

        this.profiles = this.profiles.filter(p => p.id !== profileId)

        return true
      } catch (error) {
        console.error('Error eliminando perfil:', error)
        this.error = error.message || error.response?.data?.error || 'Error al eliminar el perfil'
        throw error
      } finally {
        this.loading = false
      }
    },

    async activateProfile(profileId) {
      try {
        const profile = this.profiles.find(p => p.id === profileId)

        if (!profile) {
          throw new Error('Perfil no encontrado')
        }

        this.activeProfile = profile

        localStorage.setItem('activeProfileId', profileId)

        return profile
      } catch (error) {
        console.error('Error activando perfil:', error)
        this.error = error.message || 'Error al activar el perfil'
        throw error
      }
    },

    setActiveProfile(profile) {
      this.activeProfile = profile
      if (profile?.id) {
        localStorage.setItem('activeProfileId', profile.id)
      }
    },

    restoreActiveProfile() {
      const storedProfileId = localStorage.getItem('activeProfileId')

      if (storedProfileId && this.profiles.length > 0) {
        const profile = this.profiles.find(p => p.id === storedProfileId)
        if (profile) {
          this.activeProfile = profile
        } else {
          this.activeProfile = this.profiles[0]
          localStorage.setItem('activeProfileId', this.profiles[0].id)
        }
      } else if (this.profiles.length > 0) {
        this.activeProfile = this.profiles[0]
        localStorage.setItem('activeProfileId', this.profiles[0].id)
      }
    },

    resetState() {
      this.profiles = []
      this.activeProfile = null
      this.loading = false
      this.error = null
      localStorage.removeItem('activeProfileId')
    }
  }
})
