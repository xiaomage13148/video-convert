<script lang="ts" setup>
import {computed} from 'vue';
import type {TaskStatus, VideoFile} from '@/types';
import {FileVideo} from 'lucide-vue-next';

const props = defineProps<{
  file: VideoFile
  status?: TaskStatus
  progress?: number
  speed?: string
  error?: string
}>();

const emit = defineEmits<{ toggle: [path: string] }>();

const statusMap: Record<TaskStatus, { tone: string; label: string }> = {
  waiting: {tone: '', label: '等待中'},
  converting: {tone: 'tone-active', label: '转换中'},
  success: {tone: 'tone-success', label: '成功'},
  failed: {tone: 'tone-error', label: '失败'},
  cancelled: {tone: '', label: '已取消'},
};
const taskState = computed(() => props.status ? statusMap[props.status] : null);
const progressPercent = computed(() => Math.min(100, Math.max(0, props.progress ?? 0)));
</script>

<template>
  <tr class="file-row" :class="{'is-selected': file.selected && !status, 'is-selectable': !status}"
      @click="!status && emit('toggle', file.path)">
    <td class="queue-check">
      <input v-if="!status" :checked="file.selected" :aria-label="`选择 ${file.name}`" class="ui-checkbox" type="checkbox"
             @click.stop @change="emit('toggle', file.path)" @keydown.enter.prevent="emit('toggle', file.path)"/>
    </td>
    <td>
      <div class="file-identity">
        <FileVideo/>
        <div class="file-identity-text">
          <span class="file-name truncate-text" :title="file.path">{{ file.name }}</span>
          <span v-if="file.codec" class="data-text meta">{{ file.codec }}</span>
        </div>
      </div>
    </td>
    <td><span class="format-label data-text">{{ file.ext.replace('.', '').toUpperCase() }}</span></td>
    <td class="queue-size data-text">{{ file.sizeFormatted }}</td>
    <td>
      <template v-if="taskState">
        <div class="task-line">
          <span class="task-status" :class="taskState.tone">
            <span class="status-dot" aria-hidden="true"/>{{ taskState.label }}
          </span>
          <span v-if="status === 'converting'" class="task-progress-text data-text">{{ progressPercent }}%<span v-if="speed" class="meta"> · {{ speed }}</span></span>
        </div>
        <div v-if="status === 'converting'" class="task-meter" aria-hidden="true">
          <div :style="{transform: `scaleX(${progressPercent / 100})`}"/>
        </div>
        <span v-if="error" class="task-error truncate-text" :title="error">{{ error }}</span>
      </template>
      <span v-else class="meta">—</span>
    </td>
  </tr>
</template>
