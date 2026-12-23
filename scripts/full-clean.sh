#!/system/bin/sh
# Tested on Jio STB JHSD200 v3 (STB-JHSD200-11.3.24, Android 11 / SDK 30).
# Run manually over ADB or from a shell-level manager (Shizuku/Shevery).
#
# This script:
#   1. runs `am kill-all`;
#   2. force-stops recent packages that are still running (except KEEP_PACKAGES);
#   3. clears app caches with a temporary sys_storage_cache_max_bytes=0 workaround,
#      then restores the original value.
#
# WARNING: force-stops apps and purges caches. Do NOT run while someone is watching
# TV or recording. Review KEEP_PACKAGES and adjust for your installed apps.

KEEP_PACKAGES='^(com\.gathin\.tvhome|com\.hamondev\.shevery|com\.tvflow\.tv|org\.liskovsoft\.androidtv\.rukeyboard|com\.android\..*|com\.media\.jio\.sso\.stb)$'

rc=0
am kill-all || rc=$?

for pkg in $(dumpsys activity recents | sed -n 's/.*affinity=[0-9]*:\([^ ]*\).*/\1/p' | sort -u); do
  if printf '%s\n' "$pkg" | grep -Eq "$KEEP_PACKAGES"; then
    continue
  fi
  if ps -A -o NAME | grep -Fqx "$pkg"; then
    am force-stop "$pkg" || true
  fi
done

orig=$(settings get global sys_storage_cache_max_bytes)
settings put global sys_storage_cache_max_bytes 0 || true
pm trim-caches 999999999999 >/dev/null 2>&1 || true
case "$orig" in
  null|'')
    settings delete global sys_storage_cache_max_bytes >/dev/null 2>&1 || true
    ;;
  *)
    settings put global sys_storage_cache_max_bytes "$orig" >/dev/null 2>&1 || true
    ;;
esac

exit $rc
