<script setup lang="ts">
import { computed, ref, type Component } from 'vue'
import { useSettingsStore } from '@/stores/settings'
import { useDrag } from '@/composables/useDrag'
import { Power } from '@lucide/vue'
import { Button } from '@vezironi/veyra-ui'
import { useDeviceStore, type TabId } from '@/stores/device'
import { useChannelStore } from '@/stores/channel'
import { isNative } from '@/utils/nui'
import { t } from '@/utils/locale'
import DeviceFrame from '@/components/DeviceFrame.vue'
import StatusBar from '@/components/StatusBar.vue'
import TabBar from '@/components/TabBar.vue'
import Toasts from '@/components/Toasts.vue'
import PanicButton from '@/components/PanicButton.vue'
import PanicBanner from '@/components/PanicBanner.vue'
import MemberHud from '@/components/MemberHud.vue'
import RadioScreen from '@/screens/RadioScreen.vue'
import ChannelsScreen from '@/screens/ChannelsScreen.vue'
import ListenScreen from '@/screens/ListenScreen.vue'
import SettingsScreen from '@/screens/SettingsScreen.vue'

const device = useDeviceStore()
const channel = useChannelStore()
const settings = useSettingsStore()

const deviceEl = ref<HTMLElement | null>(null)
const deviceDrag = useDrag(
  computed(() => settings.devicePos),
  (devicePos) => settings.Set({ devicePos }),
)

const SCREENS: Record<TabId, Component> = {
  radio: RadioScreen,
  channels: ChannelsScreen,
  listen: ListenScreen,
  settings: SettingsScreen,
}
</script>

<template>
  <div class="pointer-events-none fixed inset-0 overflow-hidden">
    <MemberHud />

    <Transition
      enter-from-class="translate-y-full"
      leave-to-class="translate-y-full"
      enter-active-class="transition-transform duration-300 ease-out"
      leave-active-class="transition-transform duration-200 ease-in"
    >
      <div v-if="device.visible" ref="deviceEl" class="pointer-events-auto absolute right-[4vw] bottom-[2vh]" :style="deviceDrag.style.value ?? undefined">
        <DeviceFrame @grab="deviceDrag.start($event, deviceEl)">
          <div v-if="!device.powered" class="flex flex-1 flex-col items-center justify-center gap-2 bg-black text-text-faint">
            <Power :size="22" />
            <span class="text-[11px] font-semibold tracking-[0.18em] uppercase">{{ t('ui_off') }}</span>
          </div>
          <template v-else>
            <StatusBar />
            <PanicBanner />
            <main class="radio-scroll flex min-h-0 flex-1 flex-col overflow-y-auto">
              <component :is="SCREENS[device.tab]" />
            </main>
            <Transition
              enter-from-class="translate-y-3 opacity-0"
              leave-to-class="translate-y-3 opacity-0"
              enter-active-class="transition duration-200 ease-out"
              leave-active-class="transition duration-150 ease-in"
            >
              <PanicButton v-if="channel.channel?.emergency && device.tab === 'radio'" />
            </Transition>
            <TabBar />
          </template>
          <Toasts />
        </DeviceFrame>
      </div>
    </Transition>

    <Button v-if="!isNative && !device.visible" variant="primary" class="pointer-events-auto absolute right-6 bottom-6 shadow-lg" @click="device.visible = true">
      Open radio (preview)
    </Button>
  </div>
</template>
