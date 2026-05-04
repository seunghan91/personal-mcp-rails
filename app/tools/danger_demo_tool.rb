# 위험 액션 예시 — 매번 사용자 확인
# 삭제·메일 발송·결재·송금 같이 돌이킬 수 없는 작업.

class DangerDemoTool < ApplicationTool
  description "위험 액션 데모. danger 게이트는 매 호출마다 사용자 확인을 요구합니다."

  arguments do
    required(:target).filled(:string).description("대상 (예: 파일경로, 이메일 주소 등)")
  end

  def call(target:)
    PermissionGate.check!(:danger, action: "danger_demo on #{target}")
    # 실전: AdminMailer.notify(to: target).deliver_now
    "위험 액션 실행됨(데모): #{target}"
  end
end
