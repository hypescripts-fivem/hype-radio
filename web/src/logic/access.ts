import type { ChannelAccess, ChannelDef, RadioConfig, RadioPlayer } from '../types'

export function findChannel(id: number, config: RadioConfig): ChannelDef | undefined {
  for (const category of config.categories ?? []) {
    const channel = category.channels?.find((c) => c.id === id)
    if (channel) return channel
  }
}

export function channelAccess(id: number, player: RadioPlayer, config: RadioConfig): ChannelAccess {
  const [min, max] = config.channelRange
  if (!Number.isInteger(id) || id < min || id > max) return 'out_of_range'

  const channel = findChannel(id, config)
  if (!channel?.jobs?.length) return 'ok'
  if (!channel.jobs.includes(player.job)) return 'job_locked'
  if (config.requireDuty && !player.onDuty) return 'off_duty'
  return 'ok'
}

export function channelDigits(config: RadioConfig): number {
  return String(config.channelRange[1]).length
}
