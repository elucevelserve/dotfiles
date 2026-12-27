pragma Singleton
import Quickshell
import QtQuick
import Quickshell.Io

Singleton {
  id: root

  property var outputs: []
  property string mode: "extend"
  property bool mirroring: false
  property var outputsRaw: ({})

  property var _cmdQueue: []
  property var _pendingMirror: null

  function refresh() {
    if (readProc.running) {
      return
    }
    readProc.running = true
  }

  function _isBuiltinOutput(name) {
    return /^(eDP|LVDS|DSI)-/i.test(name)
  }

  function primary() {
    for (const name in outputsRaw) {
      if (_isBuiltinOutput(name) && outputsRaw[name]?.logical) {
        return { name: name, output: outputsRaw[name] }
      }
    }
    let best = null
    let bestKey = null
    let bestScore = Infinity
    for (const name in outputsRaw) {
      const o = outputsRaw[name]
      if (!o.logical) {
        continue
      }
      const score = o.logical.x + o.logical.y
      if (score < bestScore) {
        bestScore = score
        best = o
        bestKey = name
      }
    }
    return best ? { name: bestKey, output: best } : null
  }

  function _outputWidth(output) {
    if (output?.logical?.width) return output.logical.width
    const modes = output?.modes
    if (Array.isArray(modes) && modes.length > 0) {
      const idx = output.current_mode ?? 0
      const m = modes[idx] || modes[0]
      if (m?.width) return m.width
    }
    return 1920
  }

  function deriveMode() {
    if (mirroring) {
      mode = "mirror"
      return
    }
    const prim = primary()
    if (!prim || !prim.output.logical) {
      mode = "extend"
      return
    }
    const nonPrimary = []
    for (const name in outputsRaw) {
      if (name !== prim.name) {
        nonPrimary.push(outputsRaw[name])
      }
    }
    if (nonPrimary.length === 0) {
      mode = "extend"
      return
    }
    if (nonPrimary.every(o => !o.logical)) {
      mode = "single"
      return
    }
    mode = "extend"
  }

  function secondaryForMirror() {
    const prim = primary()
    if (!prim) {
      return null
    }
    for (const name in outputsRaw) {
      if (name !== prim.name) {
        return name
      }
    }
    return null
  }

  function _enqueueCommands(cmds) {
    _cmdQueue = _cmdQueue.concat(cmds)
    _drainQueue()
  }

  function _drainQueue() {
    if (applyProc.running) return
    if (_cmdQueue.length === 0) {
      if (_pendingMirror) {
        const target = _pendingMirror
        _pendingMirror = null
        _startMirror(target.secondary, target.primary)
      }
      root.refresh()
      return
    }
    const next = _cmdQueue[0]
    _cmdQueue = _cmdQueue.slice(1)
    applyProc.command = next
    applyProc.running = true
  }

  function _startMirror(secondary, primaryName) {
    wlMirrorProc.command = ["wl-mirror", "--fullscreen-output", secondary, primaryName]
    wlMirrorProc.running = true
    mirroring = true
    mode = "mirror"
  }

  function setMode(targetMode) {
    _pendingMirror = null
    if (targetMode === "mirror") {
      const prim = primary()
      const secondary = secondaryForMirror()
      if (!prim || !secondary) {
        return
      }
      if (!outputsRaw[secondary] || !outputsRaw[secondary].logical) {
        _pendingMirror = { secondary: secondary, primary: prim.name }
        _enqueueCommands([["niri", "msg", "output", secondary, "on"]])
      } else {
        _startMirror(secondary, prim.name)
      }
      return
    }

    if (wlMirrorProc.running) {
      wlMirrorProc.running = false
    }
    mirroring = false

    const prim = primary()
    if (!prim) {
      return
    }
    const cmds = []
    let nextX = prim.output.logical.x + _outputWidth(prim.output)
    const names = Object.keys(outputsRaw).sort()
    for (const name of names) {
      if (name === prim.name) {
        continue
      }
      if (targetMode === "single") {
        cmds.push(["niri", "msg", "output", name, "off"])
      } else if (targetMode === "extend") {
        cmds.push(["niri", "msg", "output", name, "on"])
        cmds.push(["niri", "msg", "output", name, "position", "set", String(nextX), String(prim.output.logical.y)])
        nextX += _outputWidth(outputsRaw[name])
      }
    }
    _enqueueCommands(cmds)
  }

  Component.onCompleted: refresh()

  Connections {
    target: Quickshell
    function onScreensChanged() {
      root.refresh()
    }
  }

  Process {
    id: readProc
    command: ["niri", "msg", "-j", "outputs"]

    stdout: StdioCollector {
      id: readStdout
    }

    onExited: {
      const raw = readStdout.text.trim()
      if (!raw) {
        return
      }
      try {
        const data = JSON.parse(raw)
        if (data && typeof data === "object") {
          root.outputsRaw = data
          const arr = []
          const prim = root.primary()
          for (const name in data) {
            arr.push({
              name: name,
              make: data[name].make || "",
              model: data[name].model || "",
              logical: data[name].logical || null,
              is_primary: prim ? name === prim.name : false
            })
          }
          arr.sort((a, b) => a.name.localeCompare(b.name))
          root.outputs = arr
          root.deriveMode()
        }
      } catch (_) {}
    }
  }

  Process {
    id: applyProc
    onExited: root._drainQueue()
  }

  Process {
    id: wlMirrorProc

    onExited: {
      root.mirroring = false
      root.deriveMode()
      root.refresh()
    }
  }
}
