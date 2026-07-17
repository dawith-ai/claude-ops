#!/usr/bin/env bash
# claude-ops — 무인 운영 키트 통합 설치.
# 세 도구를 각각 설치한다. 이미 있으면 건너뛴다.
#
#   ./install.sh            전부 설치
#   ./install.sh recall     특정 도구만
set -euo pipefail

ORG="https://github.com/dawith-ai"
TOOLS=(afterlimit recall guard)

die()  { echo "오류: $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

check_python() {
  have python3 || die "python3 가 필요합니다."
  python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' \
    || die "Python 3.11 이상이 필요합니다."
}

installer() {
  # pipx 를 우선(격리 설치), 없으면 pip --user 로 폴백
  if have pipx; then
    echo "pipx install --force"
  else
    echo "python3 -m pip install --user --quiet --upgrade"
  fi
}

install_one() {
  local tool="$1"
  if have "$tool"; then
    echo "  = $tool 이미 설치됨 — 건너뜀 ($($tool --version 2>/dev/null || echo '?'))"
    return 0
  fi
  echo "  + $tool 설치 중…"
  # shellcheck disable=SC2091
  $(installer) "git+$ORG/$tool" >/dev/null 2>&1 \
    && echo "    ✅ $tool" \
    || echo "    ⚠️  $tool 설치 실패 — 수동: pip install git+$ORG/$tool"
}

main() {
  check_python
  local selected=("$@")
  [ ${#selected[@]} -eq 0 ] && selected=("${TOOLS[@]}")

  echo "claude-ops 설치"
  for tool in "${selected[@]}"; do
    case " ${TOOLS[*]} " in
      *" $tool "*) install_one "$tool" ;;
      *) echo "  ? 알 수 없는 도구: $tool (가능: ${TOOLS[*]})" ;;
    esac
  done

  echo
  echo "완료. 각 도구를 확인하세요:"
  echo "  afterlimit scan     # 한도로 멈춘 세션"
  echo "  recall index && recall search \"<질의>\""
  echo "  guard check \"<키워드>\""
  echo
  echo "afterlimit 을 백그라운드로 돌리려면 그 저장소의 install.sh 를 실행하세요"
  echo "(launchd/systemd 등록): $ORG/afterlimit"
}

main "$@"
