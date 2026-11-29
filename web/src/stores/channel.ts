import { defineStore } from 'pinia'
import { FetchNUI } from '../utils/nui'
import { findChannel } from '../logic/access'
import { useDeviceStore } from './device'
import type { ChannelState, Favorite, OpenPayload, PanicAlert } from '../types'

const ALERT_MS = 30_000

async function call(event: string, data?: unknown): Promise<string | null> {
  const result = await FetchNUI(event, data)
  return result.success ? null : (result.error ?? 'unknown')
}

export const useChannelStore = defineStore('channel', {
  state: () => ({
    channel: null as ChannelState | null,
    listen: [] as ChannelState[],
    selfTalking: false,
    alerts: [] as PanicAlert[],
    favorites: [] as Favorite[],
    callsign: '',
    pending: false,
  }),
  getters: {
    definition: (state) => {
      const config = useDeviceStore().config
      return state.channel && config ? findChannel(state.channel.id, config) : undefined
    },
    sortedMembers: (state) =>
      [...(state.channel?.members ?? [])].sort((a, b) => Number(b.talking) - Number(a.talking) || a.name.localeCompare(b.name)),
    listenTalkers: (state) =>
      state.listen.flatMap((ch) => ch.members.filter((m) => m.talking).map((m) => ({ ...m, channelId: ch.id }))),
  },
  actions: {
    Load(payload: OpenPayload) {
      this.channel = payload.radio.channel ?? null
      this.listen = payload.radio.listen ?? []
      this.favorites = payload.favorites ?? []
      this.callsign = payload.callsign ?? ''
    },
    SetChannel(state: ChannelState | null) {
      this.channel = state && typeof state === 'object' && 'id' in state ? state : null
      if (!this.channel) this.selfTalking = false
    },
    SetListen(states: ChannelState[]) {
      this.listen = Array.isArray(states) ? states : []
    },
    SetTalking(data: { memberId: number; channelId: number; talking: boolean }) {
      for (const ch of [this.channel, ...this.listen]) {
        if (ch?.id !== data.channelId) continue
        const member = ch.members.find((m) => m.id === data.memberId)
        if (member) member.talking = data.talking
      }
    },
    ClearTransient() {
      this.selfTalking = false
      this.alerts = []
    },
    async Join(id: number) {
      if (this.pending) return null
      this.pending = true
      try {
        return await call('channel:join', { id })
      } finally {
        this.pending = false
      }
    },
    Leave() {
      return call('channel:leave')
    },
    AddListen(id: number) {
      return call('listen:add', { id })
    },
    RemoveListen(id: number) {
      return call('listen:remove', { id })
    },
    async SetCallsign(callsign: string) {
      const result = await FetchNUI<string>('callsign:set', { callsign })
      if (result.success) this.callsign = result.data ?? callsign
      return result.success
    },
    SendPanic() {
      return call('panic:send')
    },
    IsFavorite(id: number) {
      return this.favorites.some((f) => f.channel === id)
    },
    ToggleFavorite(id: number, label: string): 'added' | 'removed' | 'full' {
      if (this.IsFavorite(id)) {
        this.favorites = this.favorites.filter((f) => f.channel !== id)
        FetchNUI('favorites:save', { favorites: this.favorites })
        return 'removed'
      }
      if (this.favorites.length >= (useDeviceStore().config?.maxFavorites ?? 12)) return 'full'
      this.favorites = [...this.favorites, { channel: id, label }]
      FetchNUI('favorites:save', { favorites: this.favorites })
      return 'added'
    },
    RemoveFavorite(id: number) {
      this.favorites = this.favorites.filter((f) => f.channel !== id)
      FetchNUI('favorites:save', { favorites: this.favorites })
    },
    ReceivePanic(alert: PanicAlert) {
      this.alerts = [alert, ...this.alerts.filter((a) => a.memberId !== alert.memberId)]
      setTimeout(() => this.ClearPanic(alert.memberId, alert.time), ALERT_MS)
    },
    ClearPanic(memberId: number, time?: number) {
      this.alerts = this.alerts.filter((a) => a.memberId !== memberId || (time !== undefined && a.time !== time))
    },
  },
})
