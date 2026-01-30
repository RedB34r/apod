#!/usr/bin/env bash

export DBUS_SESSION_BUS_ADDRESS=;

podman=/usr/bin/podman
shared=~/shared/
podname="amazing_attacker"
podman_image_name="attacker:latest"


show_usage() {
    cat << EOF
Usage: $(basename "$0") [ACTION] [OPTIONS]

A wrapper script to manage the '${podname}' Podman container.

Actions:
  start     Initialize and start the container.
            Pass additional podman flags as arguments (e.g., --rm or -p).
  run       Execute a command inside the container in background mode.
            Usage: $(basename "$0") run <command>
  shell     Open an interactive Bash shell inside the container.
  stop      Stop the running container.
            Use --rm or --remove to delete the container after stopping.

Examples:
  $(basename "$0") start
  $(basename "$0") run firefox
  $(basename "$0") shell
  $(basename "$0") stop --rm

EOF
}

if [[ $1 == "" ]]; then
    echo "Please define an action."
    show_usage
    exit 1
fi

case "$1" in
    start)
        if [[ "`${podman} ps -a --noheading | grep -i "${podname}" | awk '{print $NF}'`" == "" ]]; then
            ${podman} run -d \
                    -e DISPLAY \
                    -e XDG_RUNTIME_DIR=/tmp \
                    -e WAYLAND_DISPLAY=${WAYLAND_DISPLAY} \
                    -e _JAVA_AWT_WM_NONREPARENTING=1 \
                    -v ${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}:/tmp/${WAYLAND_DISPLAY} \
                    -v /tmp/.X11-unix:/tmp/.X11-unix \
                    -v ${shared}:/root/shared \
                    --cap-add=NET_RAW \
                    --cap-add=NET_ADMIN \
                    --device /dev/net/tun \
                    -p 63389:3389 \
                    ${@: 2:$#} \
                    --name ${podname} ${podman_image_name}
        else
            ${podman} start ${podname}
        fi
    ;;

    run)
        ${podman} exec -d ${podname} "${@: 2:$#}"
    ;;

    shell)
        ${podman} exec -it ${podname} /bin/bash
    ;;

    stop)
        ${podman} exec ${podname} pkill tail
        ${podman} stop ${podname}
        if [[ "$2" == "--rm" || "$2" == "--remove" ]]; then
            ${podman} rm ${podname}
        fi 
    ;;

    *)
        echo "Unknown action."
        exit 1
    ;;
esac

exit 0
