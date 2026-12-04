<script lang="ts" setup>
import {computed, nextTick, ref, watch} from 'vue';
import {useConvertStore} from '@/stores/convert';
import {ArrowDown, ChevronRight, Download, Search, Terminal, Trash2} from 'lucide-vue-next';
import AppSelect from '@/components/AppSelect.vue';

const convertStore = useConvertStore();

const searchQuery = ref('');
const levelFilter = ref<string>('');
const levelOptions = [
  {value: '', label: '全部'}, {value: 'info', label: '信息'},
  {value: 'warn', label: '警告'}, {value: 'error', label: '错误'},
];
const autoScroll = ref(true);
const collapsed = ref(true);
const logContainer = ref<HTMLElement | null>(null);

const filteredLogs = computed(() => {
  let result = convertStore.logs;
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase();
    result = result.filter((l) => l.message.toLowerCase().includes(query));
  }
  if (levelFilter.value) {
    result = result.filter((l) => l.level === levelFilter.value);
  }
  return result;
});

const logCount = computed(() => convertStore.logs.length);

function formatTime(ts: number): string {
  const d = new Date(ts);
  return d.toLocaleTimeString('zh-CN', {hour12: false});
}

function levelClass(level: string): string {
  switch (level) {
    case 'error':
      return 'tone-error';
    case 'warn':
      return 'tone-warning';
    default:
      return 'meta';
  }
}

function levelLabel(level: string): string {
  switch (level) {
    case 'error':
      return 'ERROR';
    case 'warn':
      return 'WARN';
    default:
      return 'INFO';
  }
}

function scrollToBottom() {
  if (!autoScroll.value || !logContainer.value) return;
  nextTick(() => {
    if (logContainer.value) {
      logContainer.value.scrollTop = logContainer.value.scrollHeight;
    }
  });
}

watch(() => convertStore.logs.length, () => {
  scrollToBottom();
});
watch(collapsed, (value) => {
  if (!value) scrollToBottom();
});

async function exportLogs() {
  const content = convertStore.logs
      .map((l) => `[${formatTime(l.timestamp)}] [${levelLabel(l.level)}] ${l.message}`)
      .join('\n');

  const blob = new Blob([content], {type: 'text/plain'});
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `convert-log-${new Date().toISOString().slice(0, 10)}.txt`;
  a.click();
  URL.revokeObjectURL(url);
}
</script>

<template>
  <section class="surface log-panel" aria-label="运行日志">
    <header class="log-heading">
      <button class="log-toggle" :aria-expanded="!collapsed" aria-controls="conversion-logs" @click="collapsed = !collapsed">
        <ChevronRight class="disclosure-icon" :class="{'is-open': !collapsed}"/>
        <Terminal/>
        <span>运行日志</span>
        <span class="meta log-count">{{ logCount }} 条</span>
      </button>
      <div v-if="!collapsed" class="log-tools">
        <div class="search-field">
          <Search/>
          <input v-model="searchQuery" class="field" placeholder="搜索日志" aria-label="搜索运行日志" type="search"/>
        </div>
        <AppSelect id="log-level" v-model="levelFilter" :options="levelOptions" size="sm" class="log-filter" aria-label="筛选日志级别"/>
        <button class="icon-button" :disabled="!logCount" aria-label="导出日志" title="导出日志" @click="exportLogs"><Download/></button>
        <button class="icon-button" :disabled="!logCount" aria-label="清空日志" title="清空日志" @click="convertStore.clearLogs()"><Trash2/></button>
        <button class="icon-button" :class="{'is-active': autoScroll}" :aria-pressed="autoScroll"
                aria-label="自动滚动" title="自动滚动" @click="autoScroll = !autoScroll"><ArrowDown/></button>
      </div>
    </header>

    <div v-show="!collapsed" id="conversion-logs" ref="logContainer" class="log-body">
      <div v-for="(log, i) in filteredLogs" :key="i" class="log-entry">
        <time class="data-text meta">{{ formatTime(log.timestamp) }}</time>
        <span :class="levelClass(log.level)">{{ levelOptions.find(option => option.value === log.level)?.label }}</span>
        <span class="log-message">{{ log.message }}</span>
      </div>
      <p v-if="!filteredLogs.length" class="log-empty meta">{{ logCount ? '没有匹配的日志' : '开始转换后，运行信息将在这里显示' }}</p>
    </div>
  </section>
</template>
