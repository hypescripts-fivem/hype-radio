<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useDeviceStore } from '@/stores/device'
import { useSettingsStore } from '@/stores/settings'
import { t } from '@/utils/locale'

const FRAME = { width: 475, height: 1132 }
const SCREEN = { x: 109, y: 534, width: 256, height: 420 }

const BASE_HEIGHT_VH = 58

const DESIGN_WIDTH = 260
const DESIGN_HEIGHT = Math.round((DESIGN_WIDTH * SCREEN.height) / SCREEN.width)

const frameSrc = `${import.meta.env.BASE_URL}frame.png`

const pct = (value: number, total: number) => `${(value / total) * 100}%`
const screenStyle = {
  left: pct(SCREEN.x, FRAME.width),
  top: pct(SCREEN.y, FRAME.height),
  width: pct(SCREEN.width, FRAME.width),
  height: pct(SCREEN.height, FRAME.height),
}

const KEYS = {
  power: { left: '39.6%', bottom: '9%', width: '20%', height: '3.6%' },
  volumeUp: { left: '19.6%', bottom: '4.5%', width: '14%', height: '5.9%' },
  volumeDown: { left: '64.8%', bottom: '4.5%', width: '14%', height: '5.9%' },
}

const device = useDeviceStore()
const settings = useSettingsStore()

const emit = defineEmits<{ grab: [event: PointerEvent] }>()

const frameHeight = computed(() => `${(BASE_HEIGHT_VH * settings.size) / 100}vh`)

const screen = ref<HTMLElement | null>(null)
const scale = ref(1)
let observer: ResizeObserver | undefined

onMounted(() => {
  observer = new ResizeObserver(([entry]) => {
    scale.value = entry.contentRect.width / DESIGN_WIDTH
  })
  if (screen.value) observer.observe(screen.value)
})

onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <div
    class="relative cursor-grab select-none transition-[height] duration-200 active:cursor-grabbing"
    :style="{ aspectRatio: `${FRAME.width} / ${FRAME.height}`, height: frameHeight }"
    @pointerdown.self="emit('grab', $event)"
  >
    <img :src="frameSrc" alt="" draggable="false" class="pointer-events-none absolute inset-0 h-full w-full" />
    <div ref="screen" class="absolute cursor-default overflow-hidden rounded-[2px] bg-bg-base" :style="screenStyle">
      <div
        class="absolute top-0 left-0 flex origin-top-left flex-col text-text-primary"
        :style="{ width: `${DESIGN_WIDTH}px`, height: `${DESIGN_HEIGHT}px`, transform: `scale(${scale})` }"
      >
        <slot />
      </div>
    </div>

    <button type="button" :aria-label="t('ui_power')" class="absolute rounded-full transition hover:bg-white/10" :style="KEYS.power" @click="device.TogglePower()" />
    <button type="button" :aria-label="t('ui_volume_up')" class="absolute rounded-full transition hover:bg-white/10" :style="KEYS.volumeUp" @click="settings.Set({ volume: settings.volume + 10 })" />
    <button type="button" :aria-label="t('ui_volume_down')" class="absolute rounded-full transition hover:bg-white/10" :style="KEYS.volumeDown" @click="settings.Set({ volume: settings.volume - 10 })" />
  </div>
</template>
