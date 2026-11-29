<script setup lang="ts">
import { computed, ref } from 'vue'
import { IdCard, Minus, Moon, Palette, Plus, RotateCcw, Smartphone, Sun, Volume2 } from '@lucide/vue'
import { Badge, Button, Slider, Switch } from '@vezironi/veyra-ui'
import SettingsSection from '@/components/SettingsSection.vue'
import SettingRow from '@/components/SettingRow.vue'
import { SIZE_RANGE, useSettingsStore } from '@/stores/settings'
import { useChannelStore } from '@/stores/channel'
import { useDeviceStore } from '@/stores/device'
import { useToastStore } from '@/stores/toasts'
import { t } from '@/utils/locale'

const settings = useSettingsStore()
const channel = useChannelStore()
const device = useDeviceStore()
const toasts = useToastStore()

const themes = computed(() => [
  { value: 'dark' as const, label: t('ui_dark'), icon: Moon },
  { value: 'light' as const, label: t('ui_light'), icon: Sun },
])
const resize = (key: 'size' | 'listSize', direction: number) => settings.Set({ [key]: settings[key] + direction * SIZE_RANGE.step })
const volume = computed({ get: () => settings.volume, set: (value: number) => settings.Set({ volume: value }) })
const micClicks = computed({ get: () => settings.micClicks, set: (value: boolean) => settings.Set({ micClicks: value }) })
const showList = computed({ get: () => settings.showList, set: (value: boolean) => settings.Set({ showList: value }) })

const callsign = ref(channel.callsign)

async function saveCallsign() {
  if (await channel.SetCallsign(callsign.value.trim())) {
    callsign.value = channel.callsign
    toasts.Push('success', t('ui_callsign_saved'))
  }
}
</script>

<template>
  <div class="flex flex-1 flex-col gap-5 px-4 pt-3 pb-3">
    <SettingsSection :icon="Palette" :title="t('ui_appearance')">
      <SettingRow :title="t('ui_theme')">
        <div role="tablist" class="inline-flex gap-x-1 rounded-full border border-border bg-bg-surface p-1">
          <button
            v-for="item in themes"
            :key="item.value"
            type="button"
            role="tab"
            :aria-selected="settings.theme === item.value"
            :aria-label="item.label"
            :title="item.label"
            class="flex size-7 items-center justify-center rounded-full transition-colors"
            :class="settings.theme === item.value ? 'bg-bg-muted-hover text-text-primary' : 'text-text-faint hover:text-text-primary'"
            @click="settings.Set({ theme: item.value })"
          >
            <component :is="item.icon" :size="15" />
          </button>
        </div>
      </SettingRow>
      <SettingRow :title="t('ui_size')" :description="t('ui_size_desc')">
        <div class="flex items-center gap-1">
          <Button size="sm" variant="secondary" class="!size-7 !p-0" :disabled="settings.size <= SIZE_RANGE.min" aria-label="-" @click="resize('size', -1)">
            <Minus :size="14" />
          </Button>
          <span class="w-10 text-center text-xs font-semibold tabular-nums">{{ settings.size }}%</span>
          <Button size="sm" variant="secondary" class="!size-7 !p-0" :disabled="settings.size >= SIZE_RANGE.max" aria-label="+" @click="resize('size', 1)">
            <Plus :size="14" />
          </Button>
        </div>
      </SettingRow>
      <SettingRow :title="t('ui_position')" :description="t('ui_position_desc')">
        <Button size="sm" variant="secondary" class="!gap-1" :disabled="!settings.devicePos && !settings.listPos" @click="settings.Set({ devicePos: null, listPos: null })">
          <RotateCcw :size="13" />
          {{ t('ui_reset') }}
        </Button>
      </SettingRow>
      <SettingRow v-if="device.memberList?.enabled" :title="t('ui_member_list')" :description="t('ui_member_list_desc')">
        <Switch v-model="showList" />
      </SettingRow>
      <SettingRow v-if="device.memberList?.enabled && settings.showList" :title="t('ui_list_size')" :description="t('ui_list_size_desc')">
        <div class="flex items-center gap-1">
          <Button size="sm" variant="secondary" class="!size-7 !p-0" :disabled="settings.listSize <= SIZE_RANGE.min" aria-label="-" @click="resize('listSize', -1)">
            <Minus :size="14" />
          </Button>
          <span class="w-10 text-center text-xs font-semibold tabular-nums">{{ settings.listSize }}%</span>
          <Button size="sm" variant="secondary" class="!size-7 !p-0" :disabled="settings.listSize >= SIZE_RANGE.max" aria-label="+" @click="resize('listSize', 1)">
            <Plus :size="14" />
          </Button>
        </div>
      </SettingRow>
    </SettingsSection>

    <SettingsSection :icon="Volume2" :title="t('ui_audio')">
      <div class="py-2.5">
        <div class="mb-2 flex items-center justify-between">
          <p class="text-sm font-semibold">{{ t('ui_volume') }}</p>
          <span class="text-xs font-semibold text-text-muted tabular-nums">{{ settings.volume }}%</span>
        </div>
        <Slider v-model="volume" :min="0" :max="100" :step="5" />
      </div>
      <SettingRow :title="t('ui_mic_clicks')" :description="t('ui_mic_clicks_desc')">
        <Switch v-model="micClicks" />
      </SettingRow>
    </SettingsSection>

    <SettingsSection :icon="IdCard" :title="t('ui_identity')">
      <div class="py-2.5">
        <p class="mb-2 text-sm font-semibold">{{ t('ui_callsign') }}</p>
        <form class="flex gap-2" @submit.prevent="saveCallsign">
          <input
            v-model="callsign"
            maxlength="10"
            placeholder="1-A-12"
            class="h-9 min-w-0 flex-1 rounded-md border border-border bg-bg-surface px-3 font-mono text-sm font-bold outline-none placeholder:text-text-faint focus:border-text-faint"
          />
          <Button type="submit" size="sm" variant="secondary" class="!h-9">{{ t('ui_save') }}</Button>
        </form>
      </div>
    </SettingsSection>

    <SettingsSection :icon="Smartphone" :title="t('ui_device')">
      <SettingRow :title="t('ui_status')">
        <Badge :variant="channel.channel ? 'success' : 'muted'" dot>{{ channel.channel ? t('ui_connected') : t('ui_idle') }}</Badge>
      </SettingRow>
      <SettingRow v-if="device.config?.battery" :title="t('ui_battery')">
        <span class="text-sm font-semibold tabular-nums" :class="device.battery <= 20 ? 'text-danger' : ''">{{ Math.round(device.battery) }}%</span>
      </SettingRow>
      <SettingRow v-if="device.config?.signal" :title="t('ui_signal')">
        <span class="text-sm font-semibold tabular-nums">{{ device.signal }}%</span>
      </SettingRow>
    </SettingsSection>
  </div>
</template>
