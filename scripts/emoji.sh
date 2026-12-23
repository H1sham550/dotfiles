#!/usr/bin/env bash
# emoji.sh — Offline searchable emoji picker using rofi (SUPER + ALT + E)

set -euo pipefail

EMOJIS="$(cat <<'EOF'
😀 grinning face smile happy
😁 beaming face smile happy
😂 tears of joy laugh lol
🤣 rofl rolling laugh
😊 smiling eyes blush happy
😍 heart eyes love
🥰 smiling hearts love
😘 kiss heart love
😎 sunglasses cool
🤔 thinking hmm
🤨 raised eyebrow sus
🙄 eye roll
😏 smirk
😌 relieved calm
😴 sleeping tired zzz
😭 loudly crying sad
😢 crying tear sad
😡 angry mad
🤬 cursing angry
🤯 mind blown shocked
😱 screaming fear
🥳 party celebrate
🤩 star struck amazed
🥺 pleading puppy eyes
😬 grimace awkward
😅 sweat smile nervous
🤝 handshake deal agree
👍 thumbs up ok yes good
👎 thumbs down no bad
👏 clap applause bravo
🙌 raised hands celebrate
🙏 pray thanks please
💪 muscle strong flex
✌️ peace victory
👌 ok hand perfect
🤞 crossed fingers luck
🤙 call me shaka
❤️ red heart love
🧡 orange heart
💛 yellow heart
💚 green heart
💙 blue heart
💜 purple heart
🖤 black heart
🤍 white heart
💔 broken heart
✨ sparkles magic shiny
🔥 fire lit hot
⭐ star favorite
🌟 glowing star
⚡ lightning bolt fast zap
💯 hundred perfect
✅ check mark done yes
❌ cross mark no wrong
⚠️ warning caution alert
🚨 siren emergency alert
ℹ️ info information
❓ question mark
❗ exclamation mark
🎉 party popper congrats
🚀 rocket launch fast deploy
💻 laptop computer code dev
🖥️ desktop monitor screen
⌨️ keyboard typing
🖱️ mouse
🔧 wrench fix tool
🔨 hammer build
⚙️ gear settings config
🔒 lock secure private
🔓 unlock open
🔑 key password auth
📁 folder directory
📄 file document
📌 pushpin pin note
📝 memo note edit
🔍 magnifying glass search
🐛 bug debug issue
📦 package box archive
🗑️ trash delete
⏱️ stopwatch timer
📅 calendar date
🔋 battery power
🔌 plug charging
🎧 headphones audio music
🔊 speaker volume loud
🔇 muted silent
🎤 microphone mic
📷 camera photo
🎬 clapper video record
🎵 musical note music
🎮 game controller gaming
☕ coffee break
🍕 pizza food
🍔 burger food
🌙 crescent moon night
☀️ sun day light
🌈 rainbow
EOF
)"

chosen="$(printf '%s\n' "$EMOJIS" | rofi -dmenu -i -p "Emoji" -theme-str 'window { width: 460px; } listview { lines: 12; }')"
[[ -n "$chosen" ]] || exit 0

emoji="${chosen%% *}"
printf '%s' "$emoji" | wl-copy
notify-send -t 1500 "Emoji Copied" "$emoji"
