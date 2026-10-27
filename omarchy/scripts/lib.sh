# Shared by the install-*.sh scripts: source it, don't run it.

OMARCHY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Packages both platforms stow (dotfiles/shared/), e.g. ghostty shaders.
SHARED_DIR="$(cd "$OMARCHY_DIR/../shared" && pwd)"

# stow_package <package> [stow options...]
# Stow omarchy/<package> into $HOME. Omarchy (or an app's first run) usually
# wrote its own copy of the files we ship, and stow refuses to link over a real
# file, so move each one aside to <file>.bak first. A target that already
# resolves to our file (linked, or inside a folded directory) is left alone.
stow_package() {
  stow_package_from "$OMARCHY_DIR" "$@"
}

# stow_shared_package <package> [stow options...]
# Same as stow_package, for shared/<package>.
stow_shared_package() {
  stow_package_from "$SHARED_DIR" "$@"
}

stow_package_from() {
  local dir=$1 pkg=$2 src target part parts
  shift 2

  while IFS= read -r -d '' src; do
    # A link left by a package whose files have since moved (e.g. into
    # shared/) dangles and blocks stow; move it aside too.
    target=$HOME
    IFS=/ read -ra parts <<<"${src#"$dir/$pkg/"}"
    for part in "${parts[@]}"; do
      target+=/$part
      if [[ -L $target && ! -e $target ]]; then
        mv "$target" "$target.bak"
        echo "Moved dangling link $target to $target.bak"
        break
      fi
    done

    target="$HOME/${src#"$dir/$pkg/"}"
    if [[ (-e $target || -L $target) && ! $target -ef $src ]]; then
      mv "$target" "$target.bak"
      echo "Moved existing $target to $target.bak"
    fi
  done < <(find "$dir/$pkg" -type f -print0)

  stow --dir="$dir" --target="$HOME" "$@" "$pkg"
}
