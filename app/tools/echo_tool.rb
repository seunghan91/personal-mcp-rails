# 조회 액션 예시 — 게이트가 자동 통과시킵니다.

class EchoTool < ApplicationTool
  description "입력 텍스트를 그대로 돌려줍니다. read 게이트 통과 데모."

  arguments do
    required(:text).filled(:string)
  end

  def call(text:)
    PermissionGate.check!(:read, action: "echo: #{text[0, 30]}")
    text
  end
end
