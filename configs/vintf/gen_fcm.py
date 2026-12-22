#!/usr/bin/env python3
"""Generate the device framework compatibility matrix from checkvintf's report.

Three defects in the previous generator, all proven by build 38's log:

1. AIDL versions were discarded.
   checkvintf writes AIDL versions as a trailing suffix:
       vendor.qti.gnss.ILocAidlGnss/default (@3)
   The old code ran  re.sub(r"\\s*\\(@\\d+\\)\\s*$", "", s)  which DELETED that
   suffix, then set ver=None for every AIDL entry and emitted no <version>.
   An AIDL entry in a compatibility matrix without <version> matches no
   instance, so all 7 AIDL HALs stayed "missing" even though they were listed.

   HIDL versions live in the name (foo@1.0::IFoo) and were already handled.

2. The package filter skipped test HALs.
   Only ^(android|vendor|com)\\. was accepted, so
       interfaces.factoryAta@1.0::IFactoryAta/default
   never entered the matrix. Widened to ^(interfaces)\\. as well.

3. No level attribute.
   AOSP framework matrices carry both level="N" and type="framework"
   (compatibility_matrix.7.xml). Emitting level="7" makes the assembled
   compatibility_matrix.device.xml unambiguous.

Everything stays optional="true": these describe what the vendor image offers,
not what the platform requires, so a missing HAL can never block a boot.
"""
import os
import re

ROOT = os.path.expanduser("~/sm4450/romws")
LOG = os.path.join(
    ROOT, "out/target/product/sky/obj/PACKAGING/check_vintf_all_intermediates/"
          "check_vintf_compatible.log")
OUT = os.path.join(ROOT,
    "device/xiaomi/sm4450-common/configs/vintf/framework_compatibility_matrix.xml")
LEVEL = "7"

text = open(LOG, errors="replace").read()
m = re.search(
    r"not specified in framework compatibility matrix:(.*?)Suggested fix", text, re.S)
if not m:
    raise SystemExit("missing-instance block not found in the log")

# (fmt, package, version) -> {interface: set(instances)}
hals = {}
samples = []

for line in m.group(1).splitlines():
    s = line.strip()
    if not s or not re.match(r"^(android|vendor|com|interfaces)\.", s):
        continue

    # pull the AIDL version suffix BEFORE stripping anything
    avail = None
    am = re.search(r"\(@(\d+)\)\s*$", s)
    if am:
        avail = am.group(1)
        s = s[:am.start()].strip()

    if "/" not in s:
        continue
    path, _, inst = s.partition("/")
    inst = inst.strip()
    if not path or not inst:
        continue

    if "@" in path and "::" in path:
        fmt = "hidl"
        pkg_ver, _, iface = path.partition("::")
        name, _, ver = pkg_ver.partition("@")
    else:
        fmt = "aidl"
        ver = avail                      # <-- the fix
        if "." not in path:
            continue
        name, _, iface = path.rpartition(".")

    if not name or not iface:
        continue

    hals.setdefault((fmt, name, ver), {}).setdefault(iface, set()).add(inst)
    if len(samples) < 5:
        samples.append((fmt, name, ver, iface, inst))

bad = [k for k in hals
       if not k[1].startswith(("android.", "vendor.", "com.", "interfaces."))]
if bad:
    raise SystemExit("malformed package names: %r" % bad[:3])

lines = ['<?xml version="1.0" encoding="utf-8"?>',
         "<!--",
         "    Vendor HALs shipped by this device's stock blobs that the platform",
         "    framework compatibility matrix does not list.",
         "",
         "    Generated from check_vintf_compatible's own missing-instance report by",
         "    device/xiaomi/sm4450-common/configs/vintf/gen_fcm.py -- do not hand edit.",
         "",
         '    level="%s" mirrors compatibility_matrix.7.xml: a framework matrix must' % LEVEL,
         "    declare the FCM level it belongs to.",
         "",
         '    All entries are optional="true": they describe what the vendor image',
         "    provides, not what the platform requires, so they must never block a",
         "    boot when a given HAL is absent.",
         "-->",
         '<compatibility-matrix version="1.0" type="framework" level="%s">' % LEVEL]

for key in sorted(hals, key=lambda k: (k[1], k[0], k[2] or "")):
    fmt, name, ver = key
    lines.append('    <hal format="%s" optional="true">' % fmt)
    lines.append("        <name>%s</name>" % name)
    if ver:
        lines.append("        <version>%s</version>" % ver)
    for iface in sorted(hals[key]):
        lines.append("        <interface>")
        lines.append("            <name>%s</name>" % iface)
        for inst in sorted(hals[key][iface]):
            lines.append("            <instance>%s</instance>" % inst)
        lines.append("        </interface>")
    lines.append("    </hal>")

lines.append("</compatibility-matrix>")
lines.append("")
open(OUT, "w").write("\n".join(lines))

# self-check: no duplicate <interface><name> inside one <hal> block
blocks = re.findall(r"<hal\b.*?</hal>", "\n".join(lines), re.S)
dupes = sum(1 for b in blocks
            if len(re.findall(r"<interface>\s*<name>([^<]+)</name>", b))
            != len(set(re.findall(r"<interface>\s*<name>([^<]+)</name>", b))))
if dupes:
    raise SystemExit("%d HAL blocks have duplicate <interface><name>" % dupes)

aidl_missing_ver = [k for k in hals if k[0] == "aidl" and not k[2]]
print("HAL entries : %d" % len(hals))
print("interfaces  : %d" % sum(len(v) for v in hals.values()))
print("instances   : %d" % sum(len(i) for v in hals.values() for i in v.values()))
print("AIDL entries lacking a version: %d %s"
      % (len(aidl_missing_ver), aidl_missing_ver[:3]))
print("\nsamples:")
for fmt, name, ver, iface, inst in samples:
    print("  %-5s %-46s %-5s %-26s %s" % (fmt, name, ver or "-", iface, inst))
print("\nwrote %s (%d bytes)" % (OUT, os.path.getsize(OUT)))
