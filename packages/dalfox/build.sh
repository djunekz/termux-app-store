TERMUX_PKG_HOMEPAGE=https://dalfox.hahwul.com
TERMUX_PKG_DESCRIPTION="🌙🦊 Dalfox is a powerful open-source XSS scanner and utility focused on automation."
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@termux-app-store"
TERMUX_PKG_VERSION=3.4.1
TERMUX_PKG_SRCURL=https://github.com/hahwul/dalfox/archive/refs/tags/v3.4.1.tar.gz
TERMUX_PKG_SHA256=435e734e40ddff5d853b8633eb07d8ebc30eabb7d577e3501cb63eb510f9b28d

TERMUX_PKG_DEPENDS="rust"

termux_step_make_install() {
    cargo install --locked --path . --root "$TERMUX_PREFIX"
}
