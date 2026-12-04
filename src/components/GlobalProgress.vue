<script lang="ts" setup>
import {computed} from 'vue';
import {useConvertStore} from '@/stores/convert';

const convertStore = useConvertStore();
const totalProgress = computed(() => Math.min(100, Math.max(0, convertStore.totalProgress)));
</script>

<template>
  <section v-if="convertStore.totalCount" class="surface batch-progress" aria-labelledby="batch-progress-title">
    <div class="batch-progress-reading">
      <h2 id="batch-progress-title" class="meta">转换进度</h2>
      <span class="batch-percent data-text">{{ totalProgress }}<span>%</span></span>
    </div>
    <div class="batch-progress-scale">
      <div class="frame-track" role="progressbar" aria-labelledby="batch-progress-title"
           :aria-valuenow="totalProgress" aria-valuemin="0" aria-valuemax="100">
        <div class="frame-track-fill" :style="{transform: `scaleX(${totalProgress / 100})`}"/>
        <svg viewBox="0 0 100 12" preserveAspectRatio="none" aria-hidden="true">
          <path d="M5 2v8m5-8v8m5-8v8m5-8v8m5-10v12m5-10v8m5-8v8m5-8v8m5-8v8m5-10v12m5-10v8m5-8v8m5-8v8m5-8v8m5-10v12m5-10v8m5-8v8m5-8v8m5-8v8"
                vector-effect="non-scaling-stroke"/>
        </svg>
      </div>
      <span class="meta data-text" :title="`已处理 ${convertStore.completedCount} / ${convertStore.totalCount} 项`">
        {{ convertStore.completedCount }} / {{ convertStore.totalCount }}
      </span>
    </div>
    <dl class="batch-stats">
      <div><dt>转换中</dt><dd class="data-text">{{ convertStore.convertingCount }}</dd></div>
      <div><dt>等待</dt><dd class="data-text">{{ convertStore.waitingCount }}</dd></div>
      <div><dt>成功</dt><dd class="data-text" :class="{'tone-success': convertStore.successCount}">{{ convertStore.successCount }}</dd></div>
      <div><dt>失败</dt><dd class="data-text" :class="{'tone-error': convertStore.failedCount}">{{ convertStore.failedCount }}</dd></div>
    </dl>
  </section>
</template>
