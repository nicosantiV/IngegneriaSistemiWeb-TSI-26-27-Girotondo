<script lang="ts">
import { defineComponent } from 'vue'
import axios from 'axios'

export default defineComponent({
    data() {
        return { status: '' }
    },
    mounted() {
        axios.get('/api/health').then((response) => {
            this.status = response.data.status
        })
    },
})
</script>

<template>
  <h1>Home</h1>
  <p>Backend: {{ status }}</p>
</template>