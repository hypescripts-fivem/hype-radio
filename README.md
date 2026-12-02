<div align="center">

<img src="tebex/thumbnail-1920x1080.png" alt="hype-radio" width="100%">

# hype-radio

**Handheld radio for pma-voice**

A handheld radio with a keypad, job-locked channels, favorites, listen-in, an on-screen member list
and a panic button. Voice runs through pma-voice, every channel join is checked on the server.

![FiveM](https://img.shields.io/badge/FiveM-cerulean-f40552?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.4-2c2d72?style=flat-square&logo=lua)
![Frameworks](https://img.shields.io/badge/ESX%20·%20QB%20·%20QBX%20·%20standalone-auto%20detected-3b82f6?style=flat-square)
![Version](https://img.shields.io/badge/version-1.0.0-22c55e?style=flat-square)
![License](https://img.shields.io/badge/license-GPL--3.0-eab308?style=flat-square)

[Features](#features) · [Screenshots](#screenshots) · [Installation](#installation) · [Configuration](#configuration) · [Controls](#controls) · [Developers](#developers)

</div>

---

## Features

| | |
| --- | --- |
| **Keypad tuning** | Type any frequency in the configured range on the keypad or the keyboard. The display shows the channel name and whether you can join it before you connect. |
| **Channel list** | Channels grouped in colored categories (Police, EMS, Joint, Civilian by default), joined with one tap. |
| **Secure channels** | Channels with a job list are locked to those jobs and, optionally, to on-duty players. The check runs on the server and is also registered with pma-voice, so the channel can't be joined around the radio. |
| **Favorites** | Star the current channel to save it, up to 12 by default. Favorites are saved per player. |
| **Listen-in** | Follow up to 4 more channels next to your main one: who is on them, who is talking, and their panic alerts. Voice comes from the main channel only. |
| **Member list** | Everyone on your channel with their callsign, highlighted while they talk. Also shown as a small on-screen list that stays visible with the radio closed. |
| **Panic button** | Hold the button on an emergency channel to alert everyone on it and everyone listening in: a flashing map blip with your name, an alarm sound and a banner. With a cooldown. |
| **Callsigns** | Each player sets a callsign that appears next to their name in the member lists. |
| **Personal settings** | Dark or light theme, device and list size, volume, mic clicks, and a draggable radio and member list. Saved per player, together with the last channel, which is rejoined on power on. |
| **Item based** | The radio is an item. Losing it powers the radio off and leaves the channel. It can also run without an item. |
| **Battery & signal** | Optional battery that drains while on and talking and charges in vehicles, and a signal level that drops indoors and underwater. |
| **Access follows the job** | A job or duty change removes the player from channels they can no longer use. |

## Screenshots

<table>
  <tr>
    <td width="33%"><img src="tebex/screenshots/01-radio.png" alt="Radio" width="100%"></td>
    <td width="33%"><img src="tebex/screenshots/02-channels.png" alt="Channels" width="100%"></td>
    <td width="33%"><img src="tebex/screenshots/04-settings.png" alt="Settings" width="100%"></td>
  </tr>
  <tr>
    <td align="center"><sub>Secure channel with members and panic button</sub></td>
    <td align="center"><sub>Favorites and channel categories</sub></td>
    <td align="center"><sub>Settings</sub></td>
  </tr>
</table>

<p align="center">
  <img src="tebex/screenshots/03-member-hud.png" alt="Member list"><br>
  <sub>On-screen member list</sub>
</p>

## Requirements

| Type | Supported | Notes |
| --- | --- | --- |
| Required | [`ox_lib`](https://github.com/overextended/ox_lib/releases/latest), [`pma-voice`](https://github.com/AvarianKnight/pma-voice) | |
| Framework | `qbx_core`, `qb-core`, `es_extended` | Detected automatically, runs standalone without one |
| Inventory | `ox_inventory`, `qs-inventory`, `codem-inventory`, `tgiann-inventory` | Falls back to the framework inventory |
| Notifications | `ox_lib`, `okokNotify`, `ps-ui` | Picked automatically |

> [!NOTE]
> ESX has no duty state, so ESX players always count as on duty.
> Standalone players have no job: only open channels work, and the item check needs one of the inventories above (or `Item.enabled = false`).

## Installation

**1. Download** or clone this repository and place it in your `resources` folder.

**2. Start it** in `server.cfg`, after its dependencies:

```cfg
ensure ox_lib
ensure pma-voice
ensure qbx_core          # or qb-core / es_extended
ensure ox_inventory      # or your inventory
ensure hype-radio
```

**3. Add the item** for your inventory (only one of them). The name must match `Item.name` in the config:

<details>
<summary><b>ox_inventory</b></summary>

Add to `ox_inventory/data/items.lua`:

```lua
['radio'] = {
    label = 'Radio',
    weight = 300,
    stack = false,
    close = true,
    description = 'A handheld radio for team communication.',
},
```

Without a framework (standalone), also add `server = { export = 'hype-radio.useRadio' }` so using the item opens the radio.

</details>

<details>
<summary><b>qb-core / qbx_core (without ox_inventory)</b></summary>

Add to `qb-core/shared/items.lua`:

```lua
radio = {
    name = 'radio',
    label = 'Radio',
    weight = 300,
    type = 'item',
    image = 'radio.png',
    unique = true,
    useable = true,
    shouldClose = true,
    description = 'A handheld radio for team communication.',
},
```

</details>

<details>
<summary><b>es_extended</b></summary>

Run on your database:

```sql
INSERT INTO `items` (`name`, `label`, `weight`) VALUES ('radio', 'Radio', 1);
```

</details>

No item image is included. Add a `radio.png` to your inventory's image folder if you want one. To use the radio without an item, set `Item.enabled = false`.

**4. Channels.** In `config/config.lua`, set up your channels under `categories` and list your emergency channels under `emergencyChannels`. Job names must match your framework's job names. Config errors (duplicate or out of range channel ids) are printed in the server console on start.

**5. Set the language** (`en`, `tr`, `de`, `es`, `fr`, `pt`, `ar`, `zh`, `hi` and `bn` included, add more in `locales/`):

```cfg
setr ox:locale "en"
```

## Configuration

Everything lives in [`config/config.lua`](config/config.lua). The most important options:

| Option | Description |
| --- | --- |
| `Item` | Item name, or `enabled = false` to use the radio without an item |
| `Keys` | Key that opens the radio (`F3`) and an optional panic key, `''` to disable |
| `channelRange` | Lowest and highest frequency that can be tuned (`1` to `999`) |
| `maxFavorites` / `maxListenIn` | How many favorites and listened channels a player can have |
| `defaultVolume` / `defaultSize` / `defaultListSize` | Defaults for new players, who change them in Settings |
| `requireDuty` | Secure channels need the player to be on duty |
| `categories` | Channels in the Channels tab, each with an `id`, `label` and optional `jobs`. Without `jobs` a channel is open to everyone |
| `emergencyChannels` | Channels that show the panic button |
| `Panic` | Cooldown, blip duration, sound and blip style |
| `MemberList` | On-screen member list: on or off, screen corner, listened channel talkers, maximum rows |
| `Battery` | Optional battery with drain, talk drain and vehicle charge per minute |
| `Signal` | Optional signal level with interior, underwater, vehicle and height modifiers |

<details>
<summary><b>Example: channels</b></summary>

```lua
categories = {
    {
        label = 'Police',
        color = '#3b82f6',
        channels = {
            { id = 1, label = 'Patrol 1', jobs = { 'police', 'sheriff' } },
            { id = 2, label = 'Patrol 2', jobs = { 'police', 'sheriff' } },
        },
    },
    {
        label = 'Civilian',
        color = '#22c55e',
        channels = {
            { id = 50, label = 'General 1' },   -- no jobs: open to everyone
        },
    },
},

emergencyChannels = { 1, 2 },
```

</details>

## Controls

| Key | Action |
| --- | --- |
| <kbd>F3</kbd> or using the item | Open or close the radio (rebindable in FiveM settings) |
| pma-voice radio key (<kbd>Left Alt</kbd> by default) | Talk on the main channel |
| <kbd>0</kbd>-<kbd>9</kbd> / <kbd>Backspace</kbd> / <kbd>Enter</kbd> | Type, delete and connect to a frequency |
| Hold *PANIC* | Send a panic alert (on emergency channels) |
| Optional panic key | Send a panic alert without opening the radio (`Keys.panic`, unbound by default) |
| Power / volume buttons on the device | Turn the radio on or off, volume up or down |
| Drag | Move the radio or the member list |
| <kbd>ESC</kbd> | Close the radio |

## Developers

All exports are called through `exports['hype-radio']`.

| Export / event | Side | Description |
| --- | --- | --- |
| `isRadioOn()` | client | Whether the local player's radio is on |
| `getCurrentChannel()` | client | Main channel id, `0` when not on a channel |
| `openRadio()` / `closeRadio()` | client | Open or close the radio |
| `useRadio` | server | ox_inventory item export, for standalone servers |
| `hype-radio:client:panic` | client event | A panic alert on a channel you are on or listening to |

```lua
-- Client: only allow something while on a radio channel
if exports['hype-radio']:isRadioOn() and exports['hype-radio']:getCurrentChannel() > 0 then
    -- ...
end

-- Client: react to panic alerts
-- alert = { memberId, name, callsign, channelId, coords = { x, y, z }, time }
AddEventHandler('hype-radio:client:panic', function(alert) end)
```

<details>
<summary><b>Building the UI</b></summary>

The interface ships prebuilt in `web/build`. To modify it, edit the Vue source in `web/` and rebuild:

```bash
cd web
pnpm install
pnpm build
```

</details>

## Support

This project is free and will stay that way. If it saved you some time and you'd like to say thanks, you can buy me a coffee. Most of what comes in is passed on to stray animals, children fighting cancer and women affected by violence, so even a small coffee goes a long way.

<a href="https://buymeacoffee.com/vezironidev"><img src=".github/assets/bmc-button.svg" alt="Buy me a coffee" height="48"></a>

## License

Free and open source, released under the [GNU General Public License v3.0](LICENSE).

<div align="center">
<sub>Made by <b>HypeScripts</b></sub>
</div>
