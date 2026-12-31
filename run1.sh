#!/bin/sh

_IMAGENAME="chuang/coding-agent"

_MYDIR=`dirname "$0"`
cd "${_MYDIR}"

_UID=`id -u`
_GID=`id -g`

docker run -it --rm -v "./working:${HOME}" \
    -e "_USERNAME=${LOGNAME}" \
    -e "_USERID=${_UID}" \
    -e "_GROUPID=${_GID}" \
    -e "_HOME=${HOME}" "${_IMAGENAME}" /launch.sh "$@"
