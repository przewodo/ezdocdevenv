'use strict'
// Local Docker only: disables WabaService without touching the API source code.
//
// Loaded with `node --require /usr/src/app/no-waba.cjs dist/src/main.js` (see docker-compose.yaml).
// When WABA_DISABLED=1, any require of the compiled modules/waba/waba.service.js receives a
// no-op stub instead of the real provider:
//   - no @Cron decorators => no scheduled WABA jobs (incoming fallback, audiencia/virtual
//     notifications, escalation, retry, pending resend, check-in report);
//   - WabaController endpoints answer { disabled: true };
//   - DiligenciaService keeps resolving its WabaService dependency (same stub token).
// Unset WABA_DISABLED (or set it to anything other than 1) to load the real service.
if (process.env.WABA_DISABLED === '1') {
  const Module = require('module')
  const path = require('path')

  const wabaSuffix = path.join('modules', 'waba', 'waba.service.js')

  class DisabledWabaService {
    constructor() {
      this.disabled = true
    }
    handleWebhook() {
      return Promise.resolve({ disabled: true })
    }
    sendCheckIn() {
      return Promise.resolve({ disabled: true })
    }
    sendCheckInCorrespondente() {
      return Promise.resolve({ disabled: true })
    }
  }

  const originalLoad = Module._load
  Module._load = function (request, parent, isMain) {
    let resolved = null
    try {
      resolved = Module._resolveFilename(request, parent, isMain)
    } catch (_) {
      resolved = null
    }
    if (resolved && resolved.endsWith(wabaSuffix)) {
      return { __esModule: true, WabaService: DisabledWabaService }
    }
    return originalLoad.apply(this, arguments)
  }
}
