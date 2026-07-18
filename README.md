# claude-ops

**Claude Code 에이전트를 무인으로 운영하세요.** 당신이 자리를 비운 사이에도 AI 코딩 에이전트가 계속 일하게 하는, 의존성 0의 작은 도구 모음 — 한도 뒤에 재개하고, 무엇을 했는지 기억하고, 같은 실수를 반복하지 않게.

[English](README.en.md) · **한국어**

![Tools](https://img.shields.io/badge/tools-3-blue)
![Dependencies](https://img.shields.io/badge/runtime%20deps-0-brightgreen)
![Tokens to run](https://img.shields.io/badge/tokens%20to%20watch-0-brightgreen)
![License](https://img.shields.io/badge/license-MIT-green)

---

AI 코딩 에이전트는 일을 *하는* 데는 뛰어나지만 *계속하는* 데는 형편없습니다. 사용량 한도에 걸리면 그 자리에 멈춥니다. 지난달에 어떻게 풀었는지 잊습니다. 첫 번째를 기억하는 게 없어서 같은 실수를 두 번 합니다.

`claude-ops`는 그 공백을 메우는 세 개의 작은 도구입니다. 각각 한 가지만 하고, 따로 설치되고, 런타임 의존성이 0이며, 결정적으로 **그저 지켜보는 데는 토큰을 쓰지 않습니다.** 로컬 로그와 파일을 읽을 뿐, 모델은 실제 작업을 할 때만 호출됩니다.

| 도구 | 메우는 공백 | 한 줄 |
|---|---|---|
| **[afterlimit](https://github.com/dawith-ai/afterlimit)** | 한도로 멈추고 리셋까지의 시간이 버려짐 | 한도가 풀리는 순간 멈춘 세션을 재개 |
| **[recall](https://github.com/dawith-ai/recall)** | "이거 전에 풀었는데 — 어느 세션이었지?" | 모든 과거 세션을 밀리초에 전문 검색 |
| **[guard](https://github.com/dawith-ai/guard)** | 이미 한 실수를 또 반복 | 작업 전 조회하고 틀리면 기록하는 회귀 원장 |

셋이 합쳐지면 "에이전트를 지켜보기"가 "내키면 확인하기"로 바뀝니다.

## 새벽 3시의 이야기

금요일 저녁에 작업을 넣어두고 노트북을 덮습니다.

1. 에이전트가 밤 11시에 사용량 한도에 걸려 멈춥니다.
2. **afterlimit**이 새벽 4시 리셋을 감지해 멈춘 세션을 재개합니다 — 진행 중이던 할 일 목록 그대로.
3. 인증 모듈을 건드리기 전에 에이전트가 **guard check "auth"**를 실행하고, 여기서 재인증을 한 번 깨뜨린 적이 있음을 봅니다; 버그를 반복하는 대신 기록된 규칙을 적용합니다.
4. 월요일 아침, **recall search "주말에 뭐가 나갔지"**로 무슨 일이 있었는지 정확히 되짚습니다.

지켜보는 데 든 토큰은 0. 실제 작업만 비용이 들었습니다.

## 설치

각 도구는 독립적입니다 — 원하는 것만 설치하세요:

```bash
pip install git+https://github.com/dawith-ai/afterlimit    # 한도 재개 (+ 백그라운드 스케줄러)
pip install git+https://github.com/dawith-ai/recall        # 세션 검색
pip install git+https://github.com/dawith-ai/guard         # 회귀 원장
```

또는 키트 전체를 한 번에:

```bash
git clone https://github.com/dawith-ai/claude-ops && cd claude-ops
./install.sh            # 세 개 모두 설치 (이미 있는 건 건너뜀)
```

모든 도구는 **Python 3.11+**과 `claude` CLI만 있으면 됩니다. macOS·Linux에서 그 외 의존성 없음.

## 설계 원칙

키트 전체가 같은 세 규칙을 따릅니다 — 그 일관성이 핵심입니다:

- **관찰에 토큰 0.** 감시·검색·조회는 전부 로컬 상태를 읽습니다. 모델은 당신이 시킨 작업을 수행할 때만 호출됩니다. 비용은 한 일에 비례하지, 지켜본 시간에 비례하지 않습니다.
- **런타임 의존성 0.** 모든 도구가 표준 라이브러리만. 검증할 것도, 설치 시 깨질 것도, 라이선스 충돌도 없어서 키트 전체 검수가 사소해집니다.
- **시간대·언어에 정확.** 리셋 시각, 타임스탬프, 검색이 서울에서든 뉴욕에서든 베를린에서든 똑같이 동작합니다 — 순진한 도구가 틀리는 한국어 전문 검색을 포함해서.

각 도구는 작고, 코어가 순수하며, 테스트로 덮여 있습니다(`pytest -q`). CI는 macOS/Linux × Python 3.11–3.13.

## 선택: 토큰 절감

이미 코딩 에이전트에 토큰 절감 프록시를 쓰고 있다면, `claude-ops`는 그것과 깔끔하게 조합됩니다 — 키트 자체가 토큰 비용을 더하지 않으므로 프록시의 절감이 그대로 통과합니다. (그런 프록시는 서드파티이며 이 키트의 일부가 아닙니다.)

## 로드맵

- 세 도구를 앞에서 묶는 통합 `claude-ops` 명령.
- `recall`을 MCP 서버로 — 에이전트가 자기 과거를 직접 검색.
- 다른 코딩 에이전트 CLI용 어댑터 (한도 파싱·원장 코어는 에이전트에 종속되지 않음).

기여를 환영합니다 — 각 도구에 `good first issue` 하기 좋은 표면이 있습니다.

## 라이선스

[MIT](LICENSE). Anthropic과 제휴하거나 승인받지 않았습니다.
