PKG_CODE="SSTtls"
VERSION="2.0"
# Upstream tcltls 2.0 ships via the fossil browser with a -src suffix
# (tcltls-2.0-src.tar.gz), and the archive extracts to a timestamp-
# named directory like tcltls-20260121024900-5d3e3c3bf8/ rather than
# tcltls-2.0/. Normalize the extracted path back to tcltls-${VERSION}
# so downstream references stay stable across upstream repackages.
URL="https://core.tcl-lang.org/tcltls/uv/tcltls-${VERSION}-src.tar.gz"
SHA256="f1fa46067984c4096976f04f131fdea54c07ba45ce2b03a0697a0ea801e3a23a"

build_tcl_tls() {
    banner "Building: tcl-tls ${VERSION}"
    local dest="${STAGING}/tcl-tls"
    rm -rf "$dest" "${WORK}/tcltls-${VERSION}"

    ensure_deps tcl-tls

    download "${URL}" "${SOURCES}/tcltls-${VERSION}-src.tar.gz"
    verify_sha256 "${SOURCES}/tcltls-${VERSION}-src.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/tcltls-${VERSION}-src.tar.gz"

    # Normalize fossil's timestamp-named extraction dir into tcltls-${VERSION}.
    local extracted_dir
    extracted_dir=$(find "$WORK" -maxdepth 1 -type d -name 'tcltls-*' ! -name "tcltls-${VERSION}" | head -1)
    if [ -n "${extracted_dir}" ] && [ "${extracted_dir}" != "${WORK}/tcltls-${VERSION}" ]; then
        mv "${extracted_dir}" "${WORK}/tcltls-${VERSION}"
    fi

    cd "${WORK}/tcltls-${VERSION}"

    log "  Configuring tcl-tls..."
    source_sst_cache
    ./configure \
        --prefix="${PREFIX}" \
        --host="${TARGET}" \
        --build="$(gcc -dumpmachine)" \
        --with-tcl="${SYSROOT}${PREFIX}/lib" \
        --with-ssl-dir="${PREFIX}" \
        CC="${CC}" \
        CPPFLAGS="${COMMON_CPPFLAGS}" \
        CFLAGS="${COMMON_CFLAGS}" \
        LDFLAGS="${COMMON_LDFLAGS}" \
        LIBS="${COMMON_LIBS}" \
        > "${LOGS}/tcl-tls-configure.log" 2>&1 \
    || { log "  tcl-tls configure FAILED:"; tail -30 "${LOGS}/tcl-tls-configure.log"; return 1; }

    log "  Building tcl-tls..."
    logged_make "${LOGS}/tcl-tls-make.log" -j1

    log "  Installing tcl-tls..."
    logged_make "${LOGS}/tcl-tls-install.log" install DESTDIR="${dest}"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/tcl-tls"
}
