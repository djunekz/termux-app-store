TERMUX_PKG_HOMEPAGE=https://leaf.rivolink.mg
TERMUX_PKG_DESCRIPTION="Terminal Markdown previewer — GUI-like experience."
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux-app-store"
TERMUX_PKG_VERSION=1.29.5
TERMUX_PKG_SRCURL=https://github.com/RivoLink/leaf/archive/refs/tags/${TERMUX_PKG_VERSION}.tar.gz
TERMUX_PKG_SHA256=cad5ad5060dc5a1b3f33c8997337a196ae031bd1bec87c2aeb31ccf39f1c652f
TERMUX_PKG_DEPENDS="rust, bash"

termux_step_make_install() {
    cargo install --locked --path . --root "$TERMUX_PREFIX"
}
