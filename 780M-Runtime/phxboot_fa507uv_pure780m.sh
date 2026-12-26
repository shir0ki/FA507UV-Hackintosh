#!/bin/bash
# FA507UV Pure 780M boot daemon (based on wujie14 phxboot.sh).
# Because FA507UV uses DisableVariableWrite=True, phxfb-boot=1 is injected via OpenCore config.plist NVRAM->Add.
# Any failure (m2_fail / hung marker / 3 GPU hangs) automatically removes phxfb-boot from disk0s1 EFI/OC/config.plist
# before rebooting so it can NEVER boot-loop.
G=/Users/Shared/gpu; export HOME=/Users/Shared
LOG=/var/log/phxboot.log; MARK=/var/db/phxboot.pending; OFF=$G/phxboot-off
ALLOW=/Library/GPUBundles/nvmtl-allow.txt; DR=/Library/Logs/DiagnosticReports
EXPECTED_EFI_UUID="YOUR-MACOS-EFI-PARTITION-UUID"
exec >>"$LOG" 2>&1
echo "== $(date '+%F %T') phxboot (FA507UV-pure780m)"
release() { sysctl -w debug.phxfb_hold=0 >/dev/null 2>&1; }
nv_commit() { nvram IONVRAM-FORCESYNCNOW-PROPERTY=phxfb >/dev/null 2>&1; }
disarm_efi_phxfb() {
    local dev mnt="/Volumes/EFI_PHXDISARM"
    dev="$(diskutil info "$EXPECTED_EFI_UUID" 2>/dev/null | awk -F': *' '/Device Identifier/{print $2; exit}')"
    [ -n "$dev" ] || { echo "disarm_efi_phxfb: EFI UUID $EXPECTED_EFI_UUID not found"; return 0; }
    mkdir -p "$mnt"
    if mount -t msdos "/dev/$dev" "$mnt" 2>/dev/null; then
        if [ -f "$mnt/EFI/OC/config.plist" ] && [ ! -d "$mnt/EFI/Microsoft" ]; then
            /usr/bin/python3 - "$mnt/EFI/OC/config.plist" <<'PYEOF'
import plistlib, pathlib, sys
p = pathlib.Path(sys.argv[1])
d = plistlib.loads(p.read_bytes())
nv = d.get("NVRAM", {}).get("Add", {}).get("7C436110-AB2A-4BBB-A880-FE41995C9F82", {})
nv.pop("phxfb-boot", None)
p.write_bytes(plistlib.dumps(d))
PYEOF
            echo "disarm_efi_phxfb: removed phxfb-boot from $dev EFI/OC/config.plist"
        fi
        umount "$mnt" 2>/dev/null || diskutil unmount "$dev" >/dev/null 2>&1 || true
    fi
    rmdir "$mnt" 2>/dev/null || true
}
apps_only() { printf '# phxboot: Metal for the built-in test tools only\n' > $ALLOW; }
DENY="mediaanalysisd photoanalysisd Spotlight Messages DynamicBackgroundPosterExtension"
all_apps() { { printf '# phxboot: Metal for every app%s\n' "$1"; for d in $DENY; do printf -- '-%s\n' "$d"; done
               printf '*\n'; [ -z "$2" ] || printf '%s\n' "$2"; } > $ALLOW; }
m2_fail() {
    echo "M2 failed ($1): PhxAMDFB off, disarming EFI phxfb-boot and rebooting"
    apps_only; sysctl -w debug.phxagdc=0 >/dev/null 2>&1
    disarm_efi_phxfb
    nvram -d phxfb-boot 2>/dev/null; nv_commit; rm -f "$MARK" $G/phxboot-m2; sync; shutdown -r now; exit 0
}
gpu_fail() {
    [ "$M2" = 1 ] && m2_fail "$1"
    echo "$1"; release; rm -f "$MARK"; exit 1
}
wait_fb() { for i in $(seq 1 90); do ioreg -rc IOFramebuffer -d0 | grep -q 'class ' && break; sleep 1; done; }
if [ -e "$OFF" ]; then echo "kill switch present: nothing to do"; release; exit 0; fi
if [ -e "$MARK" ]; then
    echo "previous attempt did not finish: phxboot and PhxAMDFB off"
    touch "$OFF"; rm -f "$MARK"; disarm_efi_phxfb; nvram -d phxfb-boot 2>/dev/null; nv_commit; sync
    wait_fb; ioreg -rc PhxAMDFB -d0 | grep -q PhxAMDFB && { echo "PhxAMDFB took the panel: rebooting"; shutdown -r now; exit 0; }
    release; exit 0
fi
for i in $(seq 1 60); do ioreg -l | grep -q '"phx-build"' && break; sleep 1; done
wait_fb
M2=0
for i in $(seq 1 75); do
    if sysctl -n debug.phxagdc >/dev/null 2>&1; then M2=1; break; fi
    if ! ioreg -rc PhxAMDFB -d0 | grep -q PhxAMDFB; then break; fi
    sleep 0.2
done
ioreg -l | grep -q '"phx-build"' || { [ $M2 = 1 ] && m2_fail "PhxBringup not loaded"; echo "PhxBringup not loaded"; exit 0; }
echo "PhxAMDFB on the panel: $M2"
touch "$MARK"; sync
apps_only
SDMA=1; [ -e "$G/gfxoff-off" ] && SDMA=0
(set -o pipefail; SDMA=$SDMA MC=1 CS=1 ADOPT=1 GFX=1 AG=1 bash $G/full.sh kiqsched | grep -E "^compute:|^gfx:|adopt") || gpu_fail "GPU bring-up failed"
$G/phxctl/mesboot claim || gpu_fail "accelerator claim failed"
sysctl -w debug.phxbos_flush=0 >/dev/null 2>&1
for i in $(seq 1 20); do ioreg -rc NMXAccel -d0 | grep -q NMXAccel && break; sleep 1; done
if ! ioreg -rc NMXAccel -d0 | grep -q NMXAccel; then
    gpu_fail "NMXAccel did not start"
