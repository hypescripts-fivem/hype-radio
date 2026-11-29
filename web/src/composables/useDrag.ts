import { computed, onBeforeUnmount, ref, type Ref } from 'vue'
import type { ScreenPos } from '../types'

const clamp = (value: number, min: number, max: number) => Math.min(Math.max(value, min), Math.max(min, max))

export function useDrag(saved: Ref<ScreenPos | null | undefined>, onEnd: (pos: ScreenPos) => void) {
  const live = ref<{ x: number; y: number } | null>(null)
  let target: HTMLElement | null = null
  let offsetX = 0
  let offsetY = 0

  function move(event: PointerEvent) {
    if (!target) return
    const rect = target.getBoundingClientRect()
    live.value = {
      x: clamp(event.clientX - offsetX, 0, window.innerWidth - rect.width),
      y: clamp(event.clientY - offsetY, 0, window.innerHeight - rect.height),
    }
  }

  function end() {
    window.removeEventListener('pointermove', move)
    window.removeEventListener('pointerup', end)
    if (live.value) onEnd({ x: live.value.x / window.innerWidth, y: live.value.y / window.innerHeight })
    live.value = null
    target = null
  }

  function start(event: PointerEvent, element: HTMLElement | null) {
    if (event.button !== 0 || !element) return
    event.preventDefault()
    target = element
    const rect = element.getBoundingClientRect()
    offsetX = event.clientX - rect.left
    offsetY = event.clientY - rect.top
    live.value = { x: rect.left, y: rect.top }
    window.addEventListener('pointermove', move)
    window.addEventListener('pointerup', end)
  }

  onBeforeUnmount(end)

  const dragging = computed(() => live.value !== null)

  const style = computed(() => {
    if (live.value) return { left: `${live.value.x}px`, top: `${live.value.y}px`, right: 'auto', bottom: 'auto' }
    if (saved.value) return { left: `${saved.value.x * 100}%`, top: `${saved.value.y * 100}%`, right: 'auto', bottom: 'auto' }
    return null
  })

  return { start, dragging, style }
}
