#!/bin/bash

# Function to convert hex to RGB ANSI escape sequence
hex_to_ansi() {
    local hex=$1
    hex=${hex#\#}
    
    if [[ ! $hex =~ ^[0-9A-Fa-f]{6}$ ]]; then
        echo "$1"
        return
    fi
    
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    echo "\\u001b[38;2;${r};${g};${b}m"
}

# Function to create intermediate colors between two colors
blend_colors() {
    local color1=$1
    local color2=$2
    local ratio=$3  # 0.0 to 1.0
    
    color1=${color1#\#}
    color2=${color2#\#}
    
    local r1=$((16#${color1:0:2}))
    local g1=$((16#${color1:2:2}))
    local b1=$((16#${color1:4:2}))
    
    local r2=$((16#${color2:0:2}))
    local g2=$((16#${color2:2:2}))
    local b2=$((16#${color2:4:2}))
    
    local r=$(( r1 + (r2 - r1) * ratio / 100 ))
    local g=$(( g1 + (g2 - g1) * ratio / 100 ))
    local b=$(( b1 + (b2 - b1) * ratio / 100 ))
    
    printf "#%02x%02x%02x" $r $g $b
}

palette_file="$HOME/.config/wallpapers/colorpalette/palette.txt"

if [[ ! -f "$palette_file" ]]; then
    echo "ERROR: Palette file not found!"
    exit 1
fi

# Read colors from palette
colors=()
while IFS='=' read -r key value; do
    if [[ $key =~ ^color[0-9]+$ ]]; then
        colors+=("$value")
    fi
done < "$palette_file"

if [[ ${#colors[@]} -lt 16 ]]; then
    echo "ERROR: Not enough colors found"
    exit 1
fi

# Convert base colors
color0_ansi=$(hex_to_ansi "${colors[0]}")
color1_ansi=$(hex_to_ansi "${colors[1]}")
color2_ansi=$(hex_to_ansi "${colors[2]}")
color3_ansi=$(hex_to_ansi "${colors[3]}")
color4_ansi=$(hex_to_ansi "${colors[4]}")
color5_ansi=$(hex_to_ansi "${colors[5]}")
color6_ansi=$(hex_to_ansi "${colors[6]}")
color7_ansi=$(hex_to_ansi "${colors[7]}")
color8_ansi=$(hex_to_ansi "${colors[8]}")
color9_ansi=$(hex_to_ansi "${colors[9]}")
color10_ansi=$(hex_to_ansi "${colors[10]}")
color11_ansi=$(hex_to_ansi "${colors[11]}")
color12_ansi=$(hex_to_ansi "${colors[12]}")
color13_ansi=$(hex_to_ansi "${colors[13]}")
color14_ansi=$(hex_to_ansi "${colors[14]}")
color15_ansi=$(hex_to_ansi "${colors[15]}")

# Create gradient colors for the module list (brightest to darkest)
# We'll create 22 steps from color15 (brightest) to color0 (darkest)
gradient=()
for i in {0..21}; do
    ratio=$((i * 100 / 21))
    blended=$(blend_colors "${colors[15]}" "${colors[0]}" $ratio)
    gradient+=($(hex_to_ansi "$blended"))
done

output_file="$HOME/.config/fastfetch/config.jsonc"
mkdir -p "$(dirname "$output_file")"

cat > "$output_file" << EOF
{
    "\$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "logo": {
        "type": "file",
        "source": "/home/blurryface/.config/ascii/current.txt",
        "color": {
            "1": "${color0_ansi}",
            "2": "${color8_ansi}",
            "3": "${color15_ansi}"
        }
    },
    "display": {
        "separator": " : ",
        "color": {
            "keys": "${color5_ansi}",
            "separator": "${color0_ansi}",
            "title": "${color13_ansi}"
        }
    },
    "modules": [
        {
            "type": "title",
            "color": {
                "user": "${color13_ansi}",
                "at": "${color5_ansi}",
                "host": "${color13_ansi}"
            }
        },

        {"type": "custom", "format": "${gradient[0]}┌─ ${color13_ansi}system ${gradient[0]}─────────────────"},
        {"type": "os", "key": "${gradient[0]}├─\uf17c OS", "keyColor": "${gradient[0]}"},
        {"type": "host", "key": "${gradient[1]}├─\uf108 Host", "keyColor": "${gradient[1]}"},
        {"type": "kernel", "key": "${gradient[2]}├─\uf085 Kernel", "keyColor": "${gradient[2]}"},
        {"type": "uptime", "key": "${gradient[3]}├─󰔟 Uptime", "keyColor": "${gradient[3]}"},
        {"type": "packages", "key": "${gradient[4]}├─󰏖 Packages", "keyColor": "${gradient[4]}"},
        {"type": "shell", "key": "${gradient[5]}├─\uf489 Shell", "keyColor": "${gradient[5]}"},
        {"type": "wm", "key": "${gradient[6]}├─\uf2d0 WM", "keyColor": "${gradient[6]}"},
        {"type": "terminal", "key": "${gradient[7]}└─\uf120 Terminal", "keyColor": "${gradient[7]}"},

        {"type": "custom", "format": "${gradient[8]}┌─ ${color13_ansi}hardware ${gradient[8]}───────────────"},
        {"type": "display", "key": "${gradient[8]}├─󰍹 Display", "keyColor": "${gradient[8]}"},
        {"type": "cpu", "key": "${gradient[9]}├─󰻠 CPU", "keyColor": "${gradient[9]}"},
        {"type": "gpu", "key": "${gradient[10]}├─󰢮 GPU", "keyColor": "${gradient[10]}"},
        {"type": "memory", "key": "${gradient[11]}├─󰍛 Memory", "keyColor": "${gradient[11]}"},
        {"type": "swap", "key": "${gradient[12]}├─󰓡 Swap", "keyColor": "${gradient[12]}"},
        {"type": "disk", "key": "${gradient[13]}├─󰋊 Disk", "keyColor": "${gradient[13]}"},
        {"type": "localip", "key": "${gradient[14]}├─󰩟 Local IP", "keyColor": "${gradient[14]}"},
        {"type": "battery", "key": "${gradient[15]}└─󰁹 Battery", "keyColor": "${gradient[15]}"},

        {"type": "custom", "format": "${gradient[16]}┌─ ${color13_ansi}misc ${gradient[16]}───────────────────"},
        {"type": "theme", "key": "${gradient[16]}├─󰉼 Theme", "keyColor": "${gradient[16]}"},
        {"type": "icons", "key": "${gradient[17]}├─󰀻 Icons", "keyColor": "${gradient[17]}"},
        {"type": "font", "key": "${gradient[18]}├─\uf031 Font", "keyColor": "${gradient[18]}"},
        {"type": "cursor", "key": "${gradient[19]}├─󰇀 Cursor", "keyColor": "${gradient[19]}"},
        {"type": "terminalfont", "key": "${gradient[20]}├─\uf034 Terminal Font", "keyColor": "${gradient[20]}"},
        {"type": "locale", "key": "${gradient[21]}└─󰗊 Locale", "keyColor": "${gradient[21]}"},

        "break",
        "colors",
        "break"
    ]
}
EOF

echo "Fastfetch config created with gradient!"