# 권한 게이트 — 위임이 아니라 운용
#
# 위험도에 따라 호출을 분기:
#   :read   → 자동 통과
#   :write  → 5분 윈도우 자동 승인
#   :danger → 매번 사용자 확인
#
# ask_user 메서드는 *템플릿*입니다.
# 본인 환경에 맞게 교체하세요 (macOS 알림, Telegram bot, ActionCable, Pushover 등).

module PermissionGate
  WRITE_WINDOW_SEC = 300

  module_function

  def check!(kind, action: "")
    ts = Time.current.strftime("%H:%M:%S")
    case kind
    when :read
      Rails.logger.info "[#{ts}] ✅ READ  #{action}"
      true
    when :write
      if Time.current.to_f < write_window_until
        remaining = (write_window_until - Time.current.to_f).to_i
        Rails.logger.info "[#{ts}] ✅ WRITE #{action} (auto, #{remaining}s 남음)"
        true
      else
        ok = ask_user("WRITE 액션 시작: #{action}\n→ 5분간 자동 승인 시작?")
        self.write_window_until = Time.current.to_f + WRITE_WINDOW_SEC if ok
        ok or raise PermissionDenied, action
      end
    when :danger
      ok = ask_user("⚠️ DANGER: #{action}\n→ 정말 실행?")
      ok or raise PermissionDenied, action
    else
      raise PermissionDenied, "unknown kind: #{kind}"
    end
  end

  def write_window_until
    Thread.current[:mcp_write_window_until] || 0
  end

  def write_window_until=(ts)
    Thread.current[:mcp_write_window_until] = ts
  end

  # ★ 여기를 본인 인증 채널로 교체하세요 ★
  #
  # 데모: Rails 로그에 안내 + 자동 거부.
  # 실전:
  #   · macOS: `system %Q[osascript -e 'display dialog "#{prompt}" buttons {"거부","승인"}']`
  #   · Telegram bot: HTTP API → webhook 응답 대기
  #   · ActionCable: 본인 PWA에 푸시 → 응답 대기
  #   · Pushover: 푸시 알림
  def ask_user(prompt)
    Rails.logger.warn "\n--- HITL GATE ---\n#{prompt}\n[데모: 자동 거부됨, ask_user를 교체하세요]\n"
    false
  end

  class PermissionDenied < StandardError; end
end
