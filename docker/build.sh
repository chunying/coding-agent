#!/bin/sh
_MYDIR=`dirname "$0"`
cd "${_MYDIR}"
docker build -t chuang/coding-agent .
