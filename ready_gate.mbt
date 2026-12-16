///|
/// Declarative `ReadyGate` helper for `example-ui-playground` specimens.

///|
#derive(Eq, Debug)
pub(all) enum ReadyGatePhase {
  Pending
  Ready
  TimedOut
}

///|
pub struct ReadyGateHandle {
  priv mut phase : ReadyGatePhase
  priv timeout_ms : Double
  priv mut started_ms : Double
  priv mut has_started : Bool
  priv mut on_reveal : ((ReadyGatePhase) -> Unit)?
}

///|
pub fn ReadyGateHandle::new(timeout_ms~ : Double = 1000.0) -> ReadyGateHandle {
  {
    phase: Pending,
    timeout_ms: if timeout_ms < 0.0 {
      0.0
    } else {
      timeout_ms
    },
    started_ms: 0.0,
    has_started: false,
    on_reveal: None,
  }
}

///|
pub fn ReadyGateHandle::phase(self : ReadyGateHandle) -> ReadyGatePhase {
  self.phase
}

///|
pub fn ReadyGateHandle::is_holding(self : ReadyGateHandle) -> Bool {
  self.phase == Pending
}

///|
pub fn ReadyGateHandle::timeout_ms(self : ReadyGateHandle) -> Double {
  self.timeout_ms
}

///|
pub fn ReadyGateHandle::mark_ready(self : ReadyGateHandle) -> Bool {
  if self.phase != Pending {
    return false
  }
  self.phase = Ready
  match self.on_reveal {
    Some(cb) => cb(Ready)
    None => ()
  }
  true
}

///|
pub fn ReadyGateHandle::tick(self : ReadyGateHandle, now_ms : Double) -> Bool {
  if self.phase != Pending {
    return false
  }
  if !self.has_started {
    self.has_started = true
    self.started_ms = now_ms
  }
  if now_ms - self.started_ms >= self.timeout_ms {
    self.phase = TimedOut
    match self.on_reveal {
      Some(cb) => cb(TimedOut)
      None => ()
    }
    return true
  }
  false
}

///|
pub fn[Msg] ui_ready_gate(
  ready : () -> Bool,
  child : () -> @view.ViewNode[Msg, @view.NoEnv],
  fallback~ : (() -> @view.ViewNode[Msg, @view.NoEnv])? = None,
  timeout_ms~ : Double = 1000.0,
  handle~ : ReadyGateHandle? = None,
  on_timeout~ : (() -> Unit)? = None,
  class~ : String = "",
  tag~ : String = "ready_gate",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  let eff_timeout = if timeout_ms < 0.0 { 0.0 } else { timeout_ms }
  let gate = match handle {
    Some(h) => h
    None => ReadyGateHandle::new(timeout_ms=eff_timeout)
  }
  let phase_sig = @view.Signal::new(gate.phase)
  gate.on_reveal = Some(fn(p) {
    ignore(phase_sig.set(p))
    if p == TimedOut {
      match on_timeout {
        Some(cb) => cb()
        None => ()
      }
    }
  })
  @components.reactive_dyn(
    fn() {
      let ph = phase_sig.get()
      let is_ready = ready() || ph != Pending
      let body = if ph == TimedOut {
        match fallback {
          Some(fb) => fb()
          None => child()
        }
      } else {
        child()
      }
      let mut b : @view.ViewBuilder[Msg, @view.NoEnv] = @view.ViewBuilder::make(
          @view.NativeKind::VStack.tag(),
        )
        .prop_str("readyGateTimeoutMs", eff_timeout.to_string())
        .prop_str("readyGateReady", if is_ready { "1" } else { "0" })
      if class != "" {
        b = b.prop_str("class", class)
      }
      b.children([body])
    },
    key="gate:" + tag,
  )
}
