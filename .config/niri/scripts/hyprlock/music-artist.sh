#!/bin/bash
artist=$(playerctl metadata artist 2>/dev/null | tr -d '[:cntrl:]')
echo "$artist"
