#!/usr/bin/env bash
# Usage: tests/image.sh IMAGE
set -euo pipefail

image=${1:?usage: tests/image.sh IMAGE}

docker run --rm -i --platform linux/amd64 "$image" bash -s <<'IN_CONTAINER'
failed=0
max_mib=600

check() {
  local output
  if ! output=$(cd "$(mktemp -d)" && bash -euo pipefail -c "$2" 2>&1); then
    printf 'FAIL: %s\n%s\n' "$1" "$output"
    failed=1
  fi
}

# Measured first, before the checks write files.
size_mib=$(du -sxm / 2>/dev/null | cut -f1)
if [ "$size_mib" -gt "$max_mib" ]; then
  echo "FAIL: unpacked size is $size_mib MiB, limit is $max_mib MiB"
  failed=1
fi

check root '[ "$(id -u)" = 0 ]'
check git 'git init -q src
  git -C src -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m first
  git clone -q src copy
  git -C copy log --oneline | grep first'
check "curl and CA certificates" 'curl -fsS -o /dev/null --retry 3 https://github.com'
check node '[ "$(node -e "console.log(6 * 7)")" = 42 ]'
check npm 'npm --version'
check libatomic1 'ldconfig -p | grep -F libatomic.so.1'
check python3 'python3 -c "import json, ssl; print(json.dumps({}))"'
check jq 'echo "{\"a\": 1}" | jq -e ".a == 1"'
check make 'printf "all:\n\t@echo built\n" | make -f - | grep built'
check openssh-client 'ssh -V && ssh-keygen -q -t ed25519 -N "" -f key'
check openssl '[ "$(printf x | openssl dgst -sha256 -r | cut -c1-8)" = 2d711642 ]'
check procps 'ps -p $$ && pgrep -f bash'
check sudo '[ "$(sudo -n id -u)" = 0 ]'
check "zip and unzip" 'echo data > f && zip -q a.zip f && [ "$(unzip -p a.zip f)" = data ]'
check zstd 'echo data > f && tar --zstd -cf a.tar.zst f && [ "$(tar --zstd -xOf a.tar.zst f)" = data ]'
check xz-utils 'echo data > f && tar -cJf a.tar.xz f && [ "$(tar -xJOf a.tar.xz f)" = data ]'
check bzip2 'echo data > f && tar -cjf a.tar.bz2 f && [ "$(tar -xjOf a.tar.bz2 f)" = data ]'
check file 'file -L /bin/bash | grep ELF'
check patch 'echo old > f
  printf -- "--- f\n+++ f\n@@ -1 +1 @@\n-old\n+new\n" | patch f
  [ "$(cat f)" = new ]'
check "docker CLI" 'docker --version'
check "docker buildx" 'docker buildx version'

[ "$failed" = 0 ] && echo "OK: all tools work, unpacked size $size_mib MiB"
exit "$failed"
IN_CONTAINER
