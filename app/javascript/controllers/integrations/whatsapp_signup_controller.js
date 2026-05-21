import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    appId: String,
    signupConfigId: String,
    tenantId: String,
    createUrl: String,
    sdkReady: { type: Boolean, default: false }
  }
  static targets = ["error", "connectBtn"]

  connect() {
    this._boundHandleMessage = this._handleMessage.bind(this)
    window.addEventListener("message", this._boundHandleMessage)
    this._disableConnectBtn()
    this._loadSDK()
  }

  disconnect() {
    window.removeEventListener("message", this._boundHandleMessage)
  }

  launch() {
    if (!this.sdkReadyValue || typeof FB === "undefined") {
      this.showError("El SDK de Facebook no se cargó correctamente. Recargá la página.")
      return
    }

    this.clearError()

    FB.login((response) => {
      const code = response.code || response.authResponse?.code
      if (!code) {
        this.showError("Cancelaste la conexión. Intentá de nuevo cuando estés listo.")
        return
      }
      this._code = code
      this._maybeSubmit()
    }, {
      config_id: this.signupConfigIdValue,
      response_type: "code",
      override_default_response_type: true,
      extras: {
        setup: {},
        featureType: "whatsapp_business_app_onboarding",
        sessionInfoVersion: 3
      }
    })
  }

  _loadSDK() {
    if (window.FB && window.FB._initialized) {
      this.sdkReadyValue = true
      this._enableConnectBtn()
      return
    }

    if (document.getElementById("facebook-jssdk")) {
      this._waitForSDK()
      return
    }

    window.fbAsyncInit = () => {
      FB.init({ appId: this.appIdValue, version: "v24.0" })
      FB._initialized = true
      this.sdkReadyValue = true
      this._enableConnectBtn()
    }

    const script = document.createElement("script")
    script.id = "facebook-jssdk"
    script.src = "https://connect.facebook.net/en_US/sdk.js"
    script.async = true
    script.defer = true
    script.onerror = () => {
      this.showError("No pudimos cargar el SDK de Facebook. Verificá tu conexión.")
    }
    document.head.appendChild(script)
  }

  _waitForSDK() {
    let attempts = 0
    const poll = setInterval(() => {
      attempts++
      if (window.FB && window.FB._initialized) {
        clearInterval(poll)
        this.sdkReadyValue = true
        this._enableConnectBtn()
      } else if (attempts >= 100) {
        clearInterval(poll)
        this.showError("No pudimos cargar el SDK de Facebook. Recargá la página.")
      }
    }, 100)
  }

  _disableConnectBtn() {
    if (this.hasConnectBtnTarget) {
      this.connectBtnTarget.disabled = true
    }
  }

  _enableConnectBtn() {
    if (this.hasConnectBtnTarget) {
      this.connectBtnTarget.disabled = false
    }
  }

  _handleMessage(event) {
    if (event.origin !== "https://www.facebook.com") return

    let data
    try {
      data = typeof event.data === "string" ? JSON.parse(event.data) : event.data
    } catch {
      return
    }

    const finishEvents = ["FINISH", "FINISH_WHATSAPP_BUSINESS_APP_ONBOARDING"]
    if (data.type === "WA_EMBEDDED_SIGNUP" && finishEvents.includes(data.event)) {
      const { waba_id, phone_number_id } = data.data
      if (!waba_id || !phone_number_id) {
        this.showError("Datos incompletos del registro. Intentá de nuevo.")
        return
      }
      this._wabaId = waba_id
      this._phoneNumberId = phone_number_id
      this._maybeSubmit()
    }
  }

  _maybeSubmit() {
    if (!this._code || !this._wabaId || !this._phoneNumberId) return
    this._submitConnect(this._wabaId, this._phoneNumberId)
  }

  _submitConnect(wabaId, phoneNumberId) {
    const params = new URLSearchParams()
    params.append("code", this._code)
    params.append("waba_id", wabaId)
    params.append("phone_number_id", phoneNumberId)

    fetch(this.createUrlValue, {
      method: "POST",
      headers: {
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content || ""
      },
      body: params
    })
      .then(response => response.text().then(html => ({ html, ok: response.ok })))
      .then(({ html, ok }) => {
        Turbo.renderStreamMessage(html)
        if (!ok) this.showError("No pudimos conectar con Meta. Intentá de nuevo.")
      })
      .catch(() => {
        this.showError("No pudimos conectar con Meta. Intentá de nuevo.")
      })
  }

  showError(message) {
    if (this.hasErrorTarget) {
      this.errorTarget.textContent = message
      this.errorTarget.classList.add("admin-tenant-show__channel-error--visible")
    }
  }

  clearError() {
    if (this.hasErrorTarget) {
      this.errorTarget.textContent = ""
      this.errorTarget.classList.remove("admin-tenant-show__channel-error--visible")
    }
  }
}