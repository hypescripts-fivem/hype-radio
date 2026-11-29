import { defineStore } from 'pinia'
import { FetchNUI } from '../utils/nui'
import { SetLocale } from '../utils/locale'
import { useSettingsStore } from './settings'
import { useChannelStore } from './channel'
import type { GameTime, InitPayload, MemberListConfig, OpenPayload, RadioConfig, RadioPlayer } from '../types'

export type TabId = 'radio' | 'channels' | 'listen' | 'settings'

export const useDeviceStore = defineStore('device', {
  state: () => ({
    visible: false,
    powered: false,
    player: null as RadioPlayer | null,
    config: null as RadioConfig | null,
    memberList: null as MemberListConfig | null,
    gameTime: null as GameTime | null,
    battery: 100,
    signal: 100,
    tab: 'radio' as TabId,
  }),
  actions: {
    Init(payload: InitPayload) {
      document.documentElement.lang = payload.lang || 'en'
      SetLocale(payload.locale)
      this.memberList = payload.memberList ?? null
      useSettingsStore().Load(payload.settings)
    },
    Open(payload: OpenPayload) {
      this.player = { ...payload.player }
      this.config = payload.config
      this.memberList = payload.config.memberList ?? this.memberList
      useSettingsStore().Load(payload.settings)
      useChannelStore().Load(payload)
      this.SetPower(payload.radio.powered)
      this.SetStatus(payload.radio)
      this.visible = true
    },
    Hide() {
      this.visible = false
    },
    Close() {
      this.Hide()
      FetchNUI('close')
    },
    SetPlayer(patch: Partial<RadioPlayer>) {
      if (this.player) this.player = { ...this.player, ...patch }
    },
    SetTime(time: GameTime) {
      this.gameTime = time
    },
    SetPower(powered: boolean) {
      this.powered = powered
      if (!powered) {
        this.tab = 'radio'
        useChannelStore().ClearTransient()
      }
    },
    SetStatus(status: { battery?: number; signal?: number }) {
      if (typeof status.battery === 'number') this.battery = status.battery
      if (typeof status.signal === 'number') this.signal = status.signal
    },
    SetTab(tab: TabId) {
      this.tab = tab
    },
    TogglePower() {
      return FetchNUI('power:toggle')
    },
  },
})
