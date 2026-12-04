<script lang="ts" setup>
import {Minus, Square, X} from 'lucide-vue-next';
import {useElectron} from '@/composables/useElectron';
import appIcon from '../../build/icon.svg';

const electron = useElectron();
</script>

<template>
  <header class="titlebar">
    <div class="wordmark">
      <img :src="appIcon" alt="" width="20" height="20"/>
      <span>Video Convert Pro</span>
    </div>
    <div class="window-actions">
      <button class="icon-button" aria-label="最小化窗口" @click="electron.windowMinimize()"><Minus/></button>
      <button class="icon-button" aria-label="最大化或还原窗口" @click="electron.windowMaximize()"><Square/></button>
      <button class="icon-button window-close" aria-label="关闭窗口" @click="electron.windowClose()"><X/></button>
    </div>
  </header>
</template>