fi
for i in $(seq 1 75); do
    if sysctl -n debug.nvaccelfb >/dev/null 2>&1 && sysctl -n debug.nvaccel_iop >/dev/null 2>&1; then break; fi
    sleep 0.2
done
if [ $M2 = 1 ]; then
    sysctl -w debug.nvaccelfb=1 >/dev/null || m2_fail "framebuffer preparation failed"; sleep 1
    sysctl -w debug.nvaccel_iop=1 >/dev/null || m2_fail "scanout preparation failed"; sysctl -w debug.nvaccelfb=3 >/dev/null || m2_fail "framebuffer arming failed"; sleep 1
    sysctl -w debug.phxagdc=1 >/dev/null || m2_fail "AGDC arming failed"; sleep 1
    sysctl -w debug.nvaccel_iop_sse=1 >/dev/null
    sysctl -w debug.nvaccel_iop_vsync=1 >/dev/null 2>&1
    all_apps "; WindowServer composites on the 780M (armed only)" '!WindowServer'
    ioreg -rc PhxAMDFB -d2 | grep -q IOFramebufferUserClient && m2_fail "WindowServer opened the panel before the arming"
    before=$(ls $DR | grep -c '^WindowServer[-_]')
    release
    echo "armed and released at $(date '+%T'); agdc $(sysctl -n debug.phxagdc)"
    # Enable DCN 3.1.4 hardware zero-copy scanout once WindowServer has drawn its first frames
    for _ in $(seq 1 30); do
        if [ "$(sysctl -n debug.nvaccel_iop_ok 2>/dev/null || echo 0)" -ge 5 ]; then
            sysctl -w debug.phxfb_zerocopy=1 >/dev/null 2>&1 || true
            echo "zerocopy armed: $(sysctl -n debug.phxfb_zerocopy 2>/dev/null || echo 0)"
            break
        fi
        sleep 1
    done
    if [ ! -e "$G/gfxoff-off" ]; then
        # Keep clock gating (cg=1) on, but do not enable gfxoff while DCN zero-copy is active (prevents VMID15 faults)
        if [ "$(sysctl -n debug.phxfb_zerocopy 2>/dev/null || echo 0)" = "1" ]; then
            sysctl -w debug.phx_pm_cg=1 debug.phx_pm_gfxoff=0 >/dev/null 2>&1 || true
        else
            sysctl -w debug.phx_pm_cg=1 debug.phx_pm_gfxoff=1 >/dev/null 2>&1 || true
        fi
        echo "pm armed: cg=$(sysctl -n debug.phx_pm_cg 2>/dev/null || echo ?) gfxoff=$(sysctl -n debug.phx_pm_gfxoff 2>/dev/null || echo ?)"
    else
        echo "gfxoff-off present: skipping CG/GFXOFF"
    fi
    for ((t = 0; t < 90; t += 5)); do
        sleep 5
        n=$(( $(ls $DR | grep -c '^WindowServer[-_]') - before ))
        [ $n -ge 3 ] && m2_fail "WindowServer crashed or hung $n times on the 780M"
    done
    pgrep -qx WindowServer || m2_fail "no WindowServer"
    echo "WindowServer pid $(pgrep -x WindowServer), frames on the panel $(sysctl -n debug.nvaccel_iop_ok)"
else
    release
    all_apps " (WindowServer stays on the firmware framebuffer)" ""
fi
rm -f "$MARK"; sync
echo "done $(date '+%T')"

watch_hangs() {
    local base base_ips n n_ips now added added_ips previous=0
    base=$(ls "$DR" | grep -Ec '^WindowServer[-_].*\.(ips|spin)$')
    base_ips=$(ls "$DR" | grep -Ec '^WindowServer[-_].*\.ips$')
    while sleep 15; do
        n=$(ls "$DR" | grep -Ec '^WindowServer[-_].*\.(ips|spin)$')
        n_ips=$(ls "$DR" | grep -Ec '^WindowServer[-_].*\.ips$')
        if [ "$n" -lt "$base" ] || [ "$n_ips" -lt "$base_ips" ]; then
            base=$n; base_ips=$n_ips; previous=0; continue
        fi
        added=$((n - base)); added_ips=$((n_ips - base_ips))
        base=$n; base_ips=$n_ips
        [ "$added" -gt 0 ] || continue
        now=$(date +%s)
        if [ "$added_ips" -ge 2 ] || { [ "$previous" -gt 0 ] && [ "$now" -ge "$previous" ] && [ $((now - previous)) -le 300 ]; }; then
            echo "$(date '+%F %T') WindowServer hung twice within 5 minutes on the GPU: rebooting"
            echo "$now" >> "$G/hang-reboots"
            awk -v t=$((now - 3600)) '$1 > t' "$G/hang-reboots" > "$G/hang-reboots.tmp" && mv -f "$G/hang-reboots.tmp" "$G/hang-reboots"
            if [ "$(wc -l < "$G/hang-reboots" | tr -d ' ')" -ge 3 ]; then
                echo "3 GPU hangs within an hour: WindowServer goes back to the firmware framebuffer"
                disarm_efi_phxfb
                rm -f "$G/phxboot-m2"; nvram -d phxfb-boot 2>/dev/null; nv_commit
            fi
            sync; shutdown -r now; return
        fi
        previous=$now
    done
}
[ $M2 = 1 ] && watch_hangs
