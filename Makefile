################################################################################
PORTNAME=			fvwm3
DISTVERSION=			g20261220
CATEGORIES=			x11-wm
MASTER_SITES=			GH
PKGNAMESUFFIX=			-dev
DISTNAME=			${PORTNAME}-${GH_TAGNAME}
DIST_SUBDIR=			${PORTNAME}${PKGNAMESUFFIX}

MAINTAINER=			nope@nothere
COMMENT=			F? Virtual Window Manager
WWW=				https://www.fvwm.org/

LICENSE=			GPLv2

LIB_DEPENDS=			libfontconfig.so:x11-fonts/fontconfig \
				libevent.so:devel/libevent \
				libxkbcommon.so:x11/libxkbcommon

USES=				pkgconfig python xorg perl5 \
				meson compiler:c11 cpe localbase:ldflags \
				shebangfix desktop-file-utils

CPE_VENDOR=			fvwm
CPE_PRODUCT=			fvwm
USE_GITHUB=			yes
GH_ACCOUNT=			fvwmorg
GH_PROJECT=			fvwm3
GH_TAGNAME=			fbdb9921e825da28ea5bc7c28d06e39f66bfa3c8

USE_XORG=			ice x11 xext xft xrandr xtrans

MESON_ARGS=			-Dpython=${PYTHON_CMD} \
				--auto-features=disabled \
				--buildtype=minsize
MESON_BUILD_DIR=		.build
#meson setup: error: The argument for option '-D' must be in OPTION=VALUE format.
CONFLICTS_INSTALL=		fvwm fvwm-2.* fvwm3

# Needs x11/libxkbcommon as a dependency for build
#
# DEVELOPER="YES" has schizophrenic suggestions:
#
# With no libevent.so:devel/libevent it tells me:
#   Warning: you need LIB_DEPENDS+=libevent-2.1.so:devel/libevent
#
# Or, if libevent.so:devel/libevent is added since libevent-2.1.so isn't found:
#   Warning: you might not need LIB_DEPENDS on libevent.so
#
################################################################################
OPTIONS_DEFINE=				FREETYPE FRIBIDI GOLANG ICONV \
					MANPAGES NLS PNG SVG SYSTRAY XCURSOR XDG \
					XFIXES XPM XRENDER XSM
OPTIONS_DEFAULT=			MANPAGES PNG SVG XCURSOR XDG XFTTEST XRENDER XSM
OPTIONS_RADIO=				SVG_BACKEND
OPTIONS_RADIO_SVG_BACKEND=		CAIRO CAIROSVG LIBSVG
OPTIONS_SUB=				yes

CAIROSVG_DESC=				Use CairoSVG as a librsvg backend (cairo-svg)
CAIRO_DESC=				Use Cairo as a librsvg backend (cairo)
FREETYPE_DESC=				Enable freetype support (freetype)
FRIBIDI_DESC=				Enable fribidi support (bidi)
GOLANG_DESC=				Build Golang modules: FvwmPrompt (golang)
ICONV_DESC=				Enable iconv support (iconv)
LIBSVG_DESC=				Use librsvg as a librsvg backend (librsvg-cairo)
MANPAGES_DESC=				Enable generation of man pages via mandoc (mandoc)
NLS_DESC=				Enable NLS (nls)
PNG_DESC=				Enable png support (png)
SVG_DESC=				Enable SVG support (svg) Requires librsvg + one backend
SYSTRAY_DESC=				Add support for system tray via stalonetray
XCURSOR_DESC=				Enable Xcursor support (xcursor)
XDG_DESC=				Add py-pyxdg dependency for menu generator
XFIXES_DESC=				Enable XFixes support (xfixes)
XPM_DESC=				Enable X PixMap support (xpm)
XRENDER_DESC=				Enable XRender support (xrender)
XSM_DESC=				Enable session management support (sm)

#
################################################################################
#  GOLANG option seems to need x11-wm/fvwm3-dev to be accessible to git

CAIROSVG_BUILD_DEPENDS=		${PYTHON_PKGNAMEPREFIX}cairosvg>=0:graphics/py-cairosvg@${PY_FLAVOR}
CAIROSVG_MESON_ENABLED=		cairo-svg

CAIRO_LIB_DEPENDS=		libcairo.so:graphics/cairo
CAIRO_MESON_ENABLED=		cairo

FREETYPE_LIB_DEPENDS=		libXft.so:x11-fonts/libXft
FREETYPE_MESON_ENABLED=		freetype

FRIBIDI_LIB_DEPENDS=		libfribidi.so:converters/fribidi
FRIBIDI_MESON_ENABLED=		bidi

GOLANG_USES=			go:no_targets
GOLANG_MESON_ENABLED=		golang

ICONV_RUN_DEPENDS=		${LOCALBASE}/lib/libiconv.so:converters/libiconv
ICONV_MESON_ENABLED=		iconv

LIBSVG_USE=			GNOME=librsvg2
LIBSVG_MESON_ENABLED=		libsvg-cairo

MANPAGES_BUILD_DEPENDS=		asciidoctor:textproc/rubygem-asciidoctor
MANPAGES_MESON_TRUE=		mandoc

NLS_USES=			gettext-runtime
NLS_MESON_ENABLED=		nls

PNG_LIB_DEPENDS=		libpng16.so:graphics/png
PNG_MESON_ENABLED=		png

SVG_USES=			gnome
SVG_USE=			GNOME=cairo,glib20,gdkpixbuf,librsvg2
SVG_MESON_ENABLED=		svg

SYSTRAY_RUN_DEPENDS=		stalonetray:x11/stalonetray

XCURSOR_USE=			XORG=xcursor
XCURSOR_MESON_ENABLED=		xcursor

# py-xdg fails with python3.9 which is why python 3.7-3.8 was in Uses
XDG_RUN_DEPENDS=		${PYTHON_SITELIBDIR}/xdg/__init__.py:devel/py-pyxdg@${PY_FLAVOR}

XFIXES_USE=			XORG=xfixes
XFIXES_MESON_ENABLED=		xfixes

XPM_USE=			XORG=xpm
XPM_MESON_ENABLED=		xpm

XRENDER_USE=			XORG=xrender
XRENDER_MESON_ENABLED=		xrender

XSM_USE=			XORG=sm
XSM_MESON_ENABLED=		sm

.include <bsd.port.options.mk>

# Force at least one backend when SVG is selected
.if ${PORT_OPTIONS:MSVG}
.  if empty(PORT_OPTIONS:MCAIRO) && empty(PORT_OPTIONS:MCAIROSVG) && empty(PORT_OPTIONS:MLIBSVG)
# default to the one that is usually present
CAIRO_MESON_ENABLED=		cairo
.  endif
.endif

################################################################################

post-stage-NLS-on:
	@${MKDIR} ${STAGEDIR}${LOCALBASE}/share/fvwm3
	@${MV} ${STAGEDIR}${LOCALBASE}/share/locale/ \
	${STAGEDIR}${LOCALBASE}/share/fvwm3/

.include <bsd.port.mk>
