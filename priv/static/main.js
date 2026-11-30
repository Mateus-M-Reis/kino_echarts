// Livebook kino client for Apache ECharts.
//
// The Elixir side sends a raw ECharts option. This module loads the vendored
// bundle, renders the option and keeps the chart responsive on resize.
//
// The asset is public, so never put secrets in the option map.

const PLUGINS = {
  wordcloud: "echarts-wordcloud.min.js",
  liquidfill: "echarts-liquidfill.min.js"
}

export async function init(ctx, data) {
  await ctx.importJS("echarts.min.js")

  for (const plugin of data.plugins || []) {
    const file = PLUGINS[plugin]
    if (!file) throw new Error(`unknown KinoECharts plugin: ${plugin}`)
    await ctx.importJS(file)
  }

  if (data.gl) await ctx.importJS("echarts-gl.min.js")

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

    const functions = compileFunctions(data.functions)
    const option = reviveFunctions(data.option, functions)

    const chart = window.echarts.init(root, data.theme || null, {
      renderer: data.renderer || "canvas"
    })

    chart.setOption(option, {notMerge: true})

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

// Compile callback sources sent from Elixir. This is intentionally limited to
// trusted Livebook code: the notebook author already runs arbitrary code.
function compileFunctions(sources) {
  const functions = {}

  for (const [name, source] of Object.entries(sources || {})) {
    if (typeof source !== "string") {
      throw new Error(`function ${name} must be a JavaScript source string`)
    }

    try {
      functions[name] = new Function(`return (${source});`)()
    } catch (error) {
      throw new Error(`invalid function ${name}: ${error.message}`)
    }

    if (typeof functions[name] !== "function") {
      throw new Error(`function ${name} did not evaluate to a function`)
    }
  }

  return functions
}

// Replace {"$function": "name"} markers with the compiled functions.
function reviveFunctions(value, functions) {
  if (Array.isArray(value)) {
    return value.map(item => reviveFunctions(item, functions))
  }

  if (value && typeof value === "object") {
    if (typeof value["$function"] === "string") {
      const name = value["$function"]
      if (!(name in functions)) throw new Error(`unknown function: ${name}`)
      return functions[name]
    }

    const result = {}
    for (const [key, item] of Object.entries(value)) {
      result[key] = reviveFunctions(item, functions)
    }
    return result
  }

  return value
}
