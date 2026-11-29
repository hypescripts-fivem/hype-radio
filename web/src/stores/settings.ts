import { defineStore } from 'pinia'
import { FetchNUI } from '../utils/nui'
import type { ScreenPos, Settings } from '../types'

export const SIZE_RANGE = { min: 60, max: 140, step: 10 }

const DEFAULTS: Settings = { theme: 'dark', size: 110, volume: 50, micClicks: true, showList: true, listSize: 70, devicePos: null, listPos: null }

const clamp = (value: unknown, min: number, max: number, fallback: number) =>
  typeof value === 'number' && Number.isFinite(value) ? Math.min(max, Math.max(min, Math.round(value))) : fallback

const isRatio = (n: unknown): n is number => typeof n === 'number' && Number.isFinite(n) && n >= 0 && n <= 1

function sanitizePos(value: unknown): ScreenPos | null {
  const pos = value as Partial<ScreenPos> | null | undefined
  return pos && isRatio(pos.x) && isRatio(pos.y) ? { x: pos.x, y: pos.y } : null
}

function sanitize(value: Partial<Settings> | null | undefined): Settings {
  return {
    theme: value?.theme === 'light' ? 'light' : 'dark',
    size: clamp(value?.size, SIZE_RANGE.min, SIZE_RANGE.max, DEFAULTS.size),
    volume: clamp(value?.volume, 0, 100, DEFAULTS.volume),
    micClicks: value?.micClicks !== false,
    showList: value?.showList !== false,
    listSize: clamp(value?.listSize, SIZE_RANGE.min, SIZE_RANGE.max, DEFAULTS.listSize),
    devicePos: sanitizePos(value?.devicePos),
    listPos: sanitizePos(value?.listPos),
  }
}

export const useSettingsStore = defineStore('settings', {
  state: (): Settings => ({ ...DEFAULTS }),
  actions: {
    Load(value?: Partial<Settings> | null) {
      Object.assign(this, sanitize(value))
      this.Apply()
    },
    Set(patch: Partial<Settings>) {
      const settings = sanitize({ ...this.$state, ...patch })
      Object.assign(this, settings)
      this.Apply()
      FetchNUI('settings:save', settings)
    },
    Apply() {
      const root = document.documentElement
      if (this.theme === 'light') root.dataset.theme = 'light'
      else delete root.dataset.theme
    },
  },
})
