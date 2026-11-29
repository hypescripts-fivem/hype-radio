<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { GripVertical, Headphones, Lock, Mic, MicOff, RadioTower } from '@lucide/vue'
import { useDeviceStore } from '@/stores/device'
import { useChannelStore } from '@/stores/channel'
import { useSettingsStore } from '@/stores/settings'
import { useDrag } from '@/composables/useDrag'
import { t } from '@/utils/locale'

const device = useDeviceStore()
const channel = useChannelStore()
const settings = useSettingsStore()

const POSITIONS = {
  'top-left': { cls: 'top-[3vh] left-[1.5vw]', origin: 'top left' },
  'top-right': { cls: 'top-[3vh] right-[1.5vw]', origin: 'top right' },
  'bottom-left': { cls: 'bottom-[22vh] left-[1.5vw]', origin: 'bottom left' },
  'bottom-right': { cls: 'bottom-[3vh] right-[1.5vw]', origin: 'bottom right' },
}

const screenScale = ref(window.innerHeight / 1080)
const onResize = () => (screenScale.value = window.innerHeight / 1080)
const scale = computed(() => (screenScale.value * settings.listSize) / 100)
onMounted(() => window.addEventListener('resize', onResize))
onBeforeUnmount(() => window.removeEventListener('resize', onResize))

const el = ref<HTMLElement | null>(null)
const drag = useDrag(
  computed(() => settings.listPos),
  (listPos) => settings.Set({ listPos }),
)

const movable = computed(() => device.visible)

const visible = computed(() => !!(device.memberList?.enabled && settings.showList && device.powered && channel.channel))
const corner = computed(() => POSITIONS[device.memberList?.position ?? 'top-left'] ?? POSITIONS['top-left'])
const style = computed(() => ({
  ...(drag.style.value ?? {}),
  transform: `scale(${scale.value})`,
  transformOrigin: drag.style.value ? 'top left' : corner.value.origin,
}))

const max = computed(() => device.memberList?.max ?? 12)
const members = computed(() => channel.sortedMembers.slice(0, max.value))
const hidden = computed(() => Math.max(0, channel.sortedMembers.length - max.value))
const listenTalkers = computed(() => (device.memberList?.showListenIn ? channel.listenTalkers : []))
</script>

<template>
  <Transition enter-from-class="opacity-0" leave-to-class="opacity-0" enter-active-class="transition-opacity duration-200" leave-active-class="transition-opacity duration-200">
    <div
      v-if="visible && channel.channel"
      ref="el"
      class="absolute isolate w-56 pb-1 text-white"
      :class="[
        drag.style.value ? '' : corner.cls,
        movable ? 'pointer-events-auto cursor-grab active:cursor-grabbing' : '',
      ]"
      :style="style"
      @pointerdown="movable && drag.start($event, el)"
    >
      <div class="hud-fade pointer-events-none absolute inset-y-0 left-0 -z-10" />

      <div class="flex items-center gap-2 px-2.5 pt-2 pb-1">
        <RadioTower :size="14" :class="channel.selfTalking ? 'text-danger' : 'text-white/60'" />
        <span class="font-mono text-sm font-bold tabular-nums">{{ t('ui_channel_short') }} {{ channel.channel.id }}</span>
        <Lock v-if="channel.channel.locked" :size="11" class="text-warning" />
        <span class="min-w-0 flex-1 truncate text-[11px] font-semibold text-white/50">{{ channel.channel.label }}</span>
        <span class="text-[11px] font-semibold text-white/80 tabular-nums">{{ channel.channel.members.length }}</span>
        <GripVertical v-if="movable" :size="13" class="-mr-1 text-white/40" />
      </div>

      <ul class="flex flex-col py-0.5">
        <li
          v-for="member in members"
          :key="member.id"
          class="flex items-center gap-2 px-2.5 py-1 text-xs"
          :class="member.talking ? 'bg-linear-to-r from-success/25 to-transparent text-success' : 'text-white/85'"
        >
          <Mic v-if="member.talking" :size="12" class="shrink-0" />
          <MicOff v-else :size="12" class="shrink-0 text-white/40" />
          <span class="min-w-0 flex-1 truncate font-semibold">{{ member.name }}</span>
          <span v-if="member.callsign" class="shrink-0 font-mono text-[10px] font-bold" :class="member.talking ? '' : 'text-white/40'">{{ member.callsign }}</span>
        </li>
      </ul>

      <p v-if="hidden" class="px-2.5 pb-1 text-[10px] font-semibold text-white/40">+{{ hidden }}</p>

      <ul v-if="listenTalkers.length" class="mt-1 flex flex-col pb-0.5">
        <li v-for="talker in listenTalkers" :key="`${talker.channelId}-${talker.id}`" class="flex items-center gap-2 px-2.5 py-1 text-xs text-warning">
          <Headphones :size="12" class="shrink-0" />
          <span class="min-w-0 flex-1 truncate font-semibold">{{ talker.name }}</span>
          <span class="shrink-0 font-mono text-[10px] font-bold opacity-70">{{ t('ui_channel_short') }} {{ talker.channelId }}</span>
        </li>
      </ul>
    </div>
  </Transition>
</template>
