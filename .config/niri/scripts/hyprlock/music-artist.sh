#!/bin/bash
# Lock screen "now playing" artist. Prints nothing unless something is playing or paused.
case "$(playerctl status 2>/dev/null)" in
    Playing|Paused) playerctl metadata artist 2>/dev/null | tr -d '[:cntrl:]' ;;
esac
