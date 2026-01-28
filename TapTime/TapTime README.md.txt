# TapTime

**Never run out of mana mid-cast again.** TapTime is a sleek, lightweight addon designed specifically for Warlocks to help manage Life Tap timing during combat.

## 🎯 Features

- **Smart Visual Alert** - A Life Tap icon fades in progressively as your mana drops, starting at 5 Shadow Bolt casts remaining
- **Casts Counter** - Displays the exact number of Shadow Bolt casts you have left before running dry
- **Urgency Indication** - Rapidly pulsing red overlay when you're down to 1 cast or less
- **Combat-Aware** - Only shows during combat, with a 5-second linger after combat ends
- **Non-Intrusive** - Clean, minimal design positioned just right of your character
- **Performance Optimized** - Lightweight with smooth 30 FPS updates

## 📦 Installation

1. Download the latest release
2. Extract the `TapTime` folder to your `World of Warcraft\_classic_\Interface\AddOns\` directory
3. Restart WoW or type `/reload` in-game
4. You should see "|cff9482c9TapTime|r loaded!" in your chat

## ⚙️ Configuration

Open `TapTime.lua` and adjust these values at the top:

```lua
local SHADOW_BOLT_COST = 400  -- Change to match your current Shadow Bolt rank
local FADE_START_CASTS = 5    -- When the icon starts to appear
local LINGER_TIME = 5         -- Seconds to show after combat ends
```

### Shadow Bolt Mana Costs by Rank (Level 60):
- Rank 10: 420 mana
- Rank 9: 380 mana
- Rank 8: 335 mana
- Rank 7: 290 mana

## 🎮 How It Works

1. **5-4 Casts Left**: Icon begins to fade in, barely visible
2. **3-2 Casts Left**: Icon becomes more prominent with subtle red tint
3. **1 Cast Left**: Red pulse effect intensifies dramatically
4. **0 Casts Left**: Maximum urgency - time to tap!

The exponential fade-in means you get gentle awareness early, ramping up to critical urgency when it really matters.

## 🐛 Known Issues

- Shadow Bolt cost must be manually updated when you train new ranks (auto-detection coming in future update)
- Only supports Shadow Bolt as the reference spell (other spells coming soon)

## 🔮 Planned Features

- Auto-detection of highest Shadow Bolt rank
- Support for other warlock spells
- Customizable positioning via slash commands
- Sound alerts (optional)
- Integration with Dark Pact and other mana sources

## 💬 Feedback & Support

Found a bug? Have a feature request? Please report it on the CurseForge project page!

## 📜 License

This addon is free and open source. Feel free to modify for personal use.

---

**Made for TBC Classic Anniversary** | Version 1.0