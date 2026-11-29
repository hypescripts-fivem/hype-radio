<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { BatteryFull, BatteryLow, Lock, Mic, Volume2 } from '@lucide/vue'
import { useDeviceStore } from '@/stores/device'
import { useChannelStore } from '@/stores/channel'
import { useSettingsStore } from '@/stores/settings'
import { t } from '@/utils/locale'

const device = useDeviceStore()
const channel = useChannelStore()
const settings = useSettingsStore()

const now = ref(new Date())
const timer = setInterval(() => (now.value = new Date()), 15_000)
onBeforeUnmount(() => clearInterval(timer))

const pad = (n: number) => String(n).padStart(2, '0')
const clock = computed(() => {
  const time = device.gameTime ?? { hour: now.value.getHours(), minute: now.value.getMinutes() }
  return `${pad(time.hour)}:${pad(time.minute)}`
})
const bars = computed(() => (device.config?.signal ? Math.ceil(device.signal / 25) : 4))
</script>

<template>
  <div class="flex h-8 shrink-0 items-center justify-between px-4 text-[11px] font-semibold tracking-wide text-text-muted">
    <span class="tabular-nums text-text-primary">{{ clock }}</span>
    <span
      v-if="channel.channel"
      class="flex items-center gap-1 rounded-full px-2 py-0.5"
      :class="channel.selfTalking ? 'bg-danger text-white' : 'bg-bg-muted text-text-primary'"
    >
      <Mic v-if="channel.selfTalking" :size="10" />
      <span v-else class="text-text-muted">{{ t('ui_channel_short') }}</span>
      <span class="tabular-nums">{{ channel.channel.id }}</span>
      <Lock v-if="channel.channel.locked && !channel.selfTalking" :size="10" class="text-warning" />
    </span>
    <span class="flex items-center gap-1.5">
      <span class="flex items-center gap-0.5">
        <Volume2 :size="12" />
        <span class="tabular-nums">{{ settings.volume }}</span>
      </span>
      <template v-if="device.config?.battery">
        <BatteryLow v-if="device.battery <= 20" :size="14" class="text-danger" />
        <BatteryFull v-else :size="14" />
      </template>
      <span class="flex items-end gap-px">
        <i
          v-for="bar in 4"
          :key="bar"
          class="block w-[3px] rounded-sm"
          :class="bar <= bars ? 'bg-current' : 'bg-text-faint'"
          :style="{ height: `${3 + bar * 2}px` }"
        />
      </span>
    </span>
  </div>
</template>
