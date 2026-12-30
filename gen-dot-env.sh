#!/bin/sh
_UID=`id -u`
_GID=`id -g`
cat > ./.env <<EOF
_USERNAME=${LOGNAME}
_USERID=${_UID}
_GROUPID=${_GID}
_HOME=${HOME}
_WORKDIR=${HOME}/working
EOF
