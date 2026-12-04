<script lang="ts" setup>
import {computed} from 'vue';
import {Minus, Pause, Play, Plus, RotateCcw, Settings, Square} from 'lucide-vue-next';
import {useFilesStore} from '@/stores/files';
import {useConvertStore} from '@/stores/convert';
import {useSettingsStore} from '@/stores/settings';

const emit = defineEmits<{
  start: []
  pause: []
  resume: []
  cancel: []
  retry: []
  openSettings: []
}>();

const filesStore = useFilesStore();
const convertStore = useConvertStore();
const settingsStore = useSettingsStore();

const canStart = computed(() => filesStore.selectedCount > 0 && !convertStore.isConverting);
const isConverting = computed(() => convertStore.isConverting);
const isPaused = computed(() => convertStore.isPaused);
const hasFailed = computed(() => convertStore.failedCount > 0);
const encoderLabel = computed(() => settingsStore.settings.encoder.includes('265') || settingsStore.settings.encoder.includes('hevc') ? 'H.265' : 'H.264');
</script>

<template>
  <section class="controls" aria-label="转换操作">
    <div class="control-actions">
      <button v-if="!isConverting" :disabled="!canStart" class="ui-button ui-button-primary" @click="emit('start')">
        <Play/>开始转换
      </button>
      <template v-else>
        <button v-if="!isPaused" class="ui-button" @click="emit('pause')"><Pause/>暂停</button>
        <button v-else class="ui-button ui-button-primary" @click="emit('resume')"><Play/>继续</button>
        <button class="ui-button ui-button-danger" @click="emit('cancel')"><Square/>取消</button>
      </template>
      <button v-if="hasFailed && !isConverting" class="ui-button" @click="emit('retry')"><RotateCcw/>重试失败</button>
    </div>

    <div class="output-summary" aria-label="输出格式">
      <span class="meta">输出</span>
      <span class="data-text">MP4</span>
      <span class="output-divider" aria-hidden="true"/>
      <span class="data-text meta">{{ encoderLabel }}</span>
    </div>

    <div class="control-options">
      <div class="parallel-setting">
        <span class="meta">并行任务</span>
        <div class="stepper">
          <button :disabled="settingsStore.settings.concurrency <= 1" class="icon-button" aria-label="减少并行任务"
                  @click="settingsStore.updateSettings({ concurrency: settingsStore.settings.concurrency - 1 })"><Minus/></button>
          <output class="data-text" aria-label="并行任务数">{{ settingsStore.settings.concurrency }}</output>
          <button :disabled="settingsStore.settings.concurrency >= 6" class="icon-button" aria-label="增加并行任务"
                  @click="settingsStore.updateSettings({ concurrency: settingsStore.settings.concurrency + 1 })"><Plus/></button>
        </div>
      </div>
      <button class="ui-button" @click="emit('openSettings')"><Settings/>转换设置</button>
    </div>
  </section>
</template>
