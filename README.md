placeholder

note about starting podman machine

podman machine init --volume /Volumes:/Volumes --volume /Users:/Users --volume /private:/private --volume /var/folders:/var/folders

the extra volume mounts are needed. We need /Volumes to be able to work on
external usb drives (or smb shares). And the others are the defaults which also
need to be specified.
