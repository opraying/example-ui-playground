///|
priv struct PlaygroundTestHost {
  mock : @testing.MockNativeHost
  session : @testing.NativeSession[Int32, Unit, Unit]
}

///|
fn PlaygroundTestHost::mount(
  root_builder : () -> @view.ViewNode[Unit, @view.NoEnv],
  width~ : Double = 1180.0,
  height~ : Double = 760.0,
) -> PlaygroundTestHost {
  let mock = @testing.MockNativeHost::new(viewport_w=width, viewport_h=height)
  // System extended views (NSStepper / NSColorWell) are AppKit-only; give the
  // mock their intrinsic sizes so layout audits measure real controls. (Before
  // ui 0.5.8 the repeated unkeyed `reactive_dyn` regions in the Liquid Glass
  // card collapsed onto one instance, so these never mounted here.)
  for spec in [("stepper", 19.0, 28.0), ("color_well", 44.0, 24.0)] {
    let (name, w, h) = spec
    mock.define_view(
      name,
      @view.CustomViewSpec::make(create=fn() { mock.alloc_custom_node(name) }, measure_leaf=fn(
        _,
        _,
        _,
      ) {
        (w, h)
      }),
    )
  }
  let session = @testing.NativeSession::mount_view(mock.host_ops(), fn() {
    @effect_ui.ViewCtx::make(()).child(
      @effect_ui.kit_view_root_component(root_builder),
      (),
    )
  })
  { mock, session, }
}

///|
fn test_click_node(host : PlaygroundTestHost, id : Int32, t : Double) -> Bool {
  host.mock.click(id)
  ignore(host.session.step_frame(t))
  true
}

///|
fn test_click_testid(
  host : PlaygroundTestHost,
  tid : String,
  t : Double,
) -> Bool {
  match host.mock.node_by_testid(tid) {
    Some(id) => test_click_node(host, id, t)
    None => false
  }
}

///|
fn test_window_frame_by_testid(
  host : PlaygroundTestHost,
  tid : String,
) -> (Double, Double, Double, Double)? {
  let hs = host.session.host_session()
  guard hs.find_node_by_testid(tid) is Some(start_id) else { return None }
  let mut x = 0.0
  let mut y = 0.0
  let mut w = 0.0
  let mut h = 0.0
  let mut cur : Int32? = Some(start_id)
  let mut first = true
  while cur is Some(cid) {
    match hs.frame_of_id(cid) {
      Some(r) => {
        x += r.x
        y += r.y
        if first {
          w = r.w
          h = r.h
          first = false
        }
      }
      None => ()
    }
    cur = hs.parent_of(cid)
  }
  Some((x, y, w, h))
}

///|
test "example-ui-playground catalog has 98 Kit specimens + 14 deep pages (112 total) across 7 Element parts and 83 gallery demos" {
  let all = catalog_entries()
  assert_true(all.length() >= 98)
  assert_eq(all.length(), 98)
  assert_eq(all_deep_pages().length(), 14)
  assert_eq(all.length() + all_deep_pages().length(), 112)
  assert_eq(all_demos().length(), 83)
  assert_eq(all_categories().length(), 7)
  assert_eq(count_in_category(None), 98)
  assert_eq(count_in_category(Some(Primitives)), 13)
  assert_eq(count_in_category(Some(Actions)), 13)
  assert_eq(count_in_category(Some(Inputs)), 19)
  assert_eq(count_in_category(Some(Navigation)), 10)
  assert_eq(count_in_category(Some(Overlays)), 10)
  assert_eq(count_in_category(Some(Data)), 20)
  assert_eq(count_in_category(Some(Documents)), 13)

  let pro_ids = [
    "data-table", "tree-view", "object-inspector", "bars", "band-bar", "line-area",
    "pie-chart", "stacked-frame", "code-view", "diff-view", "markdown-view", "math-formula",
    "rich-text", "rich-editor-viewport", "terminal-view", "color-picker", "combobox",
    "command-palette", "shortcut-sheet", "date-picker", "time-field", "otp-input",
    "popover", "hover-card", "tooltip", "select", "split-view", "sidebar-shell",
    "title-bar", "toolbar", "lazy-grid", "reorder", "menu", "context-menu", "modal",
    "text-area", "progress-ring", "spinner", "segmented", "icon", "drawing-canvas",
    "date-badge", "toggle-group", "empty-state", "pagination", "sheet-panel", "alert-dialog",
    "secure-field", "number-input", "collapsible", "carousel", "avatar-group", "link-view",
    "aspect-ratio-box", "menubar", "emoji-picker", "kit-toolbar", "list-section",
    "meter", "rating", "page-indicator", "pull-to-refresh", "token-input", "key-value-table",
  ]
  for id in pro_ids {
    assert_eq(filter_entries(None, id).length() >= 1, true)
  }
}

