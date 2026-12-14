TERMUX_PKG_HOMEPAGE=https://github.com/Canop/broot
TERMUX_PKG_DESCRIPTION="A new way to see and navigate directory trees : https://dystroy.org/broot"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux-app-store"
TERMUX_PKG_VERSION=1.63.0
TERMUX_PKG_SRCURL=https://github.com/Canop/broot/archive/refs/tags/v1.63.0.tar.gz
TERMUX_PKG_SHA256=e3543b9946ec281a30168ff8e5781775b9d5a7be38741ea56bd5edf2a7f2480a
TERMUX_PKG_DEPENDS="rust"

termux_step_make_install() {
    cargo install --locked --path . --root "$TERMUX_PREFIX"
}
