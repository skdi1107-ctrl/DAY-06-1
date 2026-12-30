# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 현재 상태

냉장고 사진으로 레시피를 추천하는 휴대폰용 웹앱. 3단계(프로필·저장)까지 만들었다. Vercel에 배포했다: https://cookfridge.vercel.app 남은 것은 실제 휴대폰 확인이다(`STEPS.md`의 빈 칸).

- `PRD.md`: 기능, 표, 권한, 디자인, 완성 기준. `(제안)` 표시는 사용자가 직접 요청한 것이 아니라 Claude가 정한 내용이다.
- `STEPS.md`: 재료 찾기 → 레시피 추천 → 프로필·저장 3단계. 단계의 확인 항목을 모두 통과한 뒤 다음 단계로 넘어간다.

## 명령

빌드, 린트, 자동 테스트가 없다. npm을 쓰지 않기로 했으므로 `package.json`이나 빌드 도구를 추가하지 않는다. 확인은 `STEPS.md`의 단계별 확인 항목으로 한다.

- 화면: `index.html`을 브라우저로 바로 열거나, `.claude/launch.json`의 `fridge`로 `http://localhost:4173`에 띄운다.
- 화면 배포: `main`에 push하면 Vercel 프로젝트 `day-06-1`이 자동으로 배포한다. 로그인 없이 열리는 주소는 `cookfridge.vercel.app`(대표)과 `day-06-1-seven.vercel.app`이고, 나머지 `*-skdi1107-ctrl.vercel.app` 주소는 Vercel 로그인을 요구한다. 문서와 `supabase/`는 `.vercelignore`로 빼 둔다. 새 문서나 폴더를 더하면 공개해도 되는지 보고 여기에도 더한다.
- 표 바꾸기: `supabase/migrations/`의 파일과 Supabase에 적용한 마이그레이션을 항상 같게 둔다.
- 함수 배포: Supabase 프로젝트 `ozrbfeychqbvaciclmqw`에 `verify_jwt`를 끄고 배포한다. 저장소의 코드와 배포된 코드를 항상 같게 둔다.
- 함수를 터미널에서 시험할 때 Windows의 `curl -d`에 한글을 직접 쓰면 깨진다. 화면에서 시험하거나 UTF-8 파일을 `--data-binary @파일`로 보낸다.
- 함수 오류: Supabase 로그의 `function_logs`에 제공사 이름과 원인이 남는다.

## 구조

브라우저가 부르는 길은 두 갈래다.

- **AI가 필요한 일:** `index.html` → Edge Function → OpenRouter
  - `find-ingredients`: 줄인 사진 1장 → 재료 이름 목록
  - `suggest-recipes`: 사용자가 고친 재료 목록 → 레시피 3개
- **저장·읽기:** `index.html` → Supabase 표 `profiles`, `recipes`에 직접 접근(Edge Function을 거치지 않음)

HTML, CSS, JavaScript는 모두 `index.html` 하나에 둔다.

## 꼭 지킬 결정

- AI 키는 Supabase Secrets의 `OPENROUTER_API_KEY`에서 Edge Function만 읽는다. `index.html`에는 Supabase 주소와 publishable key만 넣는다.
- 두 함수 모두 `verify_jwt`를 끄고, 모델은 OpenRouter `models` 목록에 `nvidia/nemotron-3.5-super-vl:free` → `google/gemma-4-26b-a4b-it:free` → `google/gemma-4-31b-it:free` → `particle-ai/particle-1:free` 순서로 쓴다. 한 요청에는 3개까지만 넣는다: 처음에는 1~3번, 실패하면 3초 뒤 2~4번으로 한 번만 다시 시도한다. 요금이 나오지 않게 `:free` 모델만 쓴다.
- 목록에서 gemma 2개는 `structured_outputs`를 지원하지 않고 `response_format`까지만 지원한다. 그래서 함수에서 JSON 모양을 직접 검사하고, 틀리면 한 번만 다시 시도한다. 무료 한도(크레딧 구매가 없으면 하루 50번)가 있으므로 테스트 호출도 아낀다.
- 로그인 없이 `anon` 역할로 접근한다. INSERT는 `id`와 `created_at`을 뺀 칸에만 허용했으므로 칸을 더하면 GRANT도 더한다. 두 표 모두 RLS를 켜고 GRANT와 정책 **둘 다** SELECT·INSERT만 허용한다. UPDATE·DELETE는 막혀 있으므로 이것이 필요한 기능(덮어쓰는 upsert 포함)은 만들지 않는다.
- 레시피의 "더 필요한 재료"는 AI 말을 믿지 않고 `suggest-recipes`가 사용자 목록과 기본 양념 목록(`BASICS`)으로 다시 나눈다.
- 프로필은 이름뿐이고 이름은 중복되지 않는다. 이미 있는 이름을 넣으면 그 프로필을 연다.
- 사진은 저장하지 않는다.
- 같은 Supabase 프로젝트의 `guestbook` 표는 이 앱과 상관없으니 건드리지 않는다.
- 화면 문구와 문서는 한국어로 쓴다.