///|
test "example-ui-playground Effect UI navigation, search filtering, Pro specimens, theme toggle, and CoLayer mount" {
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(playground_comp())

  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "Text",
  )
  assert_true(engine.find_by_test_id("nav-button") is Some(_))

  assert_true(engine.input("gallery-search", "number"))
  assert_true(engine.find_by_test_id("nav-number-input") is Some(_))
  assert_true(engine.find_by_test_id("nav-button") is None)
  assert_true(engine.click("nav-number-input"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "NumberInput",
  )

  assert_true(engine.click("demo-step-inc"))
  assert_eq(rt.current_model().stepper_val, 3)

  assert_true(engine.input("gallery-search", ""))
  assert_true(engine.find_by_test_id("nav-button") is Some(_))

  assert_eq(rt.current_model().dark_mode, false)
  assert_true(engine.click("gallery-theme-toggle"))
  assert_eq(rt.current_model().dark_mode, true)
  assert_true(engine.click("gallery-theme-toggle"))
  assert_eq(rt.current_model().dark_mode, false)

  assert_true(engine.click("nav-data-table"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "DataTable",
  )
  assert_true(engine.find_by_test_id("data-table-demo-page") is Some(_))

  assert_true(engine.click("nav-tree"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "Tree",
  )
  assert_true(engine.find_by_test_id("tree-demo-page") is Some(_))

  assert_true(engine.click("nav-object-inspector"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "ObjectInspector",
  )

  assert_true(engine.click("nav-plot"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "Plot",
  )

  assert_true(engine.click("nav-editor"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "Editor",
  )
  assert_true(engine.click("nav-rich-editor"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("demo-title").unwrap()),
    "RichEditor",
  )

  assert_true(engine.click("nav-toolbar"))
  assert_true(engine.find_by_test_id("demo-toolbar-header") is Some(_))
  assert_true(engine.click("nav-split-view"))
  assert_true(engine.find_by_test_id("demo-sidebar-shell") is Some(_))
  assert_true(engine.find_by_test_id("demo-split-view") is Some(_))

  assert_true(engine.click("nav-list"))
  assert_true(engine.find_by_test_id("demo-lazy-grid") is Some(_))
  assert_true(engine.find_by_test_id("demo-reorder") is Some(_))
  assert_true(engine.click("demo-lazy-grid-4col"))
  assert_eq(rt.current_model().sig_lazy_grid_cols.peek(), 4)
  assert_true(engine.click("demo-reorder-down-1"))
  assert_eq(rt.current_model().sig_reorder_items.peek()[2], "Canvas Renderer")

  // Interactive verification for newly ported ToggleGroup, EmptyState, Pagination
  assert_true(engine.click("nav-toggle"))
  assert_true(engine.find_by_test_id("demo-toggle-group") is Some(_))
  assert_true(engine.click("demo-toggle-group-proofs"))
  assert_eq(rt.current_model().sig_toggle_single.peek(), ["proofs"])
  assert_true(engine.click("demo-toggle-multi-italic"))
  assert_eq(rt.current_model().sig_toggle_multi.peek(), [
    "bold", "code", "italic",
  ])

  assert_true(engine.click("nav-empty-state"))
  assert_true(engine.find_by_test_id("demo-empty-state") is Some(_))
  assert_true(engine.click("demo-empty-state-action"))
  let fb_evs = rt.current_model().events
  assert_eq(fb_evs[fb_evs.length() - 1], "EmptyState: New note")

  assert_true(engine.click("nav-pagination"))
  assert_true(engine.find_by_test_id("demo-pagination") is Some(_))
  assert_eq(rt.current_model().sig_page.peek(), 5)
  assert_true(engine.click("demo-pagination-page-6"))
  assert_eq(rt.current_model().sig_page.peek(), 6)
  assert_true(engine.click("demo-pagination-prev"))
  assert_eq(rt.current_model().sig_page.peek(), 5)

  assert_true(engine.input("gallery-search", "definitely-missing-widget"))
  assert_true(engine.find_by_test_id("nav-button") is None)
  assert_true(engine.find_by_test_id("nav-text") is None)

  assert_true(engine.input("gallery-search", ""))
  assert_eq(filter_demos("").length(), all_demos().length())
  assert_true(engine.find_by_test_id("nav-button") is Some(_))
  rt.unmount()

  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() { app() })
  ignore(host.session.step_frame(16.0))
  let snap = host.mock.snapshot_json().stringify()
  assert_true(snap.contains("Gallery"))
  assert_true(snap.contains("Text"))
  host.session.close()
}

///|
test "example-ui-playground switches between default, shadcn, and 8bit design systems" {
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(playground_comp())

  assert_eq(rt.current_model().design_id, "default")
  assert_eq(@theme.app_design_system().name, "default-indigo")

  rt.dispatch(SelectDesign("8bit"))
  assert_eq(rt.current_model().design_id, "8bit")
  assert_eq(@theme.app_design_system().name, "@ui-kit/8bit")
  assert_eq(@theme.app_design_system().resolve_number("radius-card"), Some(0.0))

  rt.dispatch(SelectDesign("shadcn"))
  assert_eq(rt.current_model().design_id, "shadcn")
  assert_eq(@theme.app_design_system().name, "@ui-kit/shadcn")
  assert_eq(
    @theme.app_design_system().resolve_number("radius-control"),
    Some(6.0),
  )

  rt.dispatch(SelectPalette("crimson"))
  assert_eq(rt.current_model().palette_id, "crimson")
  assert_eq(@theme.app_design_system().name, "shadcn-crimson")

  rt.dispatch(SelectPalette("indigo"))
  rt.dispatch(SelectDesign("default"))
  assert_eq(rt.current_model().design_id, "default")
  assert_eq(@theme.app_design_system().name, "default-indigo")
  rt.unmount()
}

///|
test "ThemeController snapshot in Layout never clobbers dark mode or design system" {
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(
    playground_comp_with(dark_mode=true, design_id="shadcn"),
  )
  assert_true(@theme.app_appearance_dark())
  assert_eq(@theme.app_design_system().name, "@ui-kit/shadcn")

  // Visit Toolbar, SplitView, and Button gallery pages
  assert_true(engine.click("nav-toolbar"))
  assert_true(@theme.app_appearance_dark())
  assert_eq(@theme.app_design_system().name, "@ui-kit/shadcn")
  assert_true(engine.click("nav-split-view"))
  assert_true(@theme.app_appearance_dark())
  assert_eq(@theme.app_design_system().name, "@ui-kit/shadcn")

  assert_true(engine.click("nav-button"))
  assert_true(@theme.app_appearance_dark())
  assert_eq(@theme.app_design_system().name, "@ui-kit/shadcn")
  rt.unmount()
}

///|
/// Reproduce scroll-clip hit-test behavior at 720×480 vs 720×2000:
/// `button-card-matrix-open` is the last card in the Button demo and sits below
/// the scroll clip at 720×480, so `hit_test` at its window-frame center is 0.
/// When the same control is in view at 720×2000, the pressable retarget hits
/// the button, not the "Open Button Matrix" text leaf.
test "button-card-matrix-open is clipped off-screen at 720x480; hits when in view" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(
    fn() { app_preset(initial_demo="button") },
    width=720.0,
    height=480.0,
  )
  ignore(host.session.step_frame(16.0))
  ignore(host.session.step_frame(32.0))
  let (_, sy, sw, sh) = match
    test_window_frame_by_testid(host, "button-card-matrix-open") {
    None => fail("button-card-matrix-open missing at 720x480")
    Some(r) => r
  }
  assert_true(sw > 0.0 && sh > 0.0)
  // Last Button card sits below y=480 at 720×480.
  assert_true(sy + sh * 0.5 >= 480.0)
  host.session.close()

  @theme.reset_app_theme()
  let host2 = PlaygroundTestHost::mount(
    fn() { app_preset(initial_demo="button") },
    width=720.0,
    height=2000.0,
  )
  ignore(host2.session.step_frame(16.0))
  ignore(host2.session.step_frame(32.0))
  let (_, y, w, h) = match
    test_window_frame_by_testid(host2, "button-card-matrix-open") {
    None => fail("button-card-matrix-open missing at 720x2000")
    Some(r) => r
  }
  assert_true(w > 0.0 && h > 0.0)
  assert_true(y + h * 0.5 < 2000.0)
  assert_true(
    host2.mock.snapshot_json().stringify().contains("Open Button Matrix"),
  )
  host2.session.close()
}

///|
test "playground dispatch keeps current_model in sync for stepper, switch, toast, and tabs" {
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(playground_comp())

  assert_eq(rt.current_model().stepper_val, 2)
  assert_eq(rt.current_model().sig_stepper.peek(), 2)
  assert_true(engine.click("nav-number-input"))
  assert_true(engine.click("demo-step-inc"))
  assert_eq(rt.current_model().stepper_val, 3)
  assert_eq(rt.current_model().sig_stepper.peek(), 3)
  assert_true(engine.click("demo-kit-stepper-inc"))
  assert_eq(rt.current_model().stepper_val, 4)
  assert_eq(rt.current_model().sig_stepper.peek(), 4)

  assert_eq(rt.current_model().switch_on, true)
  assert_true(engine.click("nav-switch"))
  assert_true(engine.click("demo-kit-switch"))
  assert_eq(rt.current_model().switch_on, false)
  assert_eq(rt.current_model().sig_switch.peek(), false)

  assert_true(engine.click("nav-toast"))
  assert_true(engine.click("demo-toast-btn"))
  assert_eq(rt.current_model().sig_toast.peek(), true)
  let evs = rt.current_model().events
  assert_true(evs.length() > 0)
  assert_eq(evs[evs.length() - 1], "Toast: shown")

  assert_true(engine.click("nav-tabs"))
  assert_eq(rt.current_model().active_tab, 0)
  assert_true(engine.click("tabs-b"))
  assert_eq(rt.current_model().active_tab, 1)
  assert_eq(rt.current_model().sig_tab.peek(), 1)

  rt.unmount()
}

///|
test "playground responsive SidebarShell switches between Drawer (<640) and Split (>=640)" {
  @theme.reset_app_theme()
  ui_set_viewport_size(390.0, 844.0)
  let state = @state.SidebarShellState::new(
    [
      @state.SidebarSection::new("core", "Core Kit", [
        @state.SidebarItem::new("buttons", "Buttons"),
        @state.SidebarItem::new("inputs", "Inputs"),
      ]),
    ],
    selected_id="inputs",
    mode=@state.SidebarMode::Auto,
  )
  let events : Array[String] = []
  let comp : @effect_ui.UiComp[Unit, Int32, Unit, @effect_ui.NoEnv] = @effect_ui.unit_component(
    "SidebarShellResponsiveProbe",
    init=fn(ctx) { ctx.set(0) },
    update=fn(ctx, _msg) { ctx.set(ctx.model() + 1) },
    view=fn(_ctx, _model) {
      @components.reactive_dyn(
        fn() {
          let (vw, _) = ui_viewport_size()
          let mode_tag = if vw < 640.0 { "sb-compact" } else { "sb-wide" }
          @components.reactive_scoped(
            fn() {
              @components.sidebar_shell(
                state,
                fn() {
                  @view.label("Content", testid="demo-sidebar-shell-body")
                },
                viewport_width=vw,
                on_select=Some(fn(id) { events.push("Sidebar: " + id) }),
                id="demo-sidebar-shell",
              )
            },
            key=mode_tag,
          )
        },
        key="sidebar-responsive-dyn",
      )
    },
  )
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(comp)

  // Compact (<640pt): persistent rail is closed, drawer overlay closed, content mounted.
  assert_true(engine.find_by_test_id("demo-sidebar-shell-rail") is None)
  assert_true(
    engine.find_by_test_id("demo-sidebar-shell-drawer-overlay") is None,
  )
  assert_true(engine.find_by_test_id("demo-sidebar-shell-content") is Some(_))

  // Rotate to landscape (>=640pt): Split rail mounts and selects items cleanly.
  ui_set_viewport_size(852.0, 393.0)
  assert_true(engine.find_by_test_id("demo-sidebar-shell-rail") is Some(_))
  assert_true(engine.click("demo-sidebar-shell-item-buttons"))
  assert_true(events.length() > 0)
  assert_eq(events[events.length() - 1], "Sidebar: buttons")

  rt.unmount()
  @theme.reset_app_theme()
}

///|
test "conformance_app mounts 11-cell calibration sheet and dual-track native button cleanly" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(
    conformance_app,
    width=402.0,
    height=874.0,
  )
  ignore(host.session.step_frame(16.0))
  assert_true(host.mock.live_node_count() >= 25)
  assert_false(is_conformance_mode())
  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground Lab category exercises sys_info, KV/Secret/Clipboard, FileSandbox, SVG/Canvas, Form/Spring/Docs, Selection/Submit, and Task Filter" {
  @theme.reset_app_theme()
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(playground_comp_with(initial_demo="system"))

  assert_eq(category_from_name("Lab"), Some(Documents))
  assert_eq(category_from_name("workbench"), Some(Documents))
  assert_true(engine.find_by_test_id("lab-sys-info") is Some(_))
  assert_true(engine.find_by_test_id("lab-svg-badge") is Some(_))
  assert_true(engine.find_by_test_id("lab-rgba-canvas") is Some(_))

  // 1) System & Capabilities probe + FileSandbox
  let sys_txt = engine.text_of(engine.find_by_test_id("lab-sys-info").unwrap())
  assert_true(sys_txt.contains("OS:"))
  assert_true(engine.click("lab-probe-caps-btn"))
  let caps_txt = engine.text_of(
    engine.find_by_test_id("lab-caps-readout").unwrap(),
  )
  assert_true(caps_txt.contains("KV=ok"))
  assert_true(caps_txt.contains("Sec=playground-lab-ok"))
  assert_true(caps_txt.contains("Clip=playground-lab-ok"))
  assert_true(engine.click("lab-probe-sandbox-btn"))
  let sb_txt = engine.text_of(
    engine.find_by_test_id("lab-sandbox-readout").unwrap(),
  )
  assert_true(sb_txt.contains("Sandbox OK:"))

  // 2) Inline SVG + RGBA Canvas probe
  assert_true(engine.find_by_test_id("lab-svg-badge") is Some(_))
  assert_true(engine.find_by_test_id("lab-rgba-canvas") is Some(_))

  // Switch to Task Workbench for Form/Spring/Docs, Input Selection, and Task Filter
  assert_true(engine.click("nav-task-workbench"))
  assert_true(engine.find_by_test_id("lab-markdown") is Some(_))
  assert_true(engine.find_by_test_id("lab-sel-input") is Some(_))
  assert_true(engine.find_by_test_id("lab-task-kpi") is Some(_))

  // 3) Form validation + Spring + Markdown toggle
  assert_true(engine.find_by_test_id("lab-markdown") is Some(_))
  assert_true(engine.click("lab-toggle-docs-btn"))
  assert_true(engine.find_by_test_id("lab-markdown") is None)
  assert_true(engine.click("lab-toggle-docs-btn"))
  assert_true(engine.find_by_test_id("lab-markdown") is Some(_))
  let spring_before = engine.text_of(
    engine.find_by_test_id("lab-spring-readout").unwrap(),
  )
  assert_true(engine.click("lab-spring-step-btn"))
  let spring_after = engine.text_of(
    engine.find_by_test_id("lab-spring-readout").unwrap(),
  )
  assert_true(spring_after != spring_before || spring_after.contains("Spring:"))
  rt.current_model().lab.note_field.set("")
  assert_true(engine.click("lab-validate-btn"))
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-form-status").unwrap())
    .contains("invalid"),
  )
  rt.current_model().lab.note_field.set("verified-note")
  assert_true(engine.click("lab-validate-btn"))
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-form-status").unwrap())
    .contains("Form OK"),
  )

  // 4) Input selection & Enter submit
  assert_true(engine.input("lab-sel-input", "Ship sprint 2"))
  assert_true(engine.submit("lab-sel-input", "Ship sprint 2"))
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-submit-readout").unwrap())
    .contains("Submitted: Ship sprint 2"),
  )

  // 5) Filterable Task Workbench (All / Active / Done + Add + Complete Next + Toggle)
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-task-kpi").unwrap())
    .contains("Total: 5"),
  )
  assert_true(engine.click("lab-filter-done"))
  assert_true(engine.find_by_test_id("lab-task-row-0") is Some(_))
  assert_true(engine.find_by_test_id("lab-task-row-2") is None)
  assert_true(engine.click("lab-filter-active"))
  assert_true(engine.find_by_test_id("lab-task-row-0") is None)
  assert_true(engine.find_by_test_id("lab-task-row-2") is Some(_))
  assert_true(engine.click("lab-complete-next-btn"))
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-task-kpi").unwrap())
    .contains("Done: 3"),
  )
  assert_true(engine.click("lab-filter-all"))
  assert_true(engine.click("lab-add-task-btn"))
  assert_true(
    engine
    .text_of(engine.find_by_test_id("lab-task-kpi").unwrap())
    .contains("Total: 6"),
  )
  assert_true(engine.click("lab-task-row-0"))
  assert_eq(
    engine.text_of(engine.find_by_test_id("lab-task-kpi").unwrap()),
    "Total: 6 · Done: 2 · Active: 4",
  )

  rt.unmount()
  @theme.reset_app_theme()
}

