# Copyright 1999-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Coding agent CLI with read, bash, edit, write tools and session management"
HOMEPAGE="https://github.com/earendil-works/pi"
SRC_URI="https://github.com/earendil-works/pi/releases/download/v${PV}/pi-${PV}-source.tar.gz"
S="${WORKDIR}/pi-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
# npm ci needs network access
RESTRICT="mirror network-sandbox strip"

RDEPEND=">=net-libs/nodejs-22.19.0"
BDEPEND=">=net-libs/nodejs-22.19.0[npm]"

src_compile() {
	# Node bundle build (no bun needed)
	npm ci --ignore-scripts || die
	npm run build:offline || die
}

src_install() {
	local app=/opt/pi
	local pkg=packages/coding-agent

	insinto "${app}"
	doins -r ${pkg}/{dist,docs,examples,package.json,README.md,CHANGELOG.md}

	# Runtime externals left unbundled by the build
	insinto "${app}/node_modules/@silvia-odwyer"
	doins -r node_modules/@silvia-odwyer/photon-node
	insinto "${app}/node_modules"
	doins -r node_modules/jiti

	fperms +x "${app}/dist/bundle/cli.js"
	dosym -r "${app}/dist/bundle/cli.js" /usr/bin/pi
}
