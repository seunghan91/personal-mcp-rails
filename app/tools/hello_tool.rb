# 첫 호출 확인용 도구
# Claude한테 "HelloTool 호출해줘" 하면 동작합니다.
#
# ApplicationTool은 `bin/rails generate fast_mcp:install` 시 자동 생성됩니다.
#   class ApplicationTool < ActionTool::Base; end

class HelloTool < ApplicationTool
  description "첫 호출 확인용 인사. 이 도구가 호출되면 MCP 서버가 정상 동작 중입니다."

  arguments do
    optional(:name).filled(:string).description("인사할 사람 이름 (선택)")
  end

  def call(name: "")
    if name.present?
      "안녕 #{name}! 이게 너의 첫 MCP 캐릭터야."
    else
      "안녕! 이게 너의 첫 MCP 캐릭터야."
    end
  end
end
