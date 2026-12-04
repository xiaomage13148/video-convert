<script lang="ts" setup>
import {computed, nextTick, onBeforeUnmount, onMounted, ref} from 'vue';
import {Check, X} from 'lucide-vue-next';
import {PRESETS, useSettingsStore} from '@/stores/settings';
import AppSelect from '@/components/AppSelect.vue';

const emit = defineEmits<{ close: [] }>();
const settingsStore = useSettingsStore();
const dialog = ref<HTMLElement | null>(null);
const closeButton = ref<HTMLButtonElement | null>(null);
let previousFocus: HTMLElement | null = null;
const isNVENC = computed(() => settingsStore.settings.encoder.includes('nvenc'));
const presetList = computed(() => isNVENC.value ? settingsStore.nvencPresets : settingsStore.cpuPresets);
const qualityMin = computed(() => isNVENC.value ? 15 : 18);
const qualityMax = computed(() => isNVENC.value ? 35 : 28);
const profileOptions = [
  {value: 'baseline', label: 'Baseline'}, {value: 'main', label: 'Main'},
  {value: 'high', label: 'High'}, {value: 'high10', label: 'High 10'},
];
function markCustom() { settingsStore.activePreset = ''; }
function handleKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape') { e.preventDefault(); emit('close'); return; }
  if (e.key !== 'Tab') return;
  const elements = dialog.value?.querySelectorAll<HTMLElement>('button:not(:disabled), input:not(:disabled), select:not(:disabled), [tabindex="0"]');
  if (!elements?.length) return;
  const first = elements[0];
  const last = elements[elements.length - 1];
  if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
  else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
}
onMounted(async () => {
  previousFocus = document.activeElement as HTMLElement;
  await nextTick();
  closeButton.value?.focus();
});
onBeforeUnmount(() => previousFocus?.focus());
</script>

<template>
  <Teleport to="body">
    <div class="settings-backdrop" @click.self="emit('close')">
      <section ref="dialog" role="dialog" aria-modal="true" aria-labelledby="settings-title" aria-describedby="settings-description"
               class="settings-dialog" @keydown="handleKeydown">
        <header class="settings-header">
          <div>
            <h2 id="settings-title">转换设置</h2>
            <p id="settings-description" class="meta">调整 MP4 输出的编码、画质和文件处理方式</p>
          </div>
          <button ref="closeButton" class="icon-button" aria-label="关闭转换设置" @click="emit('close')"><X/></button>
        </header>

        <div class="settings-body">
          <section class="settings-section" aria-labelledby="settings-presets">
            <div class="settings-section-heading">
              <h3 id="settings-presets">预设方案</h3>
              <span v-if="!settingsStore.activePreset" class="meta">当前使用自定义参数</span>
            </div>
            <div class="preset-grid">
              <button v-for="preset in PRESETS" :key="preset.name" :aria-pressed="settingsStore.activePreset === preset.name"
                      class="preset-card" @click="settingsStore.applyPreset(preset.name)">
                <span class="preset-label">{{ preset.label }}<Check v-if="settingsStore.activePreset === preset.name"/></span>
                <span class="meta">{{ preset.description }}</span>
              </button>
            </div>
          </section>

          <section class="settings-section" aria-labelledby="settings-encoding">
            <div class="settings-section-heading"><h3 id="settings-encoding">编码参数</h3></div>
            <div class="settings-group">
              <div class="settings-row">
                <label for="setting-encoder">视频编码器</label>
                <AppSelect id="setting-encoder" v-model="settingsStore.settings.encoder" :options="settingsStore.encoderOptions"
                           aria-label="视频编码器" @change="markCustom"/>
              </div>
              <div class="settings-row">
                <label for="setting-preset">编码速度</label>
                <AppSelect id="setting-preset" v-model="settingsStore.settings.preset" :options="presetList"
                           aria-label="编码速度" @change="markCustom"/>
              </div>
              <div class="settings-row">
                <label for="setting-quality">画质参数</label>
                <div>
                  <div class="quality-control">
                    <input id="setting-quality" v-model.number="settingsStore.settings.quality" :max="qualityMax" :min="qualityMin" :step="1"
                           aria-describedby="quality-hint" class="quality-range" type="range" @input="markCustom"/>
                    <output for="setting-quality" class="data-text">{{ settingsStore.settings.quality }}</output>
                  </div>
                  <p id="quality-hint" class="meta">数值越低，画质越高，文件也越大</p>
                </div>
              </div>
              <div class="settings-row">
                <label for="setting-profile">编码规格</label>
                <AppSelect id="setting-profile" v-model="settingsStore.settings.profile" :options="profileOptions"
                           aria-label="编码规格" @change="markCustom"/>
              </div>
            </div>
          </section>

          <section class="settings-section" aria-labelledby="settings-hardware">
            <div class="settings-section-heading"><h3 id="settings-hardware">硬件加速</h3></div>
            <div class="settings-group">
              <div class="settings-option">
                <div>
                  <label for="setting-cuda">CUDA 硬件解码</label>
                  <p id="cuda-description" class="meta">{{ settingsStore.isCUDAAvailable ? '使用 NVIDIA 显卡加速视频解码' : '未检测到 NVIDIA 显卡，将使用 CPU 解码' }}</p>
                </div>
                <input id="setting-cuda" v-model="settingsStore.settings.cudaEnabled" :disabled="!settingsStore.isCUDAAvailable"
                       aria-describedby="cuda-description" class="toggle" role="switch" type="checkbox"/>
              </div>
            </div>
          </section>

          <section class="settings-section" aria-labelledby="settings-files">
            <div class="settings-section-heading"><h3 id="settings-files">音频与文件</h3></div>
            <div class="settings-group">
              <div class="settings-option">
                <div>
                  <label for="setting-audio">音频直接复制</label>
                  <p id="audio-description" class="meta">尽量保留原始音质，减少重复编码</p>
                </div>
                <input id="setting-audio" v-model="settingsStore.settings.audioCopy" aria-describedby="audio-description" class="toggle" role="switch" type="checkbox"/>
              </div>
              <div class="settings-option">
                <div>
                  <label for="setting-delete">转换成功后删除原文件</label>
                  <p id="delete-description" :class="settingsStore.settings.deleteOriginal ? 'tone-error' : 'meta'">
                    {{ settingsStore.settings.deleteOriginal ? '已开启：转换成功后将永久删除源文件' : '保留源文件与转换后的文件' }}
                  </p>
                </div>
                <input id="setting-delete" v-model="settingsStore.settings.deleteOriginal" aria-describedby="delete-description" class="toggle" role="switch" type="checkbox"/>
              </div>
            </div>
          </section>
        </div>

        <footer class="settings-footer">
          <span class="meta">设置将应用于下一次转换</span>
          <button class="ui-button ui-button-primary" @click="emit('close')">完成</button>
        </footer>
      </section>
    </div>
  </Teleport>
</template>
