// Livebook kino client for Apache ECharts.
//
// The Elixir side sends a raw ECharts option. This module loads the vendored
// bundle, renders the option and keeps the chart responsive on resize.
//
// The asset is public, so never put secrets in the option map.

export async function init(ctx, data) {
  await ctx.importJS("echarts.min.js")

  const root = ctx.root
  disposePrevious(root)

  root.replaceChildren()
  root.style.width = "100%"
  root.style.height = `${data.height || 420}px`
  root.style.minHeight = "120px"
  root.style.background = "transparent"

  try {
    for (const [name, geoJson] of Object.entries(data.maps || {})) {
      window.echarts.registerMap(name, geoJson)
    }

    const chart = window.echarts.init(root, data.theme || null, {
      renderer: data.renderer || "canvas"
    })

    chart.setOption(data.option, {notMerge: true})

    const observer = new ResizeObserver(() => chart.resize())
    observer.observe(root)
    root.__kinoECharts = {chart, observer}
  } catch (error) {
    console.error("KinoECharts failed to render", error)
    const message = document.createElement("pre")
    message.style.color = "#f87171"
    message.style.whiteSpace = "pre-wrap"
    message.style.fontSize = "12px"
    message.textContent = `ECharts error: ${error.message || error}`
    root.replaceChildren(message)
  }
}

function disposePrevious(root) {
  const previous = root.__kinoECharts
  if (!previous) return

  previous.observer.disconnect()
  previous.chart.dispose()
  delete root.__kinoECharts
}
