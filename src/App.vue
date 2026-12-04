<script lang="ts" setup>
import TitleBar from '@/components/TitleBar.vue';
import StatusBar from '@/components/StatusBar.vue';
import HomeView from '@/views/HomeView.vue';
</script>

<template>
  <div class="app-shell">
    <TitleBar/>
    <HomeView/>
    <StatusBar/>
  </div>
</template>
