<script setup lang="ts">
import { onBeforeUnmount, ref } from 'vue'
import { Siren } from '@lucide/vue'
import { useChannelStore } from '@/stores/channel'
import { useToastStore } from '@/stores/toasts'
import { errorText, t } from '@/utils/locale'

const HOLD_MS = 1200

const channel = useChannelStore()
const toasts = useToastStore()

const progress = ref(0)
let frame = 0
let startedAt = 0

function tick() {
  progress.value = Math.min(1, (performance.now() - startedAt) / HOLD_MS)
  if (progress.value >= 1) return fire()
  frame = requestAnimationFrame(tick)
}

function start() {
  startedAt = performance.now()
  frame = requestAnimationFrame(tick)
}

function stop() {
  cancelAnimationFrame(frame)
  progress.value = 0
}

async function fire() {
  stop()
  const error = await channel.SendPanic()
  if (error) toasts.Push('info', errorText(error))
  else toasts.Push('error', t('ui_panic_sent'))
}

onBeforeUnmount(stop)
</script>

<template>
  <div class="shrink-0 px-4 pb-2.5">
    <button
      type="button"
      class="relative flex h-11 w-full touch-none items-center justify-center gap-2 overflow-hidden rounded-2xl bg-danger/15 text-sm font-extrabold tracking-wider text-danger ring-1 ring-danger/50 transition select-none hover:bg-danger/25"
      @pointerdown="start"
      @pointerup="stop"
      @pointerleave="stop"
      @pointercancel="stop"
    >
      <span class="absolute inset-y-0 left-0 bg-danger" :style="{ width: `${progress * 100}%` }" />
      <Siren :size="18" class="relative" :class="progress > 0 ? 'text-white' : ''" />
      <span class="relative" :class="progress > 0 ? 'text-white' : ''">{{ progress > 0 ? t('ui_keep_holding') : t('ui_hold_panic') }}</span>
    </button>
  </div>
</template>
