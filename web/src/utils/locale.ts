import { reactive } from 'vue'
import en from '../../../locales/en.json'

const fallback: Record<string, string> = en
const dict = reactive<Record<string, string>>({})

export function SetLocale(values: Record<string, string> | null | undefined) {
  for (const key of Object.keys(dict)) delete dict[key]
  if (values && typeof values === 'object' && !Array.isArray(values)) Object.assign(dict, values)
}

const lookup = (key: string): string | undefined => dict[key] ?? fallback[key]

export function t(key: string, ...args: (string | number)[]): string {
  let text = lookup(key) ?? key
  for (const arg of args) text = text.replace('%s', String(arg))
  return text
}

export function errorText(code?: string): string {
  return lookup(`err_${code}`) ?? lookup('err_unknown') ?? code ?? 'error'
}
