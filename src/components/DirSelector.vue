<script lang="ts" setup>
import {ChevronDown, Clock, FolderOpen, Loader2} from 'lucide-vue-next';
import {useFilesStore} from '@/stores/files';
import {useElectron} from '@/composables/useElectron';
import {onBeforeUnmount, onMounted, ref} from 'vue';

const filesStore = useFilesStore();
const electron = useElectron();
const showRecent = ref(false);
const recursiveScan = ref(false);
const scanError = ref('');
const recentMenu = ref<HTMLElement | null>(null);

async function selectDirectory() {
  try {
    const dir = await electron.selectDirectory();
    if (dir) {
      filesStore.setCurrentDir(dir);
      await scanDir(dir);
    }
  } catch (e: any) {
    scanError.value = e?.message || String(e);
  }
}

async function scanDir(dir: string) {
  filesStore.isLoading = true;
  showRecent.value = false;
  scanError.value = '';
  try {
    const scannedFiles = await electron.scanDirectory(dir, recursiveScan.value);
    filesStore.setFiles(scannedFiles);
    filesStore.setRecentDirs(await electron.getRecentDirs());
  } catch (e: any) {
    scanError.value = e?.message || String(e);
  } finally {
    filesStore.isLoading = false;
  }
}

async function toggleRecursive() {
  recursiveScan.value = !recursiveScan.value;
  if (filesStore.currentDir) await scanDir(filesStore.currentDir);
}

async function useRecentDir(dir: string) {
  filesStore.setCurrentDir(dir);
  await scanDir(dir);
}

async function loadRecentDirs() {
  try {
    filesStore.setRecentDirs(await electron.getRecentDirs());
    showRecent.value = !showRecent.value;
  } catch (e) {
    console.error('加载最近目录失败:', e);
  }
}

function closeRecent(e: PointerEvent) {
  if (!recentMenu.value?.contains(e.target as Node)) showRecent.value = false;
}
function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape') showRecent.value = false;
}
onMounted(() => {
  document.addEventListener('pointerdown', closeRecent);
  document.addEventListener('keydown', onKeydown);
});
onBeforeUnmount(() => {
  document.removeEventListener('pointerdown', closeRecent);
  document.removeEventListener('keydown', onKeydown);
});
</script>

<template>
  <section aria-labelledby="workspace-title">
    <div class="workspace-heading">
      <h1 id="workspace-title">批量视频转换</h1>
      <span class="meta">本地处理 · 文件无需上传</span>
    </div>

    <div class="surface source-panel">
      <span class="source-label">视频来源</span>
      <div ref="recentMenu" class="source-location">
        <button class="field directory-trigger" :aria-expanded="showRecent" aria-controls="recent-directories"
                :aria-label="filesStore.currentDir ? `当前目录：${filesStore.currentDir}，查看最近使用的目录` : '最近使用的目录'"
                :title="filesStore.currentDir || '最近使用的目录'" @click="loadRecentDirs">
          <FolderOpen/>
          <span class="truncate-text" :class="{'meta': !filesStore.currentDir}">{{ filesStore.currentDir || '未选择目录' }}</span>
          <ChevronDown class="directory-chevron" :class="{'is-open': showRecent}"/>
        </button>
        <div v-if="showRecent" id="recent-directories" class="popover directory-menu">
          <div class="directory-menu-caption meta"><Clock/>最近使用</div>
          <button v-for="dir in filesStore.recentDirs" :key="dir" :title="dir"
                  class="directory-option truncate-text" @click="useRecentDir(dir)">{{ dir }}</button>
          <p v-if="!filesStore.recentDirs.length" class="directory-menu-caption meta">暂无最近使用的目录</p>
        </div>
      </div>

      <button :disabled="filesStore.isLoading" :class="{'ui-button-primary': !filesStore.currentDir}"
              class="ui-button" @click="selectDirectory">
        <Loader2 v-if="filesStore.isLoading" class="is-spinning"/>
        {{ filesStore.isLoading ? '正在扫描…' : '选择目录' }}
      </button>

      <label class="recursive-option">
        <input :checked="recursiveScan" :disabled="filesStore.isLoading" class="ui-checkbox" type="checkbox" @change="toggleRecursive"/>
        包含子目录
      </label>
      <p v-if="scanError" class="source-error tone-error" role="alert" :title="scanError">{{ scanError }}</p>
    </div>
  </section>
</template>