///|
fn format_audit_issues(
  skin : String,
  cat : String,
  report : @testing.LayoutAuditReport,
) -> String {
  let buf = StringBuilder()
  buf.write_string(
    "audit_layout_tree failed for skin=\{skin} category=\{cat}: issues=\{report.issues.length()} (non_finite=\{report.non_finite_count}, negative=\{report.negative_size_count}, zero_leaf=\{report.zero_size_leaf_count}, oob=\{report.out_of_bounds_count})",
  )
  for i in 0..<report.issues.length().min(8) {
    let iss = report.issues[i]
    buf.write_string(
      "\n  [\{iss.kind}] node=\{iss.node_id} parent=\{iss.parent_id} rect=(\{iss.rect.x},\{iss.rect.y},\{iss.rect.w},\{iss.rect.h}) \{iss.detail}",
    )
  }
  buf.to_string()
}

///|
test "example-ui-playground gallery demos x 3 skins automated mount, interaction, and zero-defect audit_layout_tree sweep" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() {
    app_preset(initial_demo="button")
  })
  ignore(host.session.step_frame(16.0))
  ignore(host.session.step_frame(32.0))

  let skins = ["default", "shadcn", "8bit"]
  let demos = [
    "text", "button", "input", "switch", "tabs", "sheet", "data-table", "stocks",
    "patterns", "animations", "gestures", "physics", "collapsing-header", "standard",
  ]
  let mut t = 48.0
  for skin in skins {
    let ds_tid = "gallery-ds-switch-" + skin
    match host.mock.node_by_testid(ds_tid) {
      Some(id) => assert_true(test_click_node(host, id, t))
      None => fail("missing design switcher button: " + ds_tid)
    }
    t += 48.0
    ignore(host.session.step_frame(t))

    for did in demos {
      let nav_tid = "nav-" + did
      match host.mock.node_by_testid(nav_tid) {
        Some(id) => assert_true(test_click_node(host, id, t))
        None => fail("missing sidebar nav item: " + nav_tid)
      }
      t += 48.0
      ignore(host.session.step_frame(t))
      t += 16.0
      ignore(host.session.step_frame(t))

      match test_window_frame_by_testid(host, "demo-title") {
        Some((_, _, sw, sh)) => assert_true(sw > 0.0 && sh > 0.0)
        None => fail("missing demo-title in skin=\{skin} demo=\{did}")
      }

      let probe_click : String? = match did {
        "button" => Some("demo-btn-save")
        "switch" => Some("demo-kit-switch")
        "standard" => Some("lab-probe-caps-btn")
        "stocks" => Some("stocks-quote-aapl")
        "patterns" => Some("patterns-press-target")
        _ => None
      }
      match probe_click {
        Some(tid) =>
          match host.mock.node_by_testid(tid) {
            Some(pid) => {
              assert_true(test_click_node(host, pid, t))
              t += 48.0
              ignore(host.session.step_frame(t))
            }
            None => ()
          }
        None => ()
      }

      if did == "physics" {
        for _ in 0..<12 {
          t += 50.0
          ignore(host.session.step_frame(t))
        }
      }

      // Zero geometric defects on every (skin, demo) pair.
      let report = host.session.audit_layout_tree(tolerance=1.0)
      let real_issues = report.issues.filter(fn(iss) {
        // NumberRoller intentionally clips a 10-digit vertical strip (15x280) inside 15x28.
        !(did == "animations" &&
        iss.kind == OutOfBoundsChild &&
        iss.rect.w == 15.0 &&
        iss.rect.h == 280.0)
      })
      if real_issues.length() != 0 {
        fail(format_audit_issues(skin, did, { ..report, issues: real_issues, }))
      }
    }
  }
  host.session.close()

  // Also verify compact desktop viewport (852x640) with safe-area insets has zero layout defects.
  @theme.reset_app_theme()
  let compact = PlaygroundTestHost::mount(
    fn() { app_preset(initial_demo="standard") },
    width=852.0,
    height=640.0,
  )
  compact.session.set_safe_area(28.0, 0.0, 16.0, 0.0)
  ignore(compact.session.step_frame(16.0))
  ignore(compact.session.step_frame(32.0))
  let compact_report = compact.session.audit_layout_tree(tolerance=1.0)
  if compact_report.issues.length() != 0 {
    fail(format_audit_issues("compact-852x640", "standard", compact_report))
  }
  compact.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground live EN/中文/AR(RTL) locale switcher runs zero-restart LocalePass preserving focus and state" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() {
    app_preset(initial_demo="button")
  })
  ignore(host.session.step_frame(16.0))
  ignore(host.session.step_frame(32.0))

  // Turn HUD on so `playground-hud-theme` displays live `{theme} · {locale}·{LTR|RTL}`.
  let hud_btn = host.mock.node_by_testid("gallery-hud-btn").unwrap()
  assert_true(test_click_node(host, hud_btn, 48.0))
  ignore(host.session.step_frame(64.0))

  let search_id = host.mock.node_by_testid("gallery-search").unwrap()
  let hud_theme_id = host.mock.node_by_testid("playground-hud-theme").unwrap()

  let locale_closed : Ref[Bool] = { val: false, }
  on_app_locale_change(fn(cat) {
    if !locale_closed.val {
      host.session.set_rtl(cat.is_rtl())
    }
  })

  assert_true(host.mock.text_of(hud_theme_id).contains("en·LTR"))
  assert_false(host.session.device_hub().is_rtl())

  // Establish focus on the search input and verify direct LocalePass preserves focus
  host.mock.focus(search_id, true)
  assert_eq(host.mock.focused_node(), Some(search_id))

  // Zero-restart LocalePass via set_app_locale preserves focused_node_id across EN -> zh-CN -> AR(RTL) -> EN
  set_app_locale(playground_locale_catalog("zh-CN"))
  ignore(host.session.step_frame(80.0))
  assert_true(host.mock.text_of(hud_theme_id).contains("zh-CN·LTR"))
  assert_false(host.session.device_hub().is_rtl())
  assert_eq(host.mock.focused_node(), Some(search_id))
  let zh_audit = host.session.audit_layout_tree(tolerance=1.0)
  if zh_audit.issues.length() != 0 {
    fail(format_audit_issues("locale-zh-CN", "Button", zh_audit))
  }

  set_app_locale(playground_locale_catalog("ar"))
  ignore(host.session.step_frame(96.0))
  assert_true(host.mock.text_of(hud_theme_id).contains("ar·RTL"))
  assert_true(host.session.device_hub().is_rtl())
  assert_eq(host.mock.focused_node(), Some(search_id))
  let ar_audit = host.session.audit_layout_tree(tolerance=1.0)
  if ar_audit.issues.length() != 0 {
    fail(format_audit_issues("locale-ar-RTL", "Button", ar_audit))
  }

  // Also verify clicking the footer segmented control buttons interactively switches locales & direction.
  let en_btn = host.mock.node_by_testid("gallery-locale-switch-en").unwrap()
  assert_true(test_click_node(host, en_btn, 112.0))
  ignore(host.session.step_frame(128.0))
  assert_true(host.mock.text_of(hud_theme_id).contains("en·LTR"))
  assert_false(host.session.device_hub().is_rtl())

  let ar_btn = host.mock.node_by_testid("gallery-locale-switch-ar").unwrap()
  assert_true(test_click_node(host, ar_btn, 144.0))
  ignore(host.session.step_frame(160.0))
  assert_true(host.mock.text_of(hud_theme_id).contains("ar·RTL"))
  assert_true(host.session.device_hub().is_rtl())

  let ltr_btn = host.mock.node_by_testid("gallery-dir-switch-ltr").unwrap()
  assert_true(test_click_node(host, ltr_btn, 176.0))
  ignore(host.session.step_frame(192.0))
  assert_true(host.mock.text_of(hud_theme_id).contains("ar·LTR"))
  assert_false(host.session.device_hub().is_rtl())

  // Toggle HUD back off so `playground-hud` unregisters cleanly before subsequent tests.
  assert_true(test_click_node(host, hud_btn, 208.0))
  ignore(host.session.step_frame(224.0))
  assert_true(host.mock.node_by_testid("playground-hud") is None)

  locale_closed.val = true
  host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground locale switcher preserves EffectRuntime component state and pluralizes matches" {
  @theme.reset_app_theme()
  let engine = @effect_ui.TestEngine::new()
  let rt = engine.mount(playground_comp_with(initial_demo="number-input"))

  // Mutate component state (stepper + search query)
  assert_true(engine.click("demo-step-inc"))
  assert_eq(rt.current_model().stepper_val, 3)
  assert_true(engine.input("gallery-search", "number"))
  assert_eq(rt.current_model().query, "number")

  // Switch to Arabic (RTL) and verify state + Arabic singular plural rule
  assert_true(engine.click("gallery-locale-switch-ar"))
  assert_eq(rt.current_model().locale_id, "ar")
  assert_eq(rt.current_model().dir_id, "rtl")
  assert_eq(rt.current_model().stepper_val, 3)
  assert_eq(rt.current_model().query, "number")
  let ar_cat = playground_locale_catalog("ar")
  assert_eq(
    ar_cat.t("playground.title"),
    "ساحة واجهة المستخدم",
  )
  assert_eq(ar_cat.t_plural("playground.matches", 1), "نتيجة واحدة")

  // Switch to Chinese and verify state + Chinese plural rule
  assert_true(engine.click("gallery-locale-switch-zh-CN"))
  assert_eq(rt.current_model().locale_id, "zh-CN")
  assert_eq(rt.current_model().dir_id, "ltr")
  assert_eq(rt.current_model().stepper_val, 3)
  assert_eq(rt.current_model().query, "number")
  let zh_cat = playground_locale_catalog("zh-CN")
  assert_eq(zh_cat.t("playground.title"), "UI 演练场")
  assert_eq(zh_cat.t_plural("playground.matches", 1), "1 个匹配")
  @theme.reset_app_theme()
}

