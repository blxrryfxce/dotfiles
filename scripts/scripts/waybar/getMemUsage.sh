#!/bin/bash

usage=$(free | awk 'NR==2 {printf "%.1f%%\n", ($2-$7)/$2*100}')

topList=$(ps -eo comm,rss --no-headers \
  | awk '{a[$1]+=$2} END {for (p in a) printf "%.2f\t%s\n", a[p]/1048576, p}' \
  | sort -t$'\t' -k1,1 -rn \
  | head -n 15 \
  | awk -F'\t' '{printf "%s[%6.2f GB > %s]", (NR>1 ? "\\n" : ""), $1, $2}')

usageGB=$(free -b | awk 'NR==2 {printf "%.2f GB / %.2f GB\n", ($2-$7)/1073741824, $2/1073741824}')

tooltip="$topList"
text=" $usage"

echo "{\"text\": \"$text\", \"tooltip\": \"$usageGB \\n$tooltip\"}"