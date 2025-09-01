#!/bin/zsh

mkdir -p config

docker volume create kindle > /dev/null

#           --mount type=bind,src=$(dirname $(realpath $0))/userdata/cache,dst=/home/docker/.cache \
#           --mount type=bind,src=$(dirname $(realpath $0))/userdata/config,dst=/home/docker/.config \
#           --mount type=bind,src=$(dirname $(realpath $0))/userdata/home,dst=/home/docker/.wine/drive_c/user/docker \


#PULSE_SERVER="/mnt/wslg/PulseServer"
PULSE_SERVER="/run/user/1000/pulse/native"
docker run --mount type=bind,src=/tmp/.X11-unix/,dst=/tmp/.X11-unix,readonly \
           --mount type=bind,src=$HOME/.Xauthority,dst=/home/docker/.Xauthority,readonly \
           --mount type=bind,src=$PULSE_SERVER,dst=/mnt/PulseServer,readonly \
           --mount type=volume,src=kindle,dst=/home/docker/.wine \
           --device /dev/dri:/dev/dri:r \
           --security-opt=no-new-privileges:false \
           --net=bridge --env DISPLAY=$DISPLAY --env PULSE_SERVER=/mnt/PulseServer \
           -it --rm kindle
