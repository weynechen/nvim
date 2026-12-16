-- npm install -g @mermaid-js/mermaid-cli
-- 自适应: 按终端窗口大小动态计算 mermaid 图表渲染尺寸上限
-- snacks.image 的 max_width/max_height 是渲染盒的硬上限(单元格数):
--   固定值在窄/宽、矮/高的终端上都不合适, 这里让它们跟随终端尺寸变化。
-- 原理: snacks 先以 "终端尺寸(与窗口取小)" 作为渲染盒, 再用 max_* 做上限裁剪,
--       最后按图片原始宽高比缩放(只缩小不放大)。因此按终端比例取值即可自适应。
return function()
  return {
    -- 宽度: 终端列数的 60%, 限制在 [80, 160] 之间 (避免过宽/过窄)
    max_width = math.min(160, math.max(80, math.floor(vim.o.columns * 0.6))),
    -- 高度: 终端行数的 50%, 至少 30 行
    max_height = math.max(30, math.floor(vim.o.lines * 0.5)),
  }
end
