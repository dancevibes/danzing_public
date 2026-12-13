#!/bin/bash
set -euo pipefail

echo "Xcode version:"
xcodebuild -version

objdump="$(xcrun --find llvm-objdump)"
echo "llvm-objdump path: $objdump"
echo "llvm-objdump version:"
"$objdump" --version

help_output="$("$objdump" --help 2>&1)"
for option in --macho --disassemble --symbolize-operands --disassemble-symbols; do
  if ! grep -Fq -- "$option" <<< "$help_output"; then
    echo "Xcode llvm-objdump does not advertise required option: $option" >&2
    exit 1
  fi
done

probe_dir="$(mktemp -d "${TMPDIR:-/tmp}/danzing-objdump.XXXXXX")"
trap 'rm -f "$probe_dir/probe.c" "$probe_dir/probe" "$probe_dir/disassembly.txt"; rmdir "$probe_dir"' EXIT

cat > "$probe_dir/probe.c" <<'EOF'
__attribute__((noinline)) int danzing_preflight_probe(int value) {
    return value + 1;
}

int main(void) {
    return danzing_preflight_probe(0);
}
EOF

xcrun --sdk macosx clang -O0 -g -o "$probe_dir/probe" "$probe_dir/probe.c"
probe_symbol="$(xcrun nm -g "$probe_dir/probe" | awk '/danzing_preflight_probe/ { print $NF; exit }')"
if [[ -z "$probe_symbol" ]]; then
  echo "Could not find the compiled preflight probe symbol." >&2
  exit 1
fi

"$objdump" \
  --macho \
  --disassemble \
  --symbolize-operands \
  "--disassemble-symbols=$probe_symbol" \
  "$probe_dir/probe" > "$probe_dir/disassembly.txt"
if ! grep -Fq "$probe_symbol" "$probe_dir/disassembly.txt" ||
    ! grep -Eq '^[[:space:]]*[0-9a-fA-F]+:' "$probe_dir/disassembly.txt"; then
  echo "llvm-objdump accepted the options but did not isolate the probe function." >&2
  cat "$probe_dir/disassembly.txt" >&2
  exit 1
fi

echo "Verified required llvm-objdump options against a compiled Mach-O probe."
