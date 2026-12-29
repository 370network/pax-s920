set -e
export HOME="/data/app/MAINAPP"
export DROPBEAR_DIR="${HOME}/dropbear"
export DROPBEAR_AUTHORIZED_KEYS_DIR="${HOME}/.ssh"
export DROPBEAR_KEYS_DIR="${DROPBEAR_DIR}/keys"
export DROPBEARMULTI="${DROPBEAR_DIR}/dropbearmulti"

if [[ ! -d "${DROPBEAR_KEYS_DIR}" ]] || [[ ! -d "${DROPBEAR_AUTHORIZED_KEYS_DIR}" ]]; then
    mkdir -p "${DROPBEAR_KEYS_DIR}" "${DROPBEAR_AUTHORIZED_KEYS_DIR}" 
    chown MAINAPP:MAINAPP "${DROPBEAR_DIR}" "${DROPBEAR_KEYS_DIR}" "${DROPBEAR_AUTHORIZED_KEYS_DIR}"
    chmod 755 "${HOME}"
    chmod 755 "${DROPBEAR_DIR}"
    chmod 700 "${DROPBEAR_AUTHORIZED_KEYS_DIR}"
    chmod 755 "${DROPBEARMULTI}"
fi
if [[ -f "${DROPBEAR_AUTHORIZED_KEYS_DIR}/authorized_keys" ]]; then
    chmod 600 "${DROPBEAR_AUTHORIZED_KEYS_DIR}/authorized_keys"
fi

#Takes long time so uncomment if you need it
#if [[ ! -f "${DROPBEAR_KEYS_DIR}/dropbear_rsa_host_key" ]]; then
#    ${DROPBEARMULTI} dropbearkey -t rsa -f ${DROPBEAR_KEYS_DIR}/dropbear_rsa_host_key
#fi
if [[ ! -f "${DROPBEAR_KEYS_DIR}/dropbear_ecdsa_host_key" ]]; then
    ${DROPBEARMULTI} dropbearkey -t ecdsa -f ${DROPBEAR_KEYS_DIR}/dropbear_ecdsa_host_key
fi
if [[ ! -f "${DROPBEAR_KEYS_DIR}/dropbear_ed25519_host_key" ]]; then
    ${DROPBEARMULTI} dropbearkey -t ed25519 -f ${DROPBEAR_KEYS_DIR}/dropbear_ed25519_host_key
fi

#Create symlinks for commands
if [[ -d "${HOME}/bin" ]] && [[ ! -f "${HOME}/bin/ssh" ]]; then
    ln -s "${DROPBEARMULTI}" "${HOME}/bin/ssh"
    ln -s "${DROPBEARMULTI}" "${HOME}/bin/ssh-keygen"
    ln -s "${DROPBEARMULTI}" "${HOME}/bin/scp"
    ln -s "${DROPBEARMULTI}" "${HOME}/bin/dropbear"
    ln -s "${DROPBEARMULTI}" "${HOME}/bin/dropbearconvert"
    #In case we are running as root
    if [[ "$(id -u)" = "0" ]]; then
        chown MAINAPP:MAINAPP "${HOME}/bin/ssh"
        chown MAINAPP:MAINAPP "${HOME}/bin/ssh-keygen"
        chown MAINAPP:MAINAPP "${HOME}/bin/scp"
        chown MAINAPP:MAINAPP "${HOME}/bin/dropbear"
        chown MAINAPP:MAINAPP "${HOME}/bin/dropbearconvert"
    fi
fi

#Also -F as for some reason pubkey wont work otherwise
#Password logins are disabled with -s as we have no way to set them anyway
#We run custom command with -c so that HOME is not / as declared in /etc/passwd
#-D is used to set custom .ssh folder as by default it tries to use /.ssh due to above reason

exec ${DROPBEARMULTI} dropbear "$@" \
  -F -s \
  -c "export HOME=\"${HOME}\"; cd \$HOME; \$SHELL;" \
  -D "${DROPBEAR_AUTHORIZED_KEYS_DIR}" \
  -r ${DROPBEAR_KEYS_DIR}/dropbear_rsa_host_key \
  -r ${DROPBEAR_KEYS_DIR}/dropbear_ecdsa_host_key \
  -r ${DROPBEAR_KEYS_DIR}/dropbear_ed25519_host_key
