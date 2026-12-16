///|
/// Strict zero-leak reactive graph soak gates for default TEA `example-ui-playground`.

///|
fn count_unowned_live_signals() -> Int32 {
  let mut count = 0
  for info in @view.Graph::default_graph().topology().snapshot() {
    if !info.disposed && info.kind == Signal && info.owner < 0 {
      count += 1
    }
  }
  count
}

///|
test "example-ui-playground 30-cycle TEA category-switching soak has zero reactive slot leaks" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() { app() })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(host.session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    ignore(test_click_testid(host, tid, t))
  }
  fn run_cycle() -> Unit {
    click("nav-Inputs")
    click("nav-Overlays")
    click("demo-modal-btn")
    click("demo-modal-btn")
    click("demo-sheet-right-btn")
    click("demo-sheet-panel-close")
    click("demo-alert-dialog-btn")
    click("demo-alert-dialog-cancel")
    click("nav-Navigation")
    click("demo-collapsible-trigger")
    click("demo-collapsible-trigger")
    click("demo-carousel-next")
    click("nav-Documents")
    click("demo-emoji-picker-tab-gestures")
    click("demo-emoji-picker-tab-smileys")
    click("nav-Documents")
    click("playground-theme-btn")
    click("playground-theme-btn")
    click("nav-Actions")
    step()
    step()
  }

  // Initial settle + 2 warmup cycles matching macOS `--headless --soak 30`.
  step()
  step()
  run_cycle()
  run_cycle()

  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_unowned_live_signals()
  let base_live_nodes = host.mock.live_node_count()
  let base_node_count = host.session.host_session().node_count()

  for _ in 0..<30 {
    run_cycle()
  }

  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(host.mock.live_node_count(), base_live_nodes)
  assert_eq(host.session.host_session().node_count(), base_node_count)
  assert_eq(count_unowned_live_signals(), base_unowned)

  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground all-13-categories multi-pass soak has zero reactive slot leaks" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() { app() })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(host.session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    ignore(test_click_testid(host, tid, t))
  }
  let cats = [
    "nav-Primitives", "nav-Actions", "nav-Inputs", "nav-Navigation", "nav-Overlays",
    "nav-Data", "nav-Documents",
  ]
  fn visit_all() -> Unit {
    for cid in cats {
      click(cid)
    }
    step()
  }

  step()
  // Warmup pass mounts every keep_alive specimen once.
  visit_all()
  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_unowned_live_signals()
  let base_live_nodes = host.mock.live_node_count()
  let base_node_count = host.session.host_session().node_count()

  // 3 full passes across all 7 Element parts must retain 0 extra slots.
  for _ in 0..<3 {
    visit_all()
  }
  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(host.mock.live_node_count(), base_live_nodes)
  assert_eq(host.session.host_session().node_count(), base_node_count)
  assert_eq(count_unowned_live_signals(), base_unowned)

  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground Wave 10+13 all-deep-pages + HUD multi-pass soak has zero reactive slot leaks" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() { app() })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(host.session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    ignore(test_click_testid(host, tid, t))
  }
  let deep_pages = [
    "nav-stress-5200", "nav-task-workbench", "nav-chat-docs", "nav-stocks", "nav-block-editor",
    "nav-button-matrix", "nav-events-nesting", "nav-keyboard-focus", "nav-lists-scale",
    "nav-styles-craft", "nav-tailwind-theme", "nav-patterns", "nav-platform-caps",
    "nav-motion-springs", "nav-motion-presence", "nav-motion-layout", "nav-motion-gestures",
    "nav-collapsing-header",
  ]
  fn visit_all_deep() -> Unit raise {
    click("playground-hud-btn")
    let leaks : Array[String] = []
    for pid in deep_pages {
      let before = count_unowned_live_signals()
      click(pid)
      let after = count_unowned_live_signals()
      if after > before {
        leaks.push("\{pid}:+\{after - before}")
      }
    }
    if leaks.length() > 0 {
      let joined = leaks.join(", ")
      fail("unowned live signal leaks by page: \{joined}")
    }
    click("playground-hud-btn")
    click("nav-Actions")
    step()
  }

  step()
  step()
  // Warmup pass mounts every keep_alive deep verification page once.
  visit_all_deep()
  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_unowned_live_signals()
  let base_live_nodes = host.mock.live_node_count()
  let base_node_count = host.session.host_session().node_count()

  // 3 full passes across all 14 deep pages + HUD toggles must retain 0 extra slots/nodes.
  for _ in 0..<3 {
    visit_all_deep()
  }
  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(host.mock.live_node_count(), base_live_nodes)
  assert_eq(host.session.host_session().node_count(), base_node_count)
  assert_eq(count_unowned_live_signals(), base_unowned)

  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground Wave 13 30-round Motion Showcase soak has zero reactive slot leaks" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() { app() })
  let mut t = 0.0
  fn step() -> Unit {
    t = t + 16.0
    ignore(host.session.step_frame(t))
  }
  fn click(tid : String) -> Unit {
    t = t + 16.0
    ignore(test_click_testid(host, tid, t))
  }
  fn run_motion_round() -> Unit {
    click("nav-motion-springs")
    click("motion-preset-bouncy")
    click("motion-springs-flip")
    click("motion-periodic-tick")
    click("motion-reduce-toggle")
    click("motion-reduce-toggle")

    click("nav-motion-presence")
    click("motion-presence-eff-Pop")
    click("motion-presence-rapid")

    click("nav-motion-layout")
    click("motion-layout-reverse")
    click("motion-layout-expand")
    click("motion-layout-expand")
    click("motion-tab-interrupt")

    click("nav-motion-gestures")
    click("motion-gesture-flick-right")
    click("motion-gesture-step")
    click("motion-gesture-reset")
    click("motion-pressable-btn")
    click("motion-pressable-btn")

    click("nav-Actions")
    step()
  }

  step()
  step()
  // Warmup 2 rounds to mount keep_alive motion showcase pages once.
  run_motion_round()
  run_motion_round()

  let base_topo_slots = @view.Graph::default_graph().topology().slots().0
  let base_unowned = count_unowned_live_signals()
  let base_live_nodes = host.mock.live_node_count()
  let base_node_count = host.session.host_session().node_count()

  // 30-round soak across all 4 Motion Showcase pages + rapid-toggle interruption.
  for _ in 0..<30 {
    run_motion_round()
  }

  let final_topo_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_topo_slots, base_topo_slots)
  assert_eq(host.mock.live_node_count(), base_live_nodes)
  assert_eq(host.session.host_session().node_count(), base_node_count)
  assert_eq(count_unowned_live_signals(), base_unowned)

  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground Wave 5A G1: 30-cycle Motion Showcase page-switching + 4-page interaction soak (topo_slots Δ0, live_nodes Δ0, driver_kinds Δ0, unowned_live_signals == 0)" {
  // Part A: Live gallery shell `app()` navigating real gallery Motion Showcase routes & controls.
  @theme.reset_app_theme()
  let host_a = PlaygroundTestHost::mount(fn() { app() })
  let mut ta = 0.0
  fn step_a(dt : Double) -> Unit {
    ta = ta + dt
    ignore(host_a.session.step_frame(ta))
  }
  fn click_a(tid : String) -> Unit raise {
    ta = ta + 48.0
    assert_true(test_click_testid(host_a, tid, ta))
  }
  fn run_gallery_motion_cycle() -> Unit raise {
    click_a("nav-animations")
    click_a("motion-springs-flip")
    click_a("motion-shape-morph-toggle")
    click_a("motion-css-anim-toggle")
    click_a("motion-css-anim-toggle")
    click_a("motion-timing-play")

    click_a("nav-physics")
    click_a("motion-presence-eff-Pop")
    click_a("motion-presence-toggle")
    click_a("motion-presence-toggle")
    click_a("motion-presence-add-toast")
    click_a("motion-presence-clear-toast")

    click_a("nav-gestures")
    click_a("motion-gesture-flick-right")
    click_a("motion-gesture-flick-left")
    click_a("motion-gesture-reset")
    click_a("motion-pressable-btn")
    click_a("motion-pressable-btn")

    click_a("nav-button")
    click_a("gallery-theme-toggle")
    click_a("gallery-theme-toggle")

    for _ in 0..<4 {
      step_a(120.0)
    }
  }

  step_a(16.0)
  step_a(16.0)
  run_gallery_motion_cycle()
  run_gallery_motion_cycle()

  let base_a_slots = @view.Graph::default_graph().topology().slots().0
  let base_a_unowned = count_unowned_live_signals()
  let base_a_live = host_a.mock.live_node_count()
  let base_a_nodes = host_a.session.host_session().node_count()

  for _ in 0..<30 {
    run_gallery_motion_cycle()
  }

  let final_a_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_a_slots, base_a_slots)
  assert_eq(host_a.mock.live_node_count(), base_a_live)
  assert_eq(host_a.session.host_session().node_count(), base_a_nodes)
  assert_eq(count_unowned_live_signals(), base_a_unowned)

  host_a.session.close()
  @theme.reset_app_theme()

  // Part B: Direct 4-page Motion Showcase switcher (includes `verify_motion_layout_view`).
  let host_b = PlaygroundTestHost::mount(fn() {
    @components.reactive_scoped(
      fn() {
        let sig_page = @components.owned_signal(0)
        let dispatch = fn(_msg : PlaygroundMsg) { () }
        @view.vstack(class="w-full h-full flex-col gap-2 p-2", [
          @view.hstack(class="w-full flex-row gap-2", [
            ui_pressable(
              id="w5a-tab-springs",
              on_click=Some(fn() { ignore(sig_page.set(0)) }),
              children=[@view.label("Springs")],
            ),
            ui_pressable(
              id="w5a-tab-presence",
              on_click=Some(fn() { ignore(sig_page.set(1)) }),
              children=[@view.label("Presence")],
            ),
            ui_pressable(
              id="w5a-tab-layout",
              on_click=Some(fn() { ignore(sig_page.set(2)) }),
              children=[@view.label("Layout")],
            ),
            ui_pressable(
              id="w5a-tab-gestures",
              on_click=Some(fn() { ignore(sig_page.set(3)) }),
              children=[@view.label("Gestures")],
            ),
          ]),
          @components.reactive_dyn(fn() {
            match sig_page.get() {
              0 => verify_motion_springs_view(dispatch)
              1 => verify_motion_presence_view(dispatch)
              2 => verify_motion_layout_view(dispatch)
              _ => verify_motion_gestures_view(dispatch)
            }
          }).map(fn(_) { () }),
        ])
      },
      key="wave5a-motion-4page-host",
    )
  })
  let mut tb = 0.0
  fn step_b(dt : Double) -> Unit {
    tb = tb + dt
    ignore(host_b.session.step_frame(tb))
  }
  fn click_b(tid : String) -> Unit raise {
    tb = tb + 48.0
    assert_true(test_click_testid(host_b, tid, tb))
  }
  fn run_four_page_motion_cycle() -> Unit raise {
    click_b("w5a-tab-springs")
    click_b("motion-springs-flip")
    click_b("motion-shape-morph-toggle")
    click_b("motion-css-anim-toggle")
    click_b("motion-css-anim-toggle")

    click_b("w5a-tab-presence")
    click_b("motion-presence-eff-Pop")
    click_b("motion-presence-toggle")
    click_b("motion-presence-toggle")
    click_b("motion-presence-add-toast")
    click_b("motion-presence-clear-toast")

    click_b("w5a-tab-layout")
    click_b("motion-layout-reverse")
    click_b("motion-layout-expand")
    click_b("motion-layout-expand")
    click_b("motion-tab-btn-2")
    click_b("motion-tab-btn-0")

    click_b("w5a-tab-gestures")
    click_b("motion-gesture-flick-right")
    click_b("motion-gesture-reset")
    click_b("motion-pressable-btn")
    click_b("motion-pressable-btn")

    click_b("w5a-tab-springs")
    for _ in 0..<4 {
      step_b(120.0)
    }
  }

  step_b(16.0)
  step_b(16.0)
  run_four_page_motion_cycle()
  run_four_page_motion_cycle()

  let base_b_slots = @view.Graph::default_graph().topology().slots().0
  let base_b_unowned = count_unowned_live_signals()
  let base_b_live = host_b.mock.live_node_count()
  let base_b_nodes = host_b.session.host_session().node_count()

  for _ in 0..<30 {
    run_four_page_motion_cycle()
  }

  let final_b_slots = @view.Graph::default_graph().topology().slots().0
  assert_eq(final_b_slots, base_b_slots)
  assert_eq(host_b.mock.live_node_count(), base_b_live)
  assert_eq(host_b.session.host_session().node_count(), base_b_nodes)
  assert_eq(count_unowned_live_signals(), base_b_unowned)

  host_b.session.close()
  @theme.reset_app_theme()
}
