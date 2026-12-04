<script lang="ts" setup>
import {computed} from 'vue';
import {useFilesStore} from '@/stores/files';
import {useConvertStore} from '@/stores/convert';
import {ArrowRightLeft, CheckSquare, Film, Loader2, Search, Square} from 'lucide-vue-next';
import FileCard from '@/components/FileCard.vue';
import AppSelect from '@/components/AppSelect.vue';

const filesStore = useFilesStore();
const convertStore = useConvertStore();

const hasFiles = computed(() => filesStore.files.length > 0);
const isConverting = computed(() => convertStore.isConverting);
const formatOptions = computed(() => [
  {value: '', label: '全部格式'},
  ...filesStore.extensions.map(ext => ({value: ext, label: ext.replace('.', '').toUpperCase()})),
]);

function formatTotalSize(bytes: number): string {
  if (bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

function getTaskForFile(path: string) {
  const task = convertStore.taskList.find((t) => t.id === path);
  if (!task) return {};
  return {
    status: task.status,
    progress: task.progress,
    speed: task.speed,
    error: task.error,
  };
}
</script>

<template>
  <section class="surface queue-panel" aria-labelledby="queue-title">
    <header class="queue-heading">
      <div class="queue-heading-title">
        <h2 id="queue-title">转换队列</h2>
        <span class="meta queue-count">{{ filesStore.totalCount }} 个文件</span>
      </div>
      <div class="queue-tools">
        <div class="search-field">
          <Search/>
          <input v-model="filesStore.searchQuery" class="field" placeholder="搜索文件名" aria-label="搜索视频文件" type="search"/>
        </div>
        <AppSelect id="file-format" v-model="filesStore.filterExt" :options="formatOptions" class="format-filter" aria-label="筛选视频格式"/>
        <div class="selection-tools" role="group" aria-label="批量选择">
          <button :disabled="isConverting || !hasFiles" class="icon-button" aria-label="全选" title="全选" @click="filesStore.selectAll()"><CheckSquare/></button>
          <button :disabled="isConverting || !hasFiles" class="icon-button" aria-label="取消全选" title="取消全选" @click="filesStore.deselectAll()"><Square/></button>
          <button :disabled="isConverting || !hasFiles" class="icon-button" aria-label="反选" title="反选" @click="filesStore.invertSelection()"><ArrowRightLeft/></button>
        </div>
      </div>
    </header>

    <div class="queue-body" :aria-busy="filesStore.isLoading">
      <div v-if="filesStore.isLoading" class="queue-empty" role="status">
        <Loader2 class="is-spinning"/>
        <p>正在扫描视频文件…</p>
      </div>
      <div v-else-if="!hasFiles" class="queue-empty">
        <span class="empty-mark"><Film/></span>
        <h3>{{ filesStore.currentDir ? '此目录没有可转换的视频' : '选择视频所在的目录' }}</h3>
        <p class="meta">{{ filesStore.currentDir ? '可勾选「包含子目录」，或另选一个目录' : '也可以将视频文件夹拖到窗口' }}</p>
        <p class="empty-formats data-text meta">TS · MKV · AVI · MOV · WMV</p>
      </div>
      <div v-else-if="!filesStore.filteredFiles.length" class="queue-empty">
        <Search/>
        <p>没有找到匹配的视频</p>
        <button class="ui-button" @click="filesStore.searchQuery = ''; filesStore.filterExt = ''">清除筛选</button>
      </div>
      <table v-else class="queue-table" aria-labelledby="queue-title">
        <colgroup>
          <col class="queue-check-col"/>
          <col/>
          <col class="queue-format-col"/>
          <col class="queue-size-col"/>
          <col class="queue-state-col"/>
        </colgroup>
        <thead>
          <tr>
            <th scope="col"><span class="sr-only">选择</span></th>
            <th scope="col">视频文件</th>
            <th scope="col">格式</th>
            <th scope="col" class="queue-size">大小</th>
            <th scope="col">任务状态</th>
          </tr>
        </thead>
        <tbody>
          <FileCard v-for="file in filesStore.filteredFiles" :key="file.path" :file="file"
                    v-bind="getTaskForFile(file.path)" @toggle="filesStore.toggleFile"/>
        </tbody>
      </table>
    </div>

    <footer v-if="hasFiles" class="queue-footer">
      <span>显示 {{ filesStore.filteredFiles.length }} / {{ filesStore.totalCount }} 个文件</span>
      <span>已选 {{ filesStore.selectedCount }} 个<span class="footer-divider" aria-hidden="true">·</span>总大小 {{ formatTotalSize(filesStore.totalSize) }}</span>
    </footer>
  </section>
</template>
