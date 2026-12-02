# Works in zsh and bash, on macOS, Linux, WSL and Git Bash

# f: open the current folder in the file manager
if [[ "$OSTYPE" == darwin* ]]; then
  alias f='open -a Finder ./'
elif [[ -n "$WSL_DISTRO_NAME" || "$OSTYPE" == msys* || "$OSTYPE" == cygwin* ]]; then
  alias f='explorer.exe .'
else
  alias f='xdg-open ./ >/dev/null 2>&1'
fi
alias ll='ls -a'
alias p='python3'

# edit: first editor that is installed, Sublime preferred
alias edit='subl'
for _editor in subl kate code gnome-text-editor gedit; do
  if command -v "$_editor" >/dev/null; then
    alias edit="$_editor"
    break
  fi
done
unset _editor

# BASH_SOURCE is bash only; in zsh $0 is the file being sourced
_scripts_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")/.." && pwd -P)"
alias scripts="edit '$_scripts_dir' ."
unset _scripts_dir

resource () {
  if [ -n "$ZSH_VERSION" ]; then
    source "${ZDOTDIR:-$HOME}/.zshrc"
  else
    source ~/.bashrc
  fi
}

up () {
  cd ..
}

# Run as root: directly if already root, otherwise through sudo or doas
_as_root () {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null; then
    sudo "$@"
  else
    doas "$@"
  fi
}

update () {
  if [[ "$OSTYPE" == darwin* ]]; then
    brew update
    brew upgrade
    return
  fi

  if command -v ujust >/dev/null; then
    # Bazzite / Universal Blue: system image, flatpaks, brew and distroboxes
    ujust update
    return
  fi

  if command -v rpm-ostree >/dev/null && [ -e /run/ostree-booted ]; then
    rpm-ostree upgrade                                  # Silverblue, Kinoite
  elif command -v apt >/dev/null; then
    _as_root apt update                                 # Debian, Ubuntu, Mint
    _as_root apt upgrade -y
  elif command -v dnf >/dev/null; then
    _as_root dnf upgrade -y                             # Fedora, RHEL
  elif command -v pacman >/dev/null; then
    _as_root pacman -Syu                                # Arch, Manjaro
  elif command -v zypper >/dev/null; then
    if grep -qi tumbleweed /etc/os-release; then
      _as_root zypper dup -y                            # openSUSE Tumbleweed
    else
      _as_root zypper update -y                         # openSUSE Leap
    fi
  elif command -v apk >/dev/null; then
    _as_root apk update                                 # Alpine
    _as_root apk upgrade
  else
    echo "update: no supported package manager found"
  fi

  if command -v snap >/dev/null; then _as_root snap refresh; fi
  if command -v flatpak >/dev/null; then flatpak update -y; fi
  if command -v brew >/dev/null; then brew update && brew upgrade; fi
}

del () {
  rm -rf $1
}

# Many systems only have python3 outside a virtualenv
_run_python () {
  if command -v python >/dev/null; then
    python "$@"
  else
    python3 "$@"
  fi
}

makemigrations() {
  _run_python manage.py makemigrations
}

migrate() {
  _run_python manage.py migrate
}
