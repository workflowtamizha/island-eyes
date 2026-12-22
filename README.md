
# island-eyes 👀

Free Dynamic Island anime eyes for iPhone - Workflow Tamizha

**100% free. No login. No payments. No in-app purchases. No subscriptions.**
Every style, expression and accessory is included for everyone, with no account and nothing to pay.

## Features

- 🎨 **6 eye styles** - Kawaii, Cat, Mecha, Odd Eye, Rings and Yuki
- 😊 **5 expressions** - Blink, Happy, Sleepy, Hearts and Stars
- ⏱️ **Automatic expression cycle** - while running, the expression changes and the Live Activity updates every 30 seconds
- 🩹 **Eyepatch accessories** - None, Medical, Pirate, Dark and Cute
- 💤 **Fatigue Sleep Mode** - a toggle that puts the eyes to sleep
- ▶️ **Start / Stop** controls for the Live Activity
- 🏝️ **Dynamic Island** - style, expression and accessory shown in the expanded, compact and minimal presentations
- 🔒 **Lock Screen** - Live Activity with the eyes and current style, expression and accessory
- 🆓 **All free** - no login, no pay options, no locked features

## How it works

1. Pick an eye style, expression and eyepatch accessory.
2. Optionally turn on Fatigue Sleep Mode.
3. Tap **Start** and the eyes appear in the Dynamic Island and on the Lock Screen.
4. Expressions keep cycling every 30 seconds until you tap **Stop**.

## Building

The Xcode project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml` (iOS 17):

```sh
brew install xcodegen
xcodegen generate
open IslandEyes.xcodeproj
```

GitHub Actions also builds the app unsigned (`CODE_SIGNING_ALLOWED=NO`) on every push to `main` and uploads it as an artefact.

Made by Workflow Tamizha.
