<script setup lang="ts">
import { computed, ref } from 'vue'
import { Headphones, Plus, X } from '@lucide/vue'
import { Button, EmptyState } from '@vezironi/veyra-ui'
import { useChannelStore } from '@/stores/channel'
import { useDeviceStore } from '@/stores/device'
import { useToastStore } from '@/stores/toasts'
import { channelDigits } from '@/logic/access'
import { errorText, t } from '@/utils/locale'

const channel = useChannelStore()
const device = useDeviceStore()
const toasts = useToastStore()
const input = ref('')

const max = computed(() => device.config?.maxListenIn ?? 4)
const digits = computed(() => (device.config ? channelDigits(device.config) : 3))
const full = computed(() => channel.listen.length >= max.value)

async function add() {
  if (!input.value) return
  const error = await channel.AddListen(Number(input.value))
  if (error) toasts.Push('error', errorText(error))
  else input.value = ''
}
</script>

<template>
  <div class="flex flex-1 flex-col px-4 pt-2 pb-3">
    <div class="mb-1.5 flex items-center justify-between">
      <p class="text-[11px] font-bold tracking-[0.18em] text-text-muted uppercase">{{ t('ui_listen_title') }}</p>
      <span class="text-[11px] font-semibold text-text-faint tabular-nums">{{ channel.listen.length }}/{{ max }}</span>
    </div>

    <form v-if="!full" class="mb-3 flex gap-2" @submit.prevent="add">
      <input
        v-model="input"
        inputmode="numeric"
        :maxlength="digits"
        :placeholder="t('ui_frequency')"
        class="h-9 min-w-0 flex-1 rounded-md border border-border bg-bg-surface px-3 font-mono text-sm font-bold tabular-nums outline-none placeholder:font-sans placeholder:font-medium placeholder:text-text-faint focus:border-text-faint"
        @input="input = input.replace(/\D/g, '')"
      />
      <Button type="submit" size="sm" variant="primary" class="!h-9 !gap-1">
        <Plus :size="15" />
        {{ t('ui_add') }}
      </Button>
    </form>

    <EmptyState v-if="!channel.listen.length" :icon="Headphones" :title="t('ui_no_listen')" :description="t('ui_no_listen_desc')" class="border-0 py-4" />

    <div v-for="ch in channel.listen" :key="ch.id" class="mb-1 rounded-lg border border-border bg-bg-surface px-2.5 py-1.5">
      <div class="flex items-center gap-2.5">
        <span class="flex size-7 shrink-0 items-center justify-center rounded-md bg-bg-muted font-mono text-xs font-bold">{{ ch.id }}</span>
        <span class="min-w-0 flex-1">
          <span class="block truncate text-sm font-semibold">{{ ch.label ?? t('ui_open_channel') }}</span>
          <span class="block text-[11px] text-text-muted">{{ t('ui_people', ch.members.length) }}</span>
        </span>
        <button type="button" class="rounded-full p-1 text-text-muted hover:bg-bg-muted hover:text-danger" :aria-label="t('ui_remove')" @click="channel.RemoveListen(ch.id)">
          <X :size="14" />
        </button>
      </div>
      <div v-if="ch.members.some((m) => m.talking)" class="mt-2 flex flex-wrap gap-1">
        <span v-for="m in ch.members.filter((m) => m.talking)" :key="m.id" class="rounded-full bg-success/15 px-2 py-0.5 text-[10px] font-semibold text-success">
          {{ m.name }}
        </span>
      </div>
    </div>
  </div>
</template>
