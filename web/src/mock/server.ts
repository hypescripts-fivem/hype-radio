import tr from '../../../locales/tr.json'
import { handleMessage } from '../utils/events'
import { channelAccess, findChannel } from '../logic/access'
import type { ChannelState, Favorite, InitPayload, NuiResponse, OpenPayload, RadioConfig, RadioPlayer, Settings } from '../types'

const config: RadioConfig = {
  channelRange: [1, 999],
  maxFavorites: 12,
  maxListenIn: 4,
  requireDuty: true,
  categories: [
    {
      label: 'Police',
      color: '#3b82f6',
      channels: [
        { id: 1, label: 'Patrol 1', jobs: ['police'] },
        { id: 2, label: 'Patrol 2', jobs: ['police'] },
        { id: 3, label: 'Tactical', jobs: ['police'] },
      ],
    },
    { label: 'EMS', color: '#ef4444', channels: [{ id: 10, label: 'Emergency 1', jobs: ['ambulance'] }] },
    { label: 'Civilian', color: '#22c55e', channels: [{ id: 50, label: 'General 1' }, { id: 51, label: 'General 2' }] },
  ],
  emergencyChannels: [1, 2, 3, 10],
  battery: true,
  signal: true,
  memberList: { enabled: true, position: 'top-left', showListenIn: true, max: 12 },
}

const player: RadioPlayer = { id: 1, name: 'John Carter', job: 'police', onDuty: true }

const OTHERS = [
  { id: 7, name: 'Lena Brooks', callsign: '1-A-04' },
  { id: 9, name: 'Marco Diaz', callsign: '1-A-21' },
  { id: 12, name: 'Ava Reed', callsign: '' },
]

const params = new URLSearchParams(location.search)
const startChannel = Number(params.get('ch')) || 0

const state = {
  powered: true,
  channel: startChannel as number,
  listen: [] as number[],
  talking: new Set<number>(),
  favorites: [{ channel: 1, label: 'Patrol 1' }] as Favorite[],
  callsign: '1-A-12',
  settings: { theme: params.get('theme') === 'light' ? 'light' : 'dark', size: Number(params.get('size')) || 110, volume: 50, micClicks: true, showList: true, listSize: 70, devicePos: null, listPos: null } as Settings,
}

function channelState(id: number): ChannelState {
  const def = findChannel(id, config)
  const others = id === 1 || id === 50 ? OTHERS : OTHERS.slice(0, 1)
  return {
    id,
    label: def?.label,
    locked: !!def?.jobs,
    emergency: config.emergencyChannels.includes(id),
    members: [{ id: player.id, name: player.name, callsign: state.callsign }, ...others].map((m) => ({ ...m, talking: state.talking.has(m.id) })),
  }
}

function sync() {
  handleMessage('nui/channel', state.channel ? channelState(state.channel) : null)
  handleMessage('nui/listen', state.listen.map(channelState))
}

const ok = <T>(data?: T): NuiResponse<T> => ({ success: true, data })
const fail = (error: string): NuiResponse => ({ success: false, error })

export const mockServer = {
  initPayload(): InitPayload {
    return { lang: 'tr', locale: tr as Record<string, string>, settings: state.settings, memberList: config.memberList }
  },

  openPayload(): OpenPayload {
    return {
      player,
      config,
      settings: state.settings,
      favorites: state.favorites,
      callsign: state.callsign,
      radio: {
        powered: state.powered,
        channel: state.channel ? channelState(state.channel) : null,
        listen: state.listen.map(channelState),
        battery: 82,
        signal: 75,
      },
    }
  },

  startSimulation() {
    setInterval(() => {
      if (!state.powered || !state.channel) return
      const speaker = OTHERS[Math.floor(Math.random() * OTHERS.length)]
      state.talking = new Set(Math.random() > 0.35 ? [speaker.id] : [])
      sync()
    }, 2200)
  },

  async handle(event: string, data: any): Promise<NuiResponse> {
    switch (event) {
      case 'power:toggle':
        state.powered = !state.powered
        if (!state.powered) {
          state.channel = 0
          state.listen = []
        }
        handleMessage('nui/power', { powered: state.powered })
        sync()
        return ok()
      case 'channel:join': {
        const access = channelAccess(data.id, player, config)
        if (access !== 'ok') return fail(access)
        state.channel = data.id
        state.listen = state.listen.filter((id) => id !== data.id)
        sync()
        return ok()
      }
      case 'channel:leave':
        state.channel = 0
        sync()
        return ok()
      case 'listen:add': {
        const access = channelAccess(data.id, player, config)
        if (access !== 'ok') return fail(access)
        if (data.id === state.channel) return fail('same')
        if (state.listen.length >= config.maxListenIn) return fail('full')
        if (!state.listen.includes(data.id)) state.listen.push(data.id)
        sync()
        return ok()
      }
      case 'listen:remove':
        state.listen = state.listen.filter((id) => id !== data.id)
        sync()
        return ok()
      case 'panic:send':
        if (!state.channel || !config.emergencyChannels.includes(state.channel)) return fail('no_channel')
        handleMessage('nui/panic', { memberId: 7, name: 'Lena Brooks', callsign: '1-A-04', channelId: state.channel, time: Date.now() })
        return ok()
      case 'callsign:set':
        state.callsign = String(data.callsign ?? '').slice(0, 10)
        sync()
        return ok(state.callsign)
      case 'settings:save':
        state.settings = data
        return ok(data)
      case 'favorites:save':
        state.favorites = data.favorites
        return ok(data.favorites)
      default:
        return ok()
    }
  },
}
