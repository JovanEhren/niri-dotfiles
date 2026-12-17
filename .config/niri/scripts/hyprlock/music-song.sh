#!/bin/bash
# Lock screen "now playing" title. Prints nothing unless something is playing or paused.
case "$(playerctl status 2>/dev/null)" in
    Playing|Paused) playerctl metadata title 2>/dev/null | tr -d '[:cntrl:]' ;;
esac
