# Musubi Feast Fight 🍙

### Kids vs Joshy Boy: Musubi Feast Fight

A fun, colorful 2D mobile game for kids (ages 4-10) built with **Godot 4.3**.

Cute cartoon kids protect a kitchen counter full of Spam Musubi ingredients from silly Uncle "Joshy Boy" who keeps trying to sneak in and steal them! Tap to assemble musubis, then swipe to throw them at Joshy Boy for hilarious, non-violent reactions.

---

## How to Play

1. **Tap ingredients** in order: Rice 🍚 → Spam 🥩 → Nori 🌿
2. **Swipe or tap** to throw the musubi at Joshy Boy
3. **Hit Joshy Boy** for funny reactions and points!
4. **Build combos** for bonus Musubi Coins
5. **Unlock** new musubi types, costumes, and kid avatars in the shop

## Game Features

- **Tap-to-assemble** musubi system with big, kid-friendly buttons
- **Swipe throwing** with aim assist for little fingers
- **Silly Joshy Boy reactions**: dramatic flops, spins, puffed cheeks, laughter
- **Wave-based levels** that get sillier and faster
- **Endless "Feast Rush" mode** for high score chasing
- **Musubi Shop** with unlockable flavors, costumes, and characters
- **100% positive** — no violence, always encouraging messages
- **Auto-save** progress

## Musubi Types

| Musubi | Effect | Unlock |
|--------|--------|--------|
| Classic 🍙 | Standard throw | Start |
| Teriyaki 🍯 | Slows Joshy Boy | 50 coins |
| Pineapple 🍍 | Juicy splat effect | 100 coins |
| Spicy 🌶️ | Super fast throw | 150 coins |

## Tech Stack

- **Engine**: Godot 4.3 (free, open-source)
- **Language**: GDScript
- **Target**: iOS & Android mobile
- **Resolution**: 720x1280 (portrait, scales to all devices)

## Project Structure

```
musubi-feast-fight/
├── project.godot          # Godot project config
├── scenes/
│   ├── main_menu.tscn     # Title screen
│   ├── gameplay.tscn       # Main game scene
│   ├── joshy_boy.tscn      # Joshy Boy character prefab
│   ├── musubi_projectile.tscn  # Throwable musubi
│   ├── shop.tscn           # Unlock shop
│   └── game_over.tscn      # End screen
├── scripts/
│   ├── game_manager.gd     # Global singleton (score, coins, saves)
│   ├── musubi_assembly.gd   # Tap-to-build system
│   ├── throw_controller.gd  # Swipe/tap throwing with aim assist
│   ├── musubi_projectile.gd # Musubi physics and hit detection
│   ├── joshy_boy.gd         # Character AI and silly reactions
│   ├── wave_spawner.gd      # Wave/level management
│   ├── score_popup.gd       # Floating score text
│   ├── gameplay_scene.gd    # Main game loop
│   ├── main_menu.gd         # Menu logic
│   ├── shop.gd              # Shop/unlock system
│   └── game_over_screen.gd  # Results screen
├── assets/
│   ├── sprites/             # Character art, ingredients, backgrounds
│   │   └── reference/       # Josh reference photos for character design
│   ├── audio/               # Music and SFX
│   ├── fonts/               # Kid-friendly fonts
│   └── particles/           # Hit effects, confetti, sparkles
└── ui/                      # UI themes and styles
```

## Getting Started

### Prerequisites
- [Godot 4.3+](https://godotengine.org/download) (free)

### Setup
1. Clone this repo
2. Open Godot → Import → Select `project.godot`
3. Press Play (F5) to run

### Building for Mobile
- **Android**: Project → Export → Android → Configure keystore → Export
- **iOS**: Project → Export → iOS → Configure signing → Export (requires Mac + Xcode)

## Art Direction

- **Style**: Bright, chibi cartoon with Hawaiian/family picnic vibes
- **Colors**: Pastels — sky blue, sandy beige, warm coral, leafy green
- **Joshy Boy**: Big-headed, goofy expressions, based on real Josh reference photos
- **Kids**: Cute keiki (Hawaiian for children) avatars
- **Effects**: Sparkles, confetti, flying rice grains, "yum!" pops

## Sound Design

| Sound | Description |
|-------|-------------|
| Background | Cheerful ukulele loop |
| Assembly tap | Soft "pop" for each ingredient |
| Musubi complete | Sparkle chime |
| Throw | Whoosh sound |
| Hit Joshy | Splat + boing |
| Joshy laugh | Goofy "hahaha" |
| Combo | Rising chime sequence |
| Wave complete | Celebration fanfare |

## Next Steps (Roadmap)

- [ ] Commission chibi character art for Joshy Boy and kids
- [ ] Add sprite animations (walk, sneak, reactions)
- [ ] Particle effects (rice grains, nori confetti, sparkles)
- [ ] Ukulele background music and SFX
- [ ] Daily challenge system
- [ ] Family high score sharing
- [ ] Screenshot feature for funny Joshy Boy moments
- [ ] Accessibility: adjustable speed, colorblind mode, haptic feedback
- [ ] Tutorial for first-time players

## Kid-Friendly Design Principles

- **Big touch targets** — all buttons 160x160px minimum
- **Forgiving controls** — aim assist, short swipes work, auto-complete option
- **Always positive** — no fail states, encouraging messages only
- **Non-violent** — Joshy Boy is never hurt, always laughing
- **Auto-save** — kids never lose progress
- **No ads, no IAP** — pure family fun
- **Simple UI** — minimal text, big icons, emoji helpers

---

Built with love for Josh and the keiki 🤙
