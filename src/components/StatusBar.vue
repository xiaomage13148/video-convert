<script lang="ts" setup>
import {computed} from 'vue';
import {useSettingsStore} from '@/stores/settings';

const settingsStore = useSettingsStore();

const gpuLabel = computed(() => {
  if (!settingsStore.gpuInfo.available) return '未检测到 GPU';
  return settingsStore.gpuInfo.name;
});

const ffmpegLabel = computed(() => {
  return settingsStore.ffmpegAvailable ? 'FFmpeg 已就绪' : 'FFmpeg 不可用';
});
</script>

<template>
  <footer class="statusbar">
    <div class="system-status">
      <span class="status-item" :title="settingsStore.ffmpegPath || ffmpegLabel">
        <span class="status-dot" :class="settingsStore.ffmpegAvailable ? 'tone-success' : 'tone-error'" aria-hidden="true"/>
        {{ ffmpegLabel }}
      </span>
      <span class="status-item" :title="gpuLabel">
        <span class="status-dot" :class="settingsStore.gpuInfo.available ? 'tone-success' : 'tone-warning'" aria-hidden="true"/>
        <span class="truncate-text">{{ gpuLabel }}</span>
      </span>
    </div>
    <span class="version meta">v1.0</span>
  </footer>
</template>