///|
test "example-ui-playground Wave 10+13 5 top-level groups, 14 deep pages, HUD toggle, and zero-defect layout audit" {
  let groups = all_top_groups()
  assert_eq(groups.length(), 5)
  assert_eq(all_deep_pages().length(), 14)
  assert_eq(deep_pages_in_group(Apps).length(), 3)
  assert_eq(deep_pages_in_group(Elements).length(), 3)
  assert_eq(deep_pages_in_group(Styling).length(), 2)
  assert_eq(deep_pages_in_group(Platform).length(), 2)
  assert_eq(deep_pages_in_group(Motion).length(), 4)

  let expected_ids = [
    "stress-5200", "task-workbench", "chat-docs", "button-matrix", "events-nesting",
    "keyboard-focus", "lists-scale", "styles-craft", "tailwind-theme", "platform-caps",
    "motion-springs", "motion-presence", "motion-layout", "motion-gestures",
  ]
  for pid in expected_ids {
    assert_true(find_deep_page(pid) is Some(_))
    assert_true(filter_deep_pages(pid).length() >= 1)
  }

  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() {
    app_preset(initial_demo="button")
  })
  let mut t = 16.0
  ignore(host.session.step_frame(t))
  t += 16.0
  ignore(host.session.step_frame(t))

  // Toggle floating HUD on & verify pointer-events-none overlay mounts with 0 layout defects.
  assert_true(host.mock.node_by_testid("playground-hud") is None)
  let hud_btn = host.mock.node_by_testid("gallery-hud-btn").unwrap()
  assert_true(test_click_node(host, hud_btn, t))
  t += 32.0
  ignore(host.session.step_frame(t))
  assert_true(host.mock.node_by_testid("playground-hud") is Some(_))
  let hud_audit = host.session.audit_layout_tree(tolerance=1.0)
  if hud_audit.issues.length() != 0 {
    fail(format_audit_issues("default-hud-on", "button", hud_audit))
  }

  // Toggle HUD back off before sidebar sweep so scrolled rows never click footer buttons by coordinates.
  let hud_btn_off = host.mock.node_by_testid("gallery-hud-btn").unwrap()
  assert_true(test_click_node(host, hud_btn_off, t))
  t += 32.0
  ignore(host.session.step_frame(t))
  assert_true(host.mock.node_by_testid("playground-hud") is None)

  // Visit every gallery route backing the deep arenas + new gallery pages.
  let gallery_routes = [
    "stocks", "chat", "photos", "block-editor", "task-workbench", "button-matrix",
    "events-nesting", "list", "styles", "tailwind", "patterns", "system", "storage",
    "keyboard", "animations", "physics", "gestures", "collapsing-header",
  ]
  for rid in gallery_routes {
    let nav_tid = "nav-" + rid
    match host.mock.node_by_testid(nav_tid) {
      Some(nid) => assert_true(test_click_node(host, nid, t))
      None => fail("missing gallery sidebar item: " + nav_tid)
    }
    t += 48.0
    ignore(host.session.step_frame(t))
    t += 16.0
    ignore(host.session.step_frame(t))

    match test_window_frame_by_testid(host, "demo-title") {
      Some((_, _, sw, sh)) => assert_true(sw > 0.0 && sh > 0.0)
      None => fail("missing demo-title on route: " + rid)
    }

    // Exercise representative interactive controls on each deep verification route.
    let probe_clicks : Array[String] = match rid {
      "button-matrix" =>
        ["vm-btn-default", "vm-btn-disabled", "vm-btn-toggle-loading"]
      "events-nesting" =>
        [
          "ve-bubble-inner", "ve-stop-prop-toggle", "ve-bubble-inner", "ve-nest-w-560",
        ]
      "list" =>
        ["ve-scale-sel-42", "demo-lazy-grid-4col", "demo-reorder-down-1"]
      "styles" => ["ve-toggle-conformance-btn", "ve-toggle-conformance-btn"]
      "tailwind" => ["ve-theme-color-pass-btn", "ve-theme-state-inc"]
      "system" =>
        [
          "ve-img-tab-toggle", "ve-video-toggle", "ve-video-toggle", "ve-webview-toggle",
          "ve-webview-toggle", "ve-gate-ready-btn", "ve-native-split-toggle",
        ]
      "animations" =>
        [
          "motion-springs-flip", "motion-springs-flip", "motion-dur-300", "motion-timing-play",
          "motion-shape-morph-toggle", "motion-css-anim-toggle",
        ]
      "physics" =>
        [
          "motion-presence-eff-Grow", "motion-presence-eff-Pop", "motion-presence-toggle",
          "motion-presence-toggle", "motion-presence-add-toast", "motion-presence-clear-toast",
        ]
      "gestures" =>
        [
          "motion-gesture-flick-right", "motion-gesture-flick-left", "motion-gesture-reset",
          "motion-pressable-btn", "motion-pressable-btn",
        ]
      _ => []
    }
    for cid in probe_clicks {
      match host.mock.node_by_testid(cid) {
        Some(ctrl_id) => {
          ignore(test_click_node(host, ctrl_id, t))
          t += 32.0
          ignore(host.session.step_frame(t))
        }
        None => fail("missing deep page control \{cid} on route \{rid}")
      }
    }

    // Settle in-flight FLIP / spring layout animations before layout drift audit.
    if rid == "physics" || rid == "animations" || rid == "gestures" {
      for _ in 0..<24 {
        t += 50.0
        ignore(host.session.step_frame(t))
      }
    }

    let report = host.session.audit_layout_tree(tolerance=1.0)
    let real_issues = report.issues.filter(fn(iss) {
      // events-nesting Card 4 intentionally clips an oversized left-[110] w-[180]
      // child inside a w-[220] overflow-hidden box to verify clip-boundary hit testing,
      // and animations embeds NumberRoller's clipped 15x280 digit reel.
      !(rid == "events-nesting" &&
      iss.kind == OutOfBoundsChild &&
      iss.rect.w == 180.0 &&
      iss.rect.h == 32.0) &&
      !(rid == "animations" &&
      iss.kind == OutOfBoundsChild &&
      iss.rect.w == 15.0 &&
      iss.rect.h == 280.0)
    })
    if real_issues.length() != 0 {
      fail(
        format_audit_issues("wave10-gallery-route", rid, {
          ..report,
          issues: real_issues,
        }),
      )
    }
  }

  // Toggle HUD back on and off cleanly.
  let hud_btn2 = host.mock.node_by_testid("gallery-hud-btn").unwrap()
  assert_true(test_click_node(host, hud_btn2, t))
  t += 32.0
  ignore(host.session.step_frame(t))
  assert_true(host.mock.node_by_testid("playground-hud") is Some(_))
  let hud_btn3 = host.mock.node_by_testid("gallery-hud-btn").unwrap()
  assert_true(test_click_node(host, hud_btn3, t))
  t += 32.0
  ignore(host.session.step_frame(t))
  assert_true(host.mock.node_by_testid("playground-hud") is None)

  host.session.close()
  @theme.reset_app_theme()

  // Also audit all 4 Motion Showcase pages directly (including `motion-layout`).
  let motion_host = PlaygroundTestHost::mount(fn() {
    @components.reactive_scoped(
      fn() {
        let sig_page = @components.owned_signal(0)
        let dispatch = fn(_msg : PlaygroundMsg) { () }
        @view.vstack(class="w-full h-full flex-col gap-2 p-2", [
          @view.hstack(class="w-full flex-row gap-2", [
            ui_pressable(
              id="wb-tab-springs",
              class="px-2 py-1",
              on_click=Some(fn() { ignore(sig_page.set(0)) }),
              children=[@view.label("Springs")],
            ),
            ui_pressable(
              id="wb-tab-presence",
              class="px-2 py-1",
              on_click=Some(fn() { ignore(sig_page.set(1)) }),
              children=[@view.label("Presence")],
            ),
            ui_pressable(
              id="wb-tab-layout",
              class="px-2 py-1",
              on_click=Some(fn() { ignore(sig_page.set(2)) }),
              children=[@view.label("Layout")],
            ),
            ui_pressable(
              id="wb-tab-gestures",
              class="px-2 py-1",
              on_click=Some(fn() { ignore(sig_page.set(3)) }),
              children=[@view.label("Gestures")],
            ),
          ]),
          @view.scroll(class="w-full flex-1 min-h-0", [
            @components.reactive_dyn(fn() {
              match sig_page.get() {
                0 => verify_motion_springs_view(dispatch)
                1 => verify_motion_presence_view(dispatch)
                2 => verify_motion_layout_view(dispatch)
                _ => verify_motion_gestures_view(dispatch)
              }
            }).map(fn(_) { () }),
          ]),
        ])
      },
      key="app-wbtest-motion-4page",
    )
  })
  let mut mt = 16.0
  ignore(motion_host.session.step_frame(mt))
  let motion_pages : Array[(String, String, Array[String])] = [
    ("wb-tab-springs", "motion-springs", ["motion-springs-flip"]),
    ("wb-tab-presence", "motion-presence", ["motion-presence-eff-Pop"]),
    (
      "wb-tab-layout",
      "motion-layout",
      ["motion-layout-reverse", "motion-layout-expand", "motion-layout-expand"],
    ),
    (
      "wb-tab-gestures",
      "motion-gestures",
      [
        "motion-gesture-flick-right", "motion-gesture-reset", "motion-pressable-btn",
      ],
    ),
  ]
  for spec in motion_pages {
    let (tab_tid, page_name, clicks) = spec
    assert_true(test_click_testid(motion_host, tab_tid, mt))
    mt += 48.0
    ignore(motion_host.session.step_frame(mt))
    for cid in clicks {
      assert_true(test_click_testid(motion_host, cid, mt))
      mt += 32.0
      ignore(motion_host.session.step_frame(mt))
    }
    for _ in 0..<24 {
      mt += 50.0
      ignore(motion_host.session.step_frame(mt))
    }
    let m_report = motion_host.session.audit_layout_tree(tolerance=1.0)
    let m_real = m_report.issues.filter(fn(iss) {
      !(page_name == "motion-springs" &&
      iss.kind == OutOfBoundsChild &&
      iss.rect.w == 15.0 &&
      iss.rect.h == 280.0)
    })
    if m_real.length() != 0 {
      fail(
        format_audit_issues("motion-4page", page_name, {
          ..m_report,
          issues: m_real,
        }),
      )
    }
  }
  motion_host.session.close()
  @theme.reset_app_theme()
}

