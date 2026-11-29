# Items

One item. The name must match `Config.Item.name` (default `radio`). Using it opens the radio; losing it powers the radio off. Set `Config.Item.enabled = false` to use the radio without an item.

## ox_inventory — `ox_inventory/data/items.lua`

```lua
['radio'] = {
    label = 'Radio',
    weight = 300,
    stack = false,
    close = true,
    description = 'A handheld radio for team communication.',
},
```

Without a framework (standalone) add `server = { export = 'hype-radio.useRadio' }` to the item so using it opens the radio.

## qb-core / qbx (without ox_inventory) — `qb-core/shared/items.lua`

```lua
radio = { name = 'radio', label = 'Radio', weight = 300, type = 'item', image = 'radio.png', unique = true, useable = true, shouldClose = true, description = 'A handheld radio for team communication.' },
```

## ESX

```sql
INSERT INTO `items` (`name`, `label`, `weight`) VALUES ('radio', 'Radio', 1);
```

Add an image named `radio.png` to your inventory's image folder if you want one.

## Keys

- `F3` opens the radio (`Config.Keys.open`, rebindable in FiveM settings).
- Talking uses pma-voice's own radio key (`+radiotalk`, default Left Alt).
- `Config.Keys.panic` adds an optional panic key.

## Language

Uses ox_lib's locale (`setr ox:locale "tr"`). Add more languages in `locales/`.
