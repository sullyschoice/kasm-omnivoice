#!/usr/bin/env bash
set -ex
/usr/bin/desktop_ready
DEFAULT_PORT="8001"

xfce4-terminal --hold --command="/opt/OmniVoice/launch.sh" &

check_web_server() {
    curl -s -o /dev/null http://127.0.0.1:${DEFAULT_PORT} && return 0 || return 1
}
while ! check_web_server; do
  sleep 1
done

sleep 2

google-chrome http://127.0.0.1:${DEFAULT_PORT} --start-maximized &
