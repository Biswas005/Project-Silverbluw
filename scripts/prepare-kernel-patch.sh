#!/usr/bin/env bash
set -euxo pipefail

TOPDIR="${TOPDIR:-$PWD/kernelbuild}"
REPLACEMENT_FILE="${REPLACEMENT_FILE:-$PWD/drivers/hp-wmi.c}"

mkdir -p "$TOPDIR"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS,repo}
echo "%_topdir $TOPDIR" > ~/.rpmmacros

dnf -y install dnf-plugins-core rpm-build python3 requests spectool rpmdevtools createrepo_c

dnf download --source kernel
SRC_RPM=$(ls -1 kernel-*.src.rpm | head -n1)
rpm -ivh "$SRC_RPM"
cd "$TOPDIR/SPECS"

spectool -g -R kernel.spec
rpmbuild -bp kernel.spec

REAL_TARGET=$(find "$TOPDIR/BUILD" -type f -path '*/drivers/platform/x86/hp/hp-wmi.c' | head -n1)
[[ -n "$REAL_TARGET" ]]

TMPDIR=$(mktemp -d)
mkdir -p "$TMPDIR/orig/drivers/platform/x86/hp" "$TMPDIR/new/drivers/platform/x86/hp"
cp -f "$REAL_TARGET" "$TMPDIR/orig/drivers/platform/x86/hp/hp-wmi.c"
cp -f "$REPLACEMENT_FILE" "$TMPDIR/new/drivers/platform/x86/hp/hp-wmi.c"

diff -urN "$TMPDIR/orig" "$TMPDIR/new" | \
  sed "s|$TMPDIR/orig/|a/|g; s|$TMPDIR/new/|b/|g" > "$TOPDIR/SOURCES/hp-wmi-custom.patch" || true
[[ -s "$TOPDIR/SOURCES/hp-wmi-custom.patch" ]]

if ! grep -q '^Patch999: hp-wmi-custom.patch$' kernel.spec; then
  awk '
    BEGIN {inserted=0}
    /^Patch[0-9]+:/ {last_patch=NR}
    {lines[NR]=$0}
    END {
      for (i=1;i<=NR;i++) {
        print lines[i]
        if (i==last_patch && inserted==0) {
          print "Patch999: hp-wmi-custom.patch"
          inserted=1
        }
      }
      if (last_patch==0) print "Patch999: hp-wmi-custom.patch"
    }
  ' kernel.spec > kernel.spec.new
  mv kernel.spec.new kernel.spec
fi

if ! grep -q '^%patch999 -p1$' kernel.spec; then
  sed -i '/^%prep/a %patch999 -p1' kernel.spec
fi
