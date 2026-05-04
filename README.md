# personal-mcp-rails

> Rails 8.1 확장 버전 — `fast-mcp` gem 1.6.0 기반
> **Windows · macOS · Linux 모두 동일하게 동작.**
> 아래 명령을 **위에서 아래로 한 줄씩 복붙**하면 끝납니다.

> 🚨 **Windows 사용자: 네이티브 Ruby는 권장하지 않습니다 (nokogiri/sqlite3 native gem 빌드 거의 항상 실패). WSL2 + Ubuntu 위에서 진행하세요.**
>
> WSL2 처음이면 → 상위 README의 [0-W-WSL 섹션](../README.md#0-w-wsl-windows-사용자용-wsl2--ubuntu-세팅-rails-트랙-필수)을 먼저 따라하고 돌아오세요.

---

## 0. 사전 준비 (한 번만)

| 도구 | 최소 버전 | 설치 (macOS / Linux / WSL2 Ubuntu) |
|---|---|---|
| Ruby | 3.2+ | macOS: `brew install rbenv ruby-build && rbenv install 3.4.2 && rbenv global 3.4.2` |
| | | Linux/WSL: 상위 [README의 0-L 섹션](../README.md#0-l-linux-ubuntudebian-사전-준비) 참고 (build deps + rbenv) |
| Rails | 8.1+ | `gem install rails` |

확인:
```bash
ruby -v       # 3.2 이상
rails -v      # Rails 8.1 이상
bundle -v     # 2.4 이상
```

> 🪟 **Windows + WSL2 사용자**: 위 명령은 모두 *Ubuntu 셸 안에서* 실행합니다 (Windows PowerShell 아님). VS Code 확장 *"WSL"*이 설치돼있으면 `Ctrl+Shift+P → WSL: New Window`로 자동 진입.

---

## 1. 5분 시작 — 새 Rails 앱 (가장 빠름)

복붙 7단계. SQLite 기본이라 DB 셋업 없이 바로 시작 가능합니다.

```bash
# 1) Rails 8.1 새 앱 생성 (~30초)
rails new my-character --database=sqlite3 --skip-test --skip-jbuilder
cd my-character

# 2) fast-mcp gem 설치
bundle add fast-mcp

# 3) MCP 골격 자동 생성 (ApplicationTool, sample_tool, initializer)
bin/rails generate fast_mcp:install

# 4) 기본 sample_tool 제거 (혼란 방지)
rm app/tools/sample_tool.rb

# 5) 이 레포의 도구 + 게이트 + initializer 복사
PMCP_DIR="$HOME/personal-mcp-character/personal-mcp-rails"
cp -r "$PMCP_DIR/app/tools/"* app/tools/
cp "$PMCP_DIR/config/initializers/fast_mcp.rb" config/initializers/

# 6) DB 생성 (SQLite — 즉시)
bin/rails db:create

# 7) 서버 실행
bin/rails server
```

**Windows PowerShell**은 5번만 다릅니다:
```powershell
$PMCP_DIR = "$env:USERPROFILE\personal-mcp-character\personal-mcp-rails"
Copy-Item "$PMCP_DIR\app\tools\*" -Destination app\tools -Recurse -Force
Copy-Item "$PMCP_DIR\config\initializers\fast_mcp.rb" -Destination config\initializers -Force
```

부트 로그에 다음이 보이면 성공:
```
* Listening on http://127.0.0.1:3000
```

---

## 2. 5분 시작 — 기존 Rails 앱에 추가

이미 Rails 앱이 돌고 있다면 위 1·4·5·7번만 그 앱 안에서 실행하면 됩니다.

```bash
cd ~/your-rails-app
bundle add fast-mcp
bin/rails generate fast_mcp:install
rm app/tools/sample_tool.rb

PMCP_DIR="$HOME/personal-mcp-character/personal-mcp-rails"
cp -r "$PMCP_DIR/app/tools/"* app/tools/
cp "$PMCP_DIR/config/initializers/fast_mcp.rb" config/initializers/

bin/rails restart   # 또는 bin/dev
```

---

## 3. 동작 확인

> ⚠️ fast-mcp의 HTTP 전송 모델은 **POST = ACK만** 반환하고, 실제 응답은 **SSE 채널로 broadcast** 됩니다.
> `curl POST` 결과는 빈 응답이라 *"안 됐나?"* 보일 수 있어요. **응답은 Rails 로그(`log/development.log`)에서 확인**합니다.

**다른 터미널 1 — 로그 모니터:**
```bash
cd my-character
tail -f log/development.log | grep "Sending result"
```

**다른 터미널 2 — 요청 보내기:**
```bash
# (1) 도구 목록 요청
curl -X POST http://localhost:3000/mcp/messages \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'

# (2) hello 도구 호출
curl -X POST http://localhost:3000/mcp/messages \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"HelloTool","arguments":{}}}'
```

**터미널 1(로그 모니터)에 다음이 보이면 성공:**
```
Sending result: {jsonrpc: "2.0", id: 1, result: {tools: [{name: "HelloTool", ...}, ...]}}
Sending result: {jsonrpc: "2.0", id: 2, result: {content: [{type: "text", text: "안녕! 이게 너의 첫 MCP 캐릭터야."}], ...}}
```

> 도구 이름은 클래스명 그대로 (`HelloTool`, `EchoTool`, `WriteDemoTool`, `DangerDemoTool`).

**Windows PowerShell**:
```powershell
Invoke-RestMethod -Uri http://localhost:3000/mcp/messages -Method POST -ContentType "application/json" -Body '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
Get-Content log\development.log -Wait | Select-String "Sending result"
```

---

## 4. Claude Desktop 등록

Claude Desktop이 SSE 처리를 자동으로 해줍니다. 위 디버그 명령은 *서버 살아있는지 확인용*이고, 실전은 Claude로 붙입니다.

설정 파일 위치:

| OS | 경로 |
|---|---|
| **macOS** | `~/Library/Application Support/Claude/claude_desktop_config.json` |
| **Windows** | `%APPDATA%\Claude\claude_desktop_config.json` |
| **Linux** | `~/.config/Claude/claude_desktop_config.json` |

`mcpServers` 키에 추가:
```json
{
  "mcpServers": {
    "my-character": {
      "url": "http://localhost:3000/mcp/sse"
    }
  }
}
```

Claude Desktop 완전 종료 → 재시작 → 입력란에 *"HelloTool 호출해줘"* 테스트.

> ⚠️ 외부 노출은 권장하지 않습니다. 꼭 필요하면 Tailscale 사설망 + auth_token 필수.

---

## 5. 파일 구조

이 레포가 제공하는 것 (4개 도구 + 게이트 + initializer):

```
personal-mcp-rails/
├── app/tools/
│   ├── concerns/
│   │   └── permission_gate.rb            ← read/write/danger 분기
│   ├── hello_tool.rb                     ← 첫 호출 확인
│   ├── echo_tool.rb                      ← read 게이트 데모
│   ├── write_demo_tool.rb                ← write 게이트 데모
│   └── danger_demo_tool.rb               ← danger 게이트 데모
├── config/initializers/fast_mcp.rb       ← ApplicationTool.descendants 자동 등록
├── Gemfile.example
└── README.md
```

`ApplicationTool` 베이스 클래스는 `bin/rails generate fast_mcp:install`이 만들어줍니다.

---

## 6. 본인 도구 추가하는 법

`app/tools/my_tool.rb` 새 파일 한 개:

```ruby
class MyTool < ApplicationTool
  description "이 도구가 무엇을 하는지 — Claude가 이걸 보고 판단합니다."

  arguments do
    required(:query).filled(:string).description("검색어")
  end

  def call(query:)
    PermissionGate.check!(:read, action: "my_tool: #{query}")
    Note.where("body ILIKE ?", "%#{query}%").limit(5).pluck(:body).join("\n")
  end
end
```

자동 등록됩니다 (`ApplicationTool.descendants`). 서버 재시작만 하면 끝.

위험도 분류:
- `:read` — 조회만, 자동 통과
- `:write` — 쓰기/추가, 5분 윈도우 자동 승인
- `:danger` — 삭제 / 메일 발송 / 결재 / 송금, 매번 사용자 확인

---

## 7. 자주 쓰는 명령어 모음

```bash
bundle install                                                    # 의존성 설치
bin/rails server                                                  # 서버 실행
bin/rails server -p 3001                                          # 포트 변경
bin/rails db:create db:migrate db:seed                            # DB 초기화
bin/rails runner 'puts ApplicationTool.descendants.map(&:name)'   # 등록된 도구 확인
tail -f log/development.log                                       # 로그 모니터
```

---

## 8. 옵션 — 각자 환경에 맞게 추가

골격에는 의도적으로 빠져있습니다.

### 시크릿 관리 (OS별)

**macOS — Keychain:**
```ruby
def keychain(name)
  `security find-generic-password -s #{name} -w`.strip
end
NOTION_API_KEY = keychain("notion-api")
```

**크로스플랫폼 — Rails credentials (권장):**
```bash
EDITOR="code --wait" bin/rails credentials:edit
# YAML에 추가:  notion_api_key: secret_xxx
```
```ruby
NOTION_API_KEY = Rails.application.credentials.notion_api_key
```
> `config/master.key` 백업 필수.

### 옵시디언 vault 어댑터
```ruby
# app/tools/obsidian_search_tool.rb
class ObsidianSearchTool < ApplicationTool
  description "옵시디언 vault에서 메모 검색"
  arguments { required(:query).filled(:string) }

  def call(query:)
    PermissionGate.check!(:read, action: "obsidian: #{query}")
    vault = Pathname.new(ENV["OBSIDIAN_VAULT"] || File.expand_path("~/obsidian-vault"))
    Dir.glob(vault.join("**/*.md")).filter_map { |f|
      content = File.read(f, mode: "r:utf-8", invalid: :replace)
      next unless content.downcase.include?(query.downcase)
      "## #{Pathname.new(f).relative_path_from(vault)}\n#{content[0, 500]}"
    }.first(5).join("\n\n---\n\n")
  end
end
```

### HITL 채널 교체 (`app/tools/concerns/permission_gate.rb`의 `ask_user`)
- macOS: `system %Q[osascript -e 'display dialog "..." buttons {"거부","승인"}']`
- Windows: `system %Q[powershell -Command "[System.Windows.Forms.MessageBox]::Show('...')"]`
- 크로스플랫폼: Telegram bot / Slack webhook / ActionCable PWA

---

## 9. 트러블슈팅

| 증상 | 원인 / 해결 |
|---|---|
| `bundle install` 실패 (Windows 네이티브) | WSL2로 전환. nokogiri/puma 같은 native gem 빌드가 Windows에서 까다로움 |
| `Address already in use` | 다른 프로세스가 3000번 사용 중. `bin/rails server -p 3001` 또는 `lsof -ti:3000 \| xargs kill` |
| `curl` 응답이 비어있음 | **정상**. fast-mcp는 SSE로 응답을 broadcast함. `tail -f log/development.log \| grep "Sending result"`로 확인 |
| `tools/list`가 빈 배열 | `app/tools/`에 `application_tool.rb`가 있는지 + 도구 클래스가 `ApplicationTool` 상속하는지 확인 |
| 한글 출력 깨짐 | `LANG=ko_KR.UTF-8 bin/rails server` |
| Rails credentials 키 손실 | `config/master.key` 백업 필수 (없으면 복호화 불가) |

---

## 자매 프로젝트

- 더 가벼운 Python 버전: [`../personal-mcp-fastmcp/`](../personal-mcp-fastmcp/) — 5분 빠른 실험용
- 블로그: [MCP는 내 전용 캐릭터다](https://seunghan.xyz/posts/mcp-personal-character-operation-not-delegation/)

---

## 검증 환경

이 README는 다음 조합에서 실측 검증되었습니다:
- Rails 8.1.3 + Ruby 3.4 (macOS arm64)
- fast-mcp 1.6.0
- SQLite (Rails 8 기본)
- Puma 8.0.1
