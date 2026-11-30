#!/bin/bash
# System Taiyaar (macOS). Usage: ./setup.sh [all | <step> ...]

# Checked before lib.sh puts Homebrew on this script's PATH
SHELL_HAD_BREW="$(command -v brew || true)"
source "$(dirname "$0")/Bootup/lib.sh"

[ "$(uname -s)" = "Darwin" ] || die "This is the macOS branch. Use the Ubuntu branch on Linux."

# 'all' is for a fresh machine, so it leaves out clean, update and maintain.
ALL_STEPS="essentials rc ssh apps docker ros"

script_for() {
    case "$1" in
        essentials) echo essentials.sh ;;
        ssh)        echo ssh-keygen.sh ;;
        ros)        echo ROS.sh ;;
        clean)      echo clean.sh ;;
        apps)       echo install.sh ;;
        docker)     echo docker.sh ;;
        rc)         echo rc.sh ;;
        update)     echo update.sh ;;
        maintain)   echo maintain.sh ;;
        *)          return 1 ;;
    esac
}

usage() {
    cat <<USAGE
Usage: ./setup.sh [all | <step> ...]

  1) essentials   Homebrew, git, node, git identity
  2) ssh          SSH key, shown and copied to the clipboard
  3) ros          Pixi and RoboStack (ROS/ROS2)
  4) clean        Homebrew, Conda and mac-cleaner-cli cleanup
  5) apps         Pick apps from the Brewfile and install them
  6) docker       Docker Desktop and XQuartz
  7) rc           Link the rc files into \$HOME
  8) update       Update Homebrew and Conda packages
  9) maintain     update, move Downloads to iCloud, then clean
  a) all          $ALL_STEPS
USAGE
}

if [ $# -eq 0 ]; then
    usage
    [ -t 0 ] || exit 1
    echo
    read -r -p "Pick steps (e.g. 1 2 5, or a): " choice
    for c in $choice; do
        case "$c" in
            1) set -- "$@" essentials ;;
            2) set -- "$@" ssh ;;
            3) set -- "$@" ros ;;
            4) set -- "$@" clean ;;
            5) set -- "$@" apps ;;
            6) set -- "$@" docker ;;
            7) set -- "$@" rc ;;
            8) set -- "$@" update ;;
            9) set -- "$@" maintain ;;
            a|all) set -- "$@" all ;;
            *) die "Unknown choice: $c" ;;
        esac
    done
    [ $# -gt 0 ] || exit 0
fi

steps=""
for arg in "$@"; do
    case "$arg" in
        -h|--help) usage; exit 0 ;;
        all) steps="$steps $ALL_STEPS" ;;
        *)
            script_for "$arg" >/dev/null || { usage; die "Unknown step: $arg"; }
            steps="$steps $arg"
            ;;
    esac
done

# A failed step should not stop the rest of a fresh install.
failed=""
for step in $steps; do
    bash "$REPO_DIR/Bootup/$(script_for "$step")" || failed="$failed $step"
    load_brew || true
done

echo -e "\n$SEPARATOR"
if [ -z "$SHELL_HAD_BREW" ] && command -v brew >/dev/null; then
    warn "This terminal started before Homebrew was on its PATH. Open a new Terminal window to use brew."
fi
if [ -n "$failed" ]; then
    warn "Finished with failures:$failed"
    exit 1
fi
ok "🎉 All done:$steps"
