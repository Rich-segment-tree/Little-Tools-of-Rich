/** @type {import('@commitlint/types').UserConfig} */
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',     // 新功能
        'fix',      // Bug 修复
        'docs',     // 文档更新
        'style',    // 代码格式调整（不影响功能）
        'refactor', // 重构（非新增功能、非修复Bug）
        'perf',     // 性能优化
        'test',     // 测试相关
        'chore',    // 构建过程、辅助工具、依赖更新等
        'ci',       // CI/CD 配置变更
        'build',    // 影响构建系统或外部依赖
        'revert',   // 回滚提交
      ],
    ],
    'subject-case': [2, 'always', 'lower-case'],
    'subject-empty': [2, 'never'],
    'subject-full-stop': [2, 'never', '.'],
    'header-max-length': [2, 'always', 72],
    'body-leading-blank': [1, 'always'],
    'footer-leading-blank': [1, 'always'],
  },
  prompt: {
    messages: {
      type: "请选择提交类型:",
      scope: "请输入影响范围 (可选):",
      subject: "请输入简短描述 (必填, 小写, 不超过 50 字符):",
      body: "请输入详细描述 (可选, 使用 '|' 换行):",
      breaking: "是否包含破坏性变更?",
      footer: "请输入关闭的 Issue 编号 (可选, 如 'Closes #123'):",
    },
    questions: {
      type: {
        description: "选择提交类型",
        enum: {
          feat: { description: "新功能", title: "Features" },
          fix: { description: "Bug 修复", title: "Bug Fixes" },
          docs: { description: "文档更新", title: "Documentation" },
          style: { description: "代码格式调整", title: "Styles" },
          refactor: { description: "代码重构", title: "Refactoring" },
          perf: { description: "性能优化", title: "Performance" },
          test: { description: "测试相关", title: "Tests" },
          chore: { description: "构建/工具/依赖更新", title: "Chores" },
          ci: { description: "CI/CD 配置", title: "CI/CD" },
          build: { description: "构建系统/外部依赖", title: "Build" },
          revert: { description: "回滚提交", title: "Revert" },
        },
      },
    },
  },
};