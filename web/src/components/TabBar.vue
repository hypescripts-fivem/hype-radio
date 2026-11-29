<script setup lang="ts">
import { Headphones, ListTree, RadioTower, Settings } from '@lucide/vue'
import { useDeviceStore, type TabId } from '@/stores/device'
import { t } from '@/utils/locale'

const device = useDeviceStore()

const TABS: { id: TabId; label: string; icon: typeof RadioTower }[] = [
  { id: 'radio', label: 'ui_tab_radio', icon: RadioTower },
  { id: 'channels', label: 'ui_tab_channels', icon: ListTree },
  { id: 'listen', label: 'ui_tab_listen', icon: Headphones },
  { id: 'settings', label: 'ui_tab_settings', icon: Settings },
]
</script>

<template>
  <nav class="grid shrink-0 grid-cols-4 border-t border-border bg-bg-surface pb-1">
    <button
      v-for="tab in TABS"
      :key="tab.id"
      type="button"
      class="relative flex flex-col items-center gap-0.5 pt-2.5 pb-1.5 text-[10px] font-semibold transition-colors"
      :class="device.tab === tab.id ? 'text-accent' : 'text-text-muted hover:text-text-primary'"
      @click="device.SetTab(tab.id)"
    >
      <span v-if="device.tab === tab.id" class="absolute top-0 h-0.5 w-8 rounded-full bg-accent" />
      <component :is="tab.icon" :size="19" :stroke-width="device.tab === tab.id ? 2.4 : 2" />
      {{ t(tab.label) }}
    </button>
  </nav>
</template>
