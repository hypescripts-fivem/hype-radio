import { createApp } from 'vue'
import { createPinia } from 'pinia'
import '@vezironi/veyra-ui/style.css'
import './style.css'
import App from './App.vue'
import { handleMessage, messageEvent } from './utils/events'
import { FetchNUI, isNative } from './utils/nui'
import { useDeviceStore } from './stores/device'
import type { InitPayload } from './types'

const app = createApp(App).use(createPinia())

messageEvent()

window.addEventListener('keydown', (event) => {
  const device = useDeviceStore()
  if (device.visible && event.key === 'Escape') device.Close()
})

app.mount('#app')

if (isNative) {
  FetchNUI<InitPayload>('init').then((result) => {
    if (result.success && result.data) useDeviceStore().Init(result.data)
  })
} else {
  import('./mock/server').then(({ mockServer }) => {
    handleMessage('nui/init', mockServer.initPayload())
    const tab = new URLSearchParams(location.search).get('tab')
    if (tab) useDeviceStore().SetTab(tab as any)
    handleMessage('nui/open', mockServer.openPayload())
    mockServer.startSimulation()
  })
}
