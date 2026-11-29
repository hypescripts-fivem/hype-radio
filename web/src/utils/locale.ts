import { reactive } from 'vue'

const dict = reactive<Record<string, string>>({})

export function SetLocale(values: Record<string, string> | null | undefined) {
  for (const key of Object.keys(dict)) delete dict[key]
  if (values && typeof values === 'object' && !Array.isArray(values)) Object.assign(dict, values)
}

export function t(key: string, ...args: (string | number)[]): string {
  let text = dict[key] ?? key
  for (const arg of args) text = text.replace('%s', String(arg))
  return text
}

export function errorText(code?: string): string {
  return dict[`err_${code}`] ?? dict.err_unknown ?? code ?? 'error'
}