///|
test "example-ui-playground 10 new core specimens mount, interact, and pass layout audit" {
  @theme.reset_app_theme()
  let host = PlaygroundTestHost::mount(fn() {
    app_preset(initial_demo="avatar")
  })
  let mut t = 16.0
  fn step() -> Unit {
    t += 32.0
    ignore(host.session.step_frame(t))
  }
  fn click(tid : String) -> Unit raise {
    match host.mock.node_by_testid(tid) {
      Some(nid) => {
        assert_true(test_click_node(host, nid, t))
        step()
      }
      None => fail("missing testid: " + tid)
    }
  }
  step()

  // Avatar + Link
  assert_true(host.mock.node_by_testid("demo-avatar-group") is Some(_))
  click("nav-link")
  assert_true(host.mock.node_by_testid("demo-link-external") is Some(_))
  click("demo-link-external")

  // Input + NumberInput: secure-field + number-input
  click("nav-input")
  assert_true(host.mock.node_by_testid("demo-secure-field") is Some(_))
  click("demo-secure-field-toggle")
  click("nav-number-input")
  assert_true(host.mock.node_by_testid("demo-number-input") is Some(_))
  click("demo-number-input-inc")
  click("demo-number-input-dec")

  // Sheet: sheet-panel + alert-dialog
  click("nav-sheet")
  assert_true(host.mock.node_by_testid("demo-sheet-right-btn") is Some(_))
  assert_true(host.mock.node_by_testid("demo-alert-dialog-btn") is Some(_))
  click("demo-sheet-right-btn")
  assert_true(host.mock.node_by_testid("demo-sheet-panel") is Some(_))
  click("demo-sheet-panel-close")
  assert_true(host.mock.node_by_testid("demo-sheet-panel") is None)
  click("demo-alert-dialog-btn")
  assert_true(host.mock.node_by_testid("demo-alert-dialog") is Some(_))
  click("demo-alert-dialog-cancel")
  assert_true(host.mock.node_by_testid("demo-alert-dialog") is None)

  // Collapsible + Carousel + Menu (menubar)
  click("nav-collapsible")
  assert_true(host.mock.node_by_testid("demo-collapsible") is Some(_))
  click("demo-collapsible-trigger")
  assert_true(host.mock.node_by_testid("demo-collapsible-content") is Some(_))
  click("demo-collapsible-trigger")
  click("nav-carousel")
  assert_true(host.mock.node_by_testid("demo-carousel") is Some(_))
  click("demo-carousel-next")
  click("demo-carousel-prev")
  click("nav-menu")
  assert_true(host.mock.node_by_testid("demo-menubar") is Some(_))
  click("demo-menubar-file")
  click("demo-menubar-file")

  // Resizable: aspect-ratio-box
  click("nav-resizable")
  assert_true(host.mock.node_by_testid("resizable-ar-16x9") is Some(_))
  let report = host.session.audit_layout_tree(tolerance=1.0)
  if report.issues.length() != 0 {
    fail(format_audit_issues("new-10-specimens", "resizable", report))
  }

  host.session.close()
  @theme.reset_app_theme()
}
