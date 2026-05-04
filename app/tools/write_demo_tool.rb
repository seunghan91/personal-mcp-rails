# 쓰기 액션 예시 — 5분 윈도우 자동 승인
# 첫 호출 시 사용자 확인 → 이후 5분간은 자동 통과

class WriteDemoTool < ApplicationTool
  description "쓰기 액션 데모. write 게이트 통과 패턴."

  arguments do
    required(:message).filled(:string)
  end

  def call(message:)
    PermissionGate.check!(:write, action: "write_demo: #{message[0, 30]}")
    # 실전: Note.create!(body: message)
    "쓰기 완료(데모): #{message}"
  end
end
