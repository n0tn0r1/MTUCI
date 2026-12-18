#!/usr/bin/env bash
set -euo pipefail

install_packages=false
if [[ ${1-} == --install-packages ]]; then
    install_packages=true
    shift
fi
if (( $# != 0 )); then
    printf 'Usage: bash run_lab.sh [--install-packages]\n' >&2
    exit 2
fi
if (( EUID == 0 )); then
    printf 'Run as a regular Linux user to demonstrate file permissions.\n' >&2
    exit 1
fi

linux_lab=$HOME/linux_lab
server_project=$HOME/server_project
for path in "$linux_lab" "$server_project"; do
    if [[ -e $path || -L $path ]]; then
        printf 'A fresh directory is required. Already exists: %s\n' "$path" >&2
        exit 1
    fi
done

export LC_ALL=C
umask 022

step() { printf '\n=== %s ===\n' "$1"; }

run() {
    printf '$'
    printf ' %q' "$@"
    printf '\n'
    "$@"
}

shell_command() {
    printf '$ %s\n' "$1"
    bash -o pipefail -c "$1"
}

step '01. System'
run whoami
run hostname
run uname -r
run cat /etc/os-release
run pwd

step '02. Absolute and relative paths'
run cd ~
run pwd
run ls
run ls -la
run cd /etc
run pwd
run cd .
run cd ..
run pwd
run cd usr
run pwd
run cd ~

step '03. Project directories'
run mkdir -p "$linux_lab"/{data,logs,scripts}
run touch "$linux_lab/README.txt"
run cd "$linux_lab"
run ls -la

step '04. Redirecting output'
shell_command 'echo "Linux laboratory project" > README.txt'
shell_command 'echo "Working with the Bash shell" >> README.txt'
run cat README.txt
if ! command -v less >/dev/null && [[ $install_packages == true ]]; then
    run sudo apt update
    run sudo apt install -y less
fi
run less -FX README.txt

step '05. Copying, renaming, moving and deleting'
run touch data/notes.txt data/example.txt
run ls data
run cp data/notes.txt data/notes-copy.txt
run ls data
run mv data/notes-copy.txt data/notes-backup.txt
run ls data
run mv data/notes-backup.txt logs/
run ls data logs
run mv logs/notes-backup.txt scripts/
run ls logs scripts
run rm scripts/notes-backup.txt
run ls scripts

step '06. Log and pipeline'
printf '$ cat > logs/app.log <<\x27EOF\x27\n'
cat > logs/app.log <<'EOF'
INFO Application started
ERROR Cannot open configuration
INFO Application stopped
ERROR Connection failed
EOF
run cat logs/app.log
run grep ERROR logs/app.log
shell_command 'grep ERROR logs/app.log | wc -l'

step '07. Finding files by extension'
run touch scripts/example.py data/check.py logs/debug.log
for extension in py txt log; do
    run find . -type f -name "*.$extension"
done

step '08. Running a Bash script'
shell_command 'printf "%s\n" "#!/bin/bash" "echo \"Hello from Linux\"" > scripts/hello.sh'
run ls -l scripts/hello.sh
initial_status=0
run ./scripts/hello.sh || initial_status=$?
printf 'Exit status: %d\n' "$initial_status"
if (( initial_status != 126 )); then
    printf 'Expected permission denied before chmod. Use a Linux filesystem.\n' >&2
    exit 1
fi
run chmod u+x scripts/hello.sh
run ./scripts/hello.sh

step '09. Script permissions'
run ls -l scripts/hello.sh
run chmod 754 scripts/hello.sh
run ls -l scripts/hello.sh

step '10. User and groups'
run whoami
run id

step '11. Background process'
printf '$ sleep 300 &\n'
sleep 300 &
sleep_pid=$!
trap 'kill "$sleep_pid" 2>/dev/null || true' EXIT
run ps -p "$sleep_pid" -o pid,comm,args
run kill "$sleep_pid"
wait "$sleep_pid" || true
trap - EXIT
if run ps -p "$sleep_pid" -o pid,comm,args; then
    printf 'The sleep process is still running.\n' >&2
    exit 1
fi
printf 'Process %s has exited.\n' "$sleep_pid"

step '12. Disk and memory'
run df -h
run free -h

step '13. APT and tree'
if ! run tree --version; then
    if [[ $install_packages == false ]]; then
        printf 'Install tree with APT or use --install-packages on a fresh run.\n' >&2
        exit 1
    fi
    run sudo apt update
    run sudo apt install -y tree
    run tree --version
fi
run tree "$linux_lab"

step '14. APT and pip'
printf 'APT manages system packages. pip manages Python packages.\n'

step '15. Independent project'
run ls -ld "$server_project" || true
run mkdir -p "$server_project"/{config,data,logs,scripts,backup}
run cd "$server_project"
shell_command 'printf "%s\n" "port=8080" "log_level=INFO" > config/app.conf'
shell_command 'printf "%s\n" "INFO Service started" "WARNING Disk space low" "ERROR Cannot open data file" "INFO Retry scheduled" "ERROR Backup failed" > logs/server.log'
run cat config/app.conf
run cat logs/server.log
run grep ERROR logs/server.log
shell_command 'grep ERROR logs/server.log | wc -l'
shell_command 'printf "%s\n" "#!/bin/bash" "echo \"Server project is ready\"" > scripts/check_server.sh'
run chmod u+x scripts/check_server.sh
run ./scripts/check_server.sh
run cp config/app.conf backup/app.conf
run cmp config/app.conf backup/app.conf
run find . -type f -name '*.log'
run tree .
run ls -l scripts/check_server.sh
run chmod 755 scripts/check_server.sh
run ls -l scripts/check_server.sh
run stat -c '%a %n' scripts/check_server.sh
