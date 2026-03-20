# 前端专项检查清单（SPA / SSR / 桌面壳内嵌 WebView 等）

## 路由与导航
- [ ] path、name、懒加载 chunk、导航守卫、`replace` 与浏览器后退

## 状态与数据流
- [ ] Pinia/Vuex/Redux/Zustand 等模块边界与持久化
- [ ] `watch` / `computed` / selector 的隐式依赖链

## 组件与 UI
- [ ] props 默认值、`emit` 事件名、插槽、透传 attrs、`v-model` / 受控组件
- [ ] 列表/表格：分页、排序字段、服务端筛选与 UI 同步

## 国际化与样式
- [ ] i18n key、占位符数量、复数规则
- [ ] 深度选择器、CSS 变量、主题、响应式断点

## 前端特有的数据层
- [ ] 请求封装：baseURL、拦截器、token 刷新
- [ ] 响应解构：是否假设 `data` 包裹或字段恒存在
- [ ] 竞态：路由/Tab 快速切换时的取消或 stale 处理
- [ ] 上传：MIME、大小限制、重试与进度
