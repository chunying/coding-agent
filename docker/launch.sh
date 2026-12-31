#!/bin/bash

_MYUID=`id -u`
if [ "$(id -u)" -eq 0 ]; then
    ## create the user if the user does not exist
    if ! id -u "${_USERNAME}" > /dev/null 2>&1; then
        groupadd --gid ${_GROUPID} --non-unique agentuser
        useradd --uid ${_USERID} --non-unique --gid ${_GROUPID} \
                --password `openssl passwd -6 'agentuser'` \
                --home-dir ${_HOME} --shell /bin/zsh ${_USERNAME}
        #echo "${_USERNAME} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/agentuser
        echo "${_USERNAME} ALL=(ALL) ALL" > /etc/sudoers.d/agentuser
        sudo -u ${_USERNAME} cp -n /etc/skel/.* ${_HOME}/
        sudo -u ${_USERNAME} touch ${_HOME}/.zshrc ${_HOME}/.zprofile
        echo "# User ${_USERNAME} created."
    fi
    # switch to the user
    exec gosu "${_USERNAME}" "$0" "$@"
fi

if [ -t 0 ]; then
    echo "# Run in interactive mode"
    if [ -z "$1" ]; then
        cd "${_HOME}"
    elif [[ "$1" == /* ]]; then
        cd "$1" || cd "${_HOME}"
    else
        cd "${_HOME}/$1" || cd "${_HOME}"
    fi
    exec /bin/zsh -l
else
    echo "# Run in non-interactive / background mode"
    exec /usr/bin/sleep infinity
fi

exec /usr/bin/sleep infinity
