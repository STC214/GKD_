#!/system/bin/sh

ui_print "*******************************"
ui_print " GKD + Keepalive Module"
ui_print "*******************************"
ui_print "- Runtime config: /data/adb/modules/gkd_ksu_sukisu/config.conf"

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/common/gkd.apk" 0 0 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/common/global_bridge.dex" 0 0 0644
set_perm "$MODPATH/zygisk/arm64-v8a.so" 0 0 0644
set_perm "$MODPATH/zygisk/x86_64.so" 0 0 0644

CONFIG="$MODPATH/config.conf"
GKD_PACKAGE=li.songe.gkd
GKD_USER_ID=0
GKD_REGISTER_XSPACE_MODULE=0
[ -f "$CONFIG" ] && . "$CONFIG"
# Owner 0 is the only matching engine. XSpace is a module-host registration only.
GKD_USER_ID=0
GKD_PACKAGE=li.songe.gkd
APK="$MODPATH/common/gkd.apk"
MARKER=${GKD_MARKER_PATH:-/data/adb/gkd_ksu_sukisu_app_installed}
ui_print "- Installing bundled GKD APK for Android user $GKD_USER_ID"

if [ ! -s "$APK" ]; then
    ui_print "! Bundled APK missing or empty: $APK"
    abort "GKD module installation failed"
fi
if [ ! -s "$MODPATH/common/global_bridge.dex" ] ||
   [ ! -s "$MODPATH/zygisk/arm64-v8a.so" ] || [ ! -s "$MODPATH/zygisk/x86_64.so" ] ||
   [ ! -s "$MODPATH/post-fs-data.sh" ]; then
    abort "Global bridge payload missing; install the complete module bundle"
fi
if ! pm install --user "$GKD_USER_ID" -r "$APK"; then
    ui_print "! APK installation failed for user $GKD_USER_ID"
    abort "GKD module installation failed; check package/signature compatibility"
fi
if ! pm list packages --user "$GKD_USER_ID" "$GKD_PACKAGE" | grep -Fxq "package:$GKD_PACKAGE"; then
    abort "APK install returned success but package verification failed"
fi

# Bootstrap only an unconfigured owner install. Never rewrite an existing store.
APP_FILES=${GKD_BOOTSTRAP_FILES_DIR:-/data/user/0/li.songe.gkd/files}
EXTERNAL_STORE=${GKD_BOOTSTRAP_EXTERNAL_STORE:-/storage/emulated/0/Android/data/li.songe.gkd/files/store/store.json}
if [ ! -f "$APP_FILES/store/store.json" ] && [ ! -f "$EXTERNAL_STORE" ]; then
    APP_UID=$(pm list packages -U --user 0 "$GKD_PACKAGE" | awk -v target="package:$GKD_PACKAGE" '
        $1 == target && $2 ~ /^uid:[0-9]+$/ { sub(/^uid:/, "", $2); print $2; exit }')
    case "$APP_UID" in ''|*[!0-9]*) abort "Fresh bootstrap UID lookup failed" ;; esac
    # Append only our service; retain every other accessibility service.
    # --brief may indent the component below human-readable service metadata.
    # Parse its first field, not column zero; allow bounded PackageManager settling.
    A11Y_SERVICE=
    A11Y_LOOKUP_ATTEMPT=0
    while [ "$A11Y_LOOKUP_ATTEMPT" -lt 5 ]; do
        A11Y_SERVICE=$(cmd package query-services --brief --user 0 \
            -a android.accessibilityservice.AccessibilityService -p "$GKD_PACKAGE" |
            awk -v prefix="$GKD_PACKAGE/" 'NF == 1 && index($1, prefix) == 1 { print $1; exit }')
        case "$A11Y_SERVICE" in "$GKD_PACKAGE/"?*) break ;; esac
        A11Y_LOOKUP_ATTEMPT=$((A11Y_LOOKUP_ATTEMPT + 1))
        [ "$A11Y_LOOKUP_ATTEMPT" -ge 5 ] || sleep 1
    done
    case "$A11Y_SERVICE" in "$GKD_PACKAGE/"?*) ;; *) abort "Accessibility service lookup failed" ;; esac
    # A failed read is not an empty service list. Abort before changing bootstrap state.
    CURRENT_SERVICES=$(settings --user 0 get secure enabled_accessibility_services) ||
        abort "Fresh bootstrap could not read the existing accessibility service list"
    [ "$CURRENT_SERVICES" = null ] && CURRENT_SERVICES=
    pm grant --user 0 "$GKD_PACKAGE" android.permission.WRITE_SECURE_SETTINGS || abort "Fresh bootstrap secure-settings grant failed"
    pm grant --user 0 "$GKD_PACKAGE" android.permission.POST_NOTIFICATIONS 2>/dev/null || true
    cmd appops set --user 0 "$GKD_PACKAGE" android:foreground_service_special_use allow 2>/dev/null || true
    mkdir -p "$APP_FILES"
    printf '1\n' > "$APP_FILES/module_bootstrap_v1"
    touch "$APP_FILES/.gkd"
    set_perm "$APP_FILES" "$APP_UID" "$APP_UID" 0700
    set_perm "$APP_FILES/module_bootstrap_v1" "$APP_UID" "$APP_UID" 0600
    set_perm "$APP_FILES/.gkd" "$APP_UID" "$APP_UID" 0600
    restorecon -R "$APP_FILES" 2>/dev/null || true
    case ":$CURRENT_SERVICES:" in
        *":$A11Y_SERVICE:"*) ;;
        *) settings --user 0 put secure enabled_accessibility_services "${CURRENT_SERVICES:+$CURRENT_SERVICES:}$A11Y_SERVICE" || abort "Fresh bootstrap accessibility setup failed" ;;
    esac
    settings --user 0 put secure accessibility_enabled 1 || abort "Fresh bootstrap accessibility enable failed"
    ui_print "- Fresh owner setup enabled; confirm GKD's initial Root approval once"
else
    ui_print "- Existing configuration retained; no automatic re-enable or permission rewrite"
fi
mkdir -p "${MARKER%/*}"
printf '%s\n' "$GKD_USER_ID" > "$MARKER"

# Register the same APK in an existing XSpace profile for LSPosed's per-user
# module registry. Do not launch a second GKD engine or enable its accessibility.
if [ "$GKD_USER_ID" = 0 ] && [ "$GKD_REGISTER_XSPACE_MODULE" = 1 ] &&
   pm list users | grep -q 'UserInfo{999:'; then
    if ! pm list packages --user 999 "$GKD_PACKAGE" | grep -Fxq "package:$GKD_PACKAGE"; then
        if ! cmd package install-existing --user 999 "$GKD_PACKAGE"; then
            abort "XSpace module registration failed"
        fi
        if ! pm list packages --user 999 "$GKD_PACKAGE" | grep -Fxq "package:$GKD_PACKAGE"; then
            abort "XSpace module registration verification failed"
        fi
        printf '999\n' > "$MARKER.xspace"
        ui_print "- Same APK registered for XSpace 999; no second engine started"
    fi
    ui_print "- Optional legacy module-host registration retained; global bridge needs no LSPosed target scope"
fi
ui_print "- GKD installed and verified for user $GKD_USER_ID"
ui_print "- Global bridge requires a working Zygisk host and one reboot after install/update"
ui_print "- One owner matching engine covers regular apps in users 0/999; GKD whitelist controls runtime eligibility"
