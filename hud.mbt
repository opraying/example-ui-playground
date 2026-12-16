///|
/// Lightweight corner floating performance & reactive HUD for `example-ui-playground`.
/// Reads real `@view.Graph::default_graph().topology().stats()` + `slots()`
/// without interfering with pointer events or layout.

///|
pub(all) struct HudSnapshot {
  topo_slots : Int32
  active_nodes : Int32
  evaluations : Int64
  cache_hits : Int64
  dirtyings : Int64
  cleanings : Int64
  disposals : Int64
  theme_label : String
  dir_label : String
  event_count : Int32
}

///|
pub fn read_hud_snapshot(model : PlaygroundModel) -> HudSnapshot {
  let topo = @view.Graph::default_graph().topology()
  let stats = topo.stats()
  let topo_slots = topo.slots().0
  let loc = app_locale_signal().get()
  let dir_label = if loc.is_rtl() {
    "\{loc.locale()}·RTL"
  } else {
    "\{loc.locale()}·LTR"
  }
  let scheme = if model.dark_mode { "Dark" } else { "Light" }
  let theme_label = "\{model.design_id}/\{scheme}"
  {
    topo_slots,
    active_nodes: stats.active_nodes,
    evaluations: stats.evaluations,
    cache_hits: stats.cache_hits,
    dirtyings: stats.dirtyings,
    cleanings: stats.cleanings,
    disposals: stats.disposals,
    theme_label,
    dir_label,
    event_count: model.sig_events.get().length(),
  }
}

///|
pub fn hud_overlay(
  model : PlaygroundModel,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_show(
    key="hud-overlay-show",
    fn() { model.sig_hud_visible.get() },
    fn() {
      @view.vstack(
        testid="playground-hud",
        class="absolute bottom-3 right-3 z-40 pointer-events-none rounded-(--radius-card) bg-elevated border border-line px-3 py-2 gap-1 shadow-md",
        [
          @view.hstack(
            class="items-center justify-between gap-3 pointer-events-none",
            [
              @view.label(
                "HUD",
                class="text-[10px] font-bold font-mono text-accent pointer-events-none",
              ),
              @view.dyn_label(
                fn() {
                  let s = read_hud_snapshot(model)
                  "\{s.theme_label} · \{s.dir_label}"
                },
                testid="playground-hud-theme",
              )
              |> @view.with_class(
                "text-[10px] font-mono text-muted pointer-events-none",
              ),
            ],
          ),
          @view.dyn_label(
            fn() {
              let s = read_hud_snapshot(model)
              "hits=\{s.cache_hits} dirty=\{s.dirtyings} clean=\{s.cleanings} disp=\{s.disposals}"
            },
            testid="playground-hud-perf",
          )
          |> @view.with_class(
            "text-[10px] font-mono text-label pointer-events-none",
          ),
          @view.dyn_label(
            fn() {
              let s = read_hud_snapshot(model)
              "topo_slots=\{s.topo_slots} live=\{s.active_nodes} evals=\{s.evaluations} ev=\{s.event_count}"
            },
            testid="playground-hud-reactive",
          )
          |> @view.with_class(
            "text-[10px] font-mono text-muted pointer-events-none",
          ),
        ],
      )
    },
  )
}
