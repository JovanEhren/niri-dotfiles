#!/bin/bash
title=$(playerctl metadata title 2>/dev/null | tr -d '[:cntrl:]')
[[ -z "$title" ]] && echo "No media playing" || echo "$title"
