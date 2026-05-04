# Personal MCP Character — fast-mcp Rails 설정
#
# `bin/rails generate fast_mcp:install` 실행 후 이 파일이 자동 생성됩니다.
# 이 레포의 버전은 그것을 살짝 다듬은 것:
#   · path_prefix: '/mcp' (기본 동일)
#   · 자동 등록: ApplicationTool.descendants 모두

require "fast_mcp"

FastMcp.mount_in_rails(
  Rails.application,
  name: Rails.application.class.module_parent_name.underscore.dasherize,
  version: "0.1.0",
  path_prefix: "/mcp",
  messages_route: "messages",
  sse_route: "sse",
  # 외부 노출 시 주석 해제:
  # authenticate: true,
  # auth_token: ENV["MCP_AUTH_TOKEN"],
  # allowed_origins: ["localhost", "127.0.0.1"],
  localhost_only: true,
) do |server|
  Rails.application.config.after_initialize do
    # 모든 ApplicationTool 후손을 자동 등록
    server.register_tools(*ApplicationTool.descendants)
  end
end
