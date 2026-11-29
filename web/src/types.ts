export interface Member {
  id: number
  name: string
  callsign: string
  talking: boolean
}

export interface ChannelState {
  id: number
  label?: string
  locked: boolean
  emergency: boolean
  members: Member[]
}

export interface ChannelDef {
  id: number
  label: string
  jobs?: string[]
}

export interface Category {
  label: string
  color: string
  channels: ChannelDef[]
}

export type ListPosition = 'top-left' | 'top-right' | 'bottom-left' | 'bottom-right'

export interface MemberListConfig {
  enabled: boolean
  position: ListPosition
  showListenIn: boolean
  max: number
}

export interface RadioConfig {
  channelRange: [number, number]
  maxFavorites: number
  maxListenIn: number
  requireDuty: boolean
  categories: Category[]
  emergencyChannels: number[]
  battery: boolean
  signal: boolean
  memberList: MemberListConfig
}

export interface RadioPlayer {
  id: number
  name: string
  job: string
  onDuty: boolean
}

export type Theme = 'dark' | 'light'

export interface ScreenPos {
  x: number
  y: number
}

export interface Settings {
  theme: Theme
  size: number
  volume: number
  micClicks: boolean
  showList: boolean
  listSize: number
  devicePos: ScreenPos | null
  listPos: ScreenPos | null
}

export interface Favorite {
  channel: number
  label: string
}

export interface PanicAlert {
  memberId: number
  name: string
  callsign: string
  channelId: number
  time: number
}

export interface RadioSnapshot {
  powered: boolean
  channel: ChannelState | null
  listen: ChannelState[]
  battery: number
  signal: number
}

export interface OpenPayload {
  player: RadioPlayer
  config: RadioConfig
  settings: Settings
  favorites: Favorite[]
  callsign: string
  radio: RadioSnapshot
}

export interface InitPayload {
  lang?: string
  locale: Record<string, string>
  settings: Settings
  memberList: MemberListConfig
}

export interface GameTime {
  hour: number
  minute: number
}

export interface NuiResponse<T = unknown> {
  success: boolean
  data?: T
  error?: string
}

export type ChannelAccess = 'ok' | 'out_of_range' | 'job_locked' | 'off_duty'
