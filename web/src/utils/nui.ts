import type { NuiResponse } from '../types'

export const resourceName = (): string => (window as any).GetParentResourceName?.() ?? 'hype-radio'

export const isNative = !!(window as any).invokeNative

export async function FetchNUI<T = unknown>(event: string, data?: unknown): Promise<NuiResponse<T>> {
  try {
    if (!isNative) {
      const { mockServer } = await import('../mock/server')
      return (await mockServer.handle(event, data)) as NuiResponse<T>
    }

    const response = await fetch(`https://${resourceName()}/${event}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data ?? {}),
    })
    return ((await response.json()) ?? { success: true }) as NuiResponse<T>
  } catch {
    return { success: false, error: 'unknown' }
  }
}
