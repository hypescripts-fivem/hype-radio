<script setup lang="ts">
import { computed, ref } from 'vue'
import { Lock, LogOut, Mic, Radio, Star, Users } from '@lucide/vue'
import { Badge, Button, Spinner } from '@vezironi/veyra-ui'
import Keypad from '@/components/Keypad.vue'
import { useChannelStore } from '@/stores/channel'
import { useDeviceStore } from '@/stores/device'
import { useToastStore } from '@/stores/toasts'
import { channelAccess, channelDigits, findChannel } from '@/logic/access'
import { errorText, t } from '@/utils/locale'

const channel = useChannelStore()
const device = useDeviceStore()
const toasts = useToastStore()

const MAX_DIGITS = computed(() => (device.config ? channelDigits(device.config) : 3))
const input = ref('')

const target = computed(() => (input.value ? Number(input.value) : null))

const preview = computed(() => {
  if (target.value === null || !device.player || !device.config) return { text: t('ui_enter_frequency'), tone: 'text-text-muted' }
  const access = channelAccess(target.value, device.player, device.config)
  const def = findChannel(target.value, device.config)
  if (access === 'out_of_range') return { text: errorText('out_of_range'), tone: 'text-danger' }
  if (access === 'job_locked') return { text: `${def?.label} · ${t('ui_encrypted')}`, tone: 'text-danger' }
  if (access === 'off_duty') return { text: `${def?.label} · ${t('ui_go_on_duty')}`, tone: 'text-warning' }
  if (def?.jobs) return { text: `${def.label} · ${t('ui_secure_channel')}`, tone: 'text-success' }
  if (def) return { text: def.label, tone: 'text-accent' }
  return { text: t('ui_open_channel'), tone: 'text-accent' }
})

async function connect() {
  if (target.value === null) return
  const error = await channel.Join(target.value)
  if (error) toasts.Push('error', errorText(error))
  else input.value = ''
}

async function leave() {
  const error = await channel.Leave()
  if (error) toasts.Push('error', errorText(error))
}

function toggleFavorite() {
  const current = channel.channel
  if (!current) return
  const result = channel.ToggleFavorite(current.id, current.label ?? `${t('ui_channel_short')} ${current.id}`)
  if (result === 'full') toasts.Push('error', errorText('full'))
  else toasts.Push(result === 'added' ? 'success' : 'info', t(result === 'added' ? 'ui_added_favorite' : 'ui_removed_favorite'))
}

const initials = (name: string) =>
  name
    .split(' ')
    .map((part) => part[0])
    .join('')
    .slice(0, 2)
</script>

<template>
  <div class="flex flex-1 flex-col">
    <div v-if="!channel.channel" class="flex flex-1 flex-col px-4 pt-2 pb-3">
      <p class="text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">{{ t('ui_frequency') }}</p>
      <div class="mt-2 rounded-2xl border border-border bg-bg-surface px-4 pt-3 pb-3 text-center">
        <p class="font-mono text-4xl font-bold tracking-[0.2em] tabular-nums">
          <span class="text-text-faint">{{ '0'.repeat(Math.max(0, MAX_DIGITS - input.length)) }}</span><span class="text-text-primary">{{ input }}</span>
        </p>
        <p class="mt-1 truncate text-xs font-semibold" :class="preview.tone">{{ preview.text }}</p>
      </div>

      <div class="mt-3">
        <Keypad v-model="input" :max-length="MAX_DIGITS" :submit-label="t('ui_connect')" :submit-disabled="target === null || channel.pending" @submit="connect" />
      </div>
    </div>

    <div v-else class="flex flex-1 flex-col px-4 pt-2 pb-3">
      <div class="rounded-2xl border p-3.5 transition-colors" :class="channel.selfTalking ? 'border-danger bg-danger/10' : 'border-border bg-bg-surface'">
        <div class="flex items-start justify-between">
          <div class="min-w-0">
            <p class="truncate text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">{{ channel.channel.label ?? t('ui_open_channel') }}</p>
            <p class="mt-0.5 flex items-center gap-2 font-mono text-4xl font-bold tabular-nums">
              {{ String(channel.channel.id).padStart(MAX_DIGITS, '0') }}
              <Lock v-if="channel.channel.locked" :size="18" class="text-warning" />
            </p>
          </div>
          <Badge v-if="channel.selfTalking" variant="danger" class="mt-1 !gap-1">
            <Mic :size="12" />
            {{ t('ui_tx') }}
          </Badge>
          <Badge v-else variant="outline" class="mt-1 !gap-1">
            <Users :size="12" />
            {{ channel.channel.members.length }}
          </Badge>
        </div>
        <div class="mt-3 flex gap-2">
          <Button size="sm" variant="secondary" class="flex-1 !gap-1.5" @click="toggleFavorite">
            <Star :size="14" :class="channel.IsFavorite(channel.channel.id) ? 'fill-warning text-warning' : ''" />
            {{ t('ui_favorite') }}
          </Button>
          <Button size="sm" variant="danger" class="flex-1 !gap-1.5" :disabled="channel.pending" @click="leave">
            <Spinner v-if="channel.pending" size="sm" />
            <LogOut v-else :size="14" />
            {{ t('ui_leave') }}
          </Button>
        </div>
      </div>

      <p class="mt-4 mb-1.5 text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">{{ t('ui_on_channel') }}</p>
      <TransitionGroup tag="div" class="flex flex-col gap-1.5" move-class="transition-transform duration-300">
        <div
          v-for="member in channel.sortedMembers"
          :key="member.id"
          class="flex items-center gap-3 rounded-xl border px-3 py-2.5 transition"
          :class="member.talking ? 'border-success bg-success/10' : 'border-border bg-bg-surface'"
        >
          <span
            class="flex size-8 shrink-0 items-center justify-center rounded-full text-xs font-bold"
            :class="member.talking ? 'bg-success text-black' : member.id === device.player?.id ? 'bg-accent text-accent-ink' : 'bg-bg-muted'"
          >
            <Mic v-if="member.talking" :size="15" />
            <template v-else>{{ initials(member.name) }}</template>
          </span>
          <span class="min-w-0 flex-1">
            <span class="block truncate text-sm font-semibold">{{ member.name }}</span>
            <span class="block text-[11px]" :class="member.talking ? 'font-semibold text-success' : 'text-text-muted'">
              {{ member.talking ? t('ui_talking') : t('ui_listening') }}
            </span>
          </span>
          <span v-if="member.callsign" class="shrink-0 font-mono text-xs font-semibold text-text-muted">{{ member.callsign }}</span>
        </div>
      </TransitionGroup>

      <p v-if="channel.channel.members.length <= 1" class="mt-6 flex flex-col items-center gap-2 text-center text-xs text-text-muted">
        <Radio :size="22" />
        {{ t('ui_alone') }}
      </p>
    </div>
  </div>
</template>
