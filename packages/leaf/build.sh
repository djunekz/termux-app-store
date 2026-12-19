TERMUX_PKG_HOMEPAGE=https://leaf.rivolink.mg
TERMUX_PKG_DESCRIPTION="Terminal Markdown previewer — GUI-like experience."
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux-app-store"
TERMUX_PKG_VERSION=1.29.4
TERMUX_PKG_SRCURL=https://github.com/RivoLink/leaf/archive/refs/tags/${TERMUX_PKG_VERSION}.tar.gz
TERMUX_PKG_SHA256=b212851d2c1e7528bf7d4ea03ddf8e16dea1530e485e35512dcf66ab35bf8c8f
TERMUX_PKG_DEPENDS="rust, bash"

termux_step_make_install() {
    cargo install --locked --path . --root "$TERMUX_PREFIX"
}
