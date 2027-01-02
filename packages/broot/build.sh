TERMUX_PKG_HOMEPAGE=https://github.com/Canop/broot
TERMUX_PKG_DESCRIPTION="A new way to see and navigate directory trees : https://dystroy.org/broot"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux-app-store"
TERMUX_PKG_VERSION=1.64.0
TERMUX_PKG_SRCURL=https://github.com/Canop/broot/archive/refs/tags/v1.64.0.tar.gz
TERMUX_PKG_SHA256=bbe18883071cdef0e227768e89ff1c797450cd97449e02b007aab322ad3d9f44
TERMUX_PKG_DEPENDS="rust"

termux_step_make_install() {
    cargo install --locked --path . --root "$TERMUX_PREFIX"
}
