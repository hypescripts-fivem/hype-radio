<script setup lang="ts">
import { computed } from 'vue'
import { Lock, Star, X } from '@lucide/vue'
import { EmptyState } from '@vezironi/veyra-ui'
import { useChannelStore } from '@/stores/channel'
import { useDeviceStore } from '@/stores/device'
import { useToastStore } from '@/stores/toasts'
import { channelAccess } from '@/logic/access'
import { errorText, t } from '@/utils/locale'

const channel = useChannelStore()
const device = useDeviceStore()
const toasts = useToastStore()

const categories = computed(() =>
  (device.config?.categories ?? []).map((category) => ({
    ...category,
    channels: category.channels.map((ch) => ({
      ...ch,
      access: device.player && device.config ? channelAccess(ch.id, device.player, device.config) : 'job_locked',
    })),
  })),
)

const accessText = (access: string, locked: boolean) =>
  access === 'off_duty' ? t('ui_go_on_duty') : access !== 'ok' ? t('ui_encrypted') : locked ? t('ui_secure_channel') : t('ui_open_channel')

async function connect(id: number) {
  const error = await channel.Join(id)
  if (error) toasts.Push('error', errorText(error))
  else device.SetTab('radio')
}
</script>

<template>
  <div class="flex flex-1 flex-col px-4 pt-2 pb-3">
    <div class="mb-1.5 flex items-center justify-between">
      <p class="text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">{{ t('ui_favorites') }}</p>
      <span class="text-[11px] font-semibold text-text-faint tabular-nums">{{ channel.favorites.length }}/{{ device.config?.maxFavorites }}</span>
    </div>

    <EmptyState v-if="!channel.favorites.length" :icon="Star" :title="t('ui_no_favorites')" :description="t('ui_no_favorites_desc')" class="border-0 py-4" />

    <div
      v-for="fav in channel.favorites"
      :key="fav.channel"
      class="mb-1 flex items-center gap-2.5 rounded-lg border px-2.5 py-1.5 transition-colors hover:border-text-faint hover:bg-bg-muted/60"
      :class="channel.channel?.id === fav.channel ? 'border-text-muted/60 bg-bg-muted/60' : 'border-border bg-bg-surface'"
    >
      <button type="button" class="flex min-w-0 flex-1 items-center gap-3 text-left" @click="connect(fav.channel)">
        <span class="flex size-7 shrink-0 items-center justify-center rounded-md bg-bg-muted font-mono text-xs font-bold">{{ fav.channel }}</span>
        <span class="min-w-0">
          <span class="block truncate text-sm font-semibold">{{ fav.label }}</span>
          <span class="block text-[11px] text-text-muted">{{ channel.channel?.id === fav.channel ? t('ui_connected') : t('ui_tap_connect') }}</span>
        </span>
      </button>
      <button type="button" class="rounded-full p-1 text-text-muted hover:bg-bg-muted hover:text-danger" :aria-label="t('ui_remove')" @click="channel.RemoveFavorite(fav.channel)">
        <X :size="14" />
      </button>
    </div>

    <template v-for="category in categories" :key="category.label">
      <p class="mt-4 mb-1.5 flex items-center gap-1.5 text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">
        <span class="size-1.5 rounded-full" :style="{ backgroundColor: category.color }" />
        {{ category.label }}
      </p>
      <button
        v-for="ch in category.channels"
        :key="ch.id"
        type="button"
        class="mb-1 w-full text-left flex items-center gap-2.5 rounded-lg border px-2.5 py-1.5 transition-colors"
        :class="[channel.channel?.id === ch.id ? 'border-text-muted/60 bg-bg-muted/60' : 'border-border bg-bg-surface', ch.access === 'ok' ? 'hover:border-text-faint hover:bg-bg-muted/60' : 'opacity-50']"
        @click="connect(ch.id)"
      >
        <span class="flex size-7 shrink-0 items-center justify-center rounded-md bg-bg-muted font-mono text-xs font-bold">{{ ch.id }}</span>
        <span class="min-w-0 flex-1">
          <span class="block truncate text-sm font-semibold">{{ ch.label }}</span>
          <span class="block text-[11px] text-text-muted">{{ accessText(ch.access, !!ch.jobs) }}</span>
        </span>
        <Lock v-if="ch.jobs" :size="15" :class="ch.access === 'ok' ? 'text-success' : 'text-text-muted'" />
      </button>
    </template>
  </div>
</template>
