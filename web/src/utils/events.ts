import { useDeviceStore } from '../stores/device'
import { useChannelStore } from '../stores/channel'
import { useToastStore, type ToastType } from '../stores/toasts'
import type { ChannelState, GameTime, InitPayload, OpenPayload, PanicAlert, RadioPlayer } from '../types'

const handlers: Record<string, (payload: any) => void> = {
  'nui/init': (payload: InitPayload) => useDeviceStore().Init(payload),
  'nui/open': (payload: OpenPayload) => useDeviceStore().Open(payload),
  'nui/hide': () => useDeviceStore().Hide(),
  'nui/player': (payload: Partial<RadioPlayer>) => useDeviceStore().SetPlayer(payload ?? {}),
  'nui/time': (payload: GameTime) => useDeviceStore().SetTime(payload),
  'nui/power': (payload: { powered: boolean }) => useDeviceStore().SetPower(!!payload?.powered),
  'nui/status': (payload: { battery: number; signal: number }) => useDeviceStore().SetStatus(payload ?? {}),
  'nui/channel': (payload: ChannelState | null) => useChannelStore().SetChannel(payload ?? null),
  'nui/listen': (payload: ChannelState[]) => useChannelStore().SetListen(payload ?? []),
  'nui/talking': (payload: { memberId: number; channelId: number; talking: boolean }) => useChannelStore().SetTalking(payload),
  'nui/self-talking': (payload: { talking: boolean }) => (useChannelStore().selfTalking = !!payload?.talking),
  'nui/panic': (payload: PanicAlert) => useChannelStore().ReceivePanic(payload),
  'nui/notify': (payload: { type: ToastType; text: string }) => useToastStore().Push(payload.type ?? 'info', payload.text),
}

export function handleMessage(action: string, payload: unknown) {
  handlers[action]?.(payload)
}

export function messageEvent(): () => void {
  const listener = (event: MessageEvent<{ action?: string; payload?: unknown }>) => {
    if (typeof event.data?.action === 'string') handleMessage(event.data.action, event.data.payload)
  }
  window.addEventListener('message', listener)
  return () => window.removeEventListener('message', listener)
}
