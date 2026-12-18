///|
/// UI Playground pure `native+js` MoonBit TEA Program + CoLayer/Native entry.

///|
#derive(Eq, Debug)
pub(all) enum SizeClass {
  Compact
  Medium
  Expanded
}

///|
let ui_viewport_size_sig : @view.Signal[(Double, Double)] = @components.owned_signal(
  (1280.0, 800.0),
)

///|
pub fn ui_set_viewport_size(width : Double, height : Double) -> Unit {
  ignore(ui_viewport_size_sig.set((width, height)))
}

///|
pub fn ui_viewport_size() -> (Double, Double) {
  ui_viewport_size_sig.get()
}

///|
pub fn ui_viewport_size_class(
  compact_max~ : Double = 640.0,
  expanded_min~ : Double = 1024.0,
) -> SizeClass {
  let (w, _) = ui_viewport_size()
  if w < compact_max {
    Compact
  } else if w >= expanded_min {
    Expanded
  } else {
    Medium
  }
}

///|
fn append_event_log(events : Array[String], ev : String) -> Array[String] {
  let next = events.copy()
  next.push(ev)
  while next.length() > 6 {
    ignore(next.remove(0))
  }
  next
}

///|
let playground_msg_key : @view.SlotKey[PlaygroundMsg] = @view.SlotKey::new()

///|
/// Base skin (Default / Shadcn / 8-bit / 5 Signature Styles) plus ColorOnlyThemePass palette tokens.
fn playground_base_design(design_id : String) -> @style.DesignSystemSpec {
  let norm = match design_id.trim().to_owned().to_lower() {
    "shadcn" | "@holt/shadcn" | "@ui-kit/shadcn" => "shadcn"
    "8bit" | "eightbit" | "@holt/8bit" | "@ui-kit/8bit" => "8bit"
    "cartridge"
    | "tactile"
    | "joyful-tactile"
    | "@holt/cartridge"
    | "@ui-kit/cartridge" => "cartridge"
    "tokyo90s"
    | "tokyo"
    | "pixel"
    | "vaporwave-pixel"
    | "@holt/tokyo90s"
    | "@ui-kit/tokyo90s" => "tokyo90s"
    "material3"
    | "m3"
    | "material"
    | "material-tonal"
    | "@holt/material3"
    | "@ui-kit/material3" => "material3"
    "apple-hig"
    | "hig"
    | "cupertino"
    | "cupertino-glass"
    | "@holt/apple-hig"
    | "@ui-kit/apple-hig" => "apple-hig"
    "winui3"
    | "winui"
    | "fluent"
    | "fluent-mica"
    | "@holt/winui3"
    | "@ui-kit/winui3" => "winui3"
    _ => "default"
  }
  match @style.skin_design_system_by_name(norm) {
    Some(design) => design
    None => @style.skin_design_system_by_name("default").unwrap()
  }
}

///|
fn playground_palette_tokens(
  palette_id : String,
) -> (String, UInt32, UInt32, UInt32, UInt32, UInt32, UInt32) {
  // (name, light_fill, dark_fill, light_on, dark_on, light_ring, dark_ring)
  // Quieter Default indigo (quieter info blue) vs prior loud #2563eb; crimson/emerald unchanged families.
  match palette_id.trim().to_owned().to_lower() {
    "crimson" =>
      (
        "crimson", 0xDC2626FFU, 0xF87171FFU, 0xFFFFFFFFU, 0x101319FFU, 0xFECACAFFU,
        0x7F1D1DFFU,
      )
    "emerald" =>
      (
        "emerald", 0x059669FFU, 0x34D399FFU, 0xFFFFFFFFU, 0x09110DFFU, 0xA7F3D0FFU,
        0x064E3BFFU,
      )
    _ =>
      (
        "indigo", 0x3D63D1FFU, 0x7EA8FFFFU, 0xFFFFFFFFU, 0x101319FFU, 0xA3A8B2FFU,
        0x5D636EFFU,
      )
  }
}

///|
/// Palette-only patch on the active skin — same fonts so ColorOnlyThemePass runs.
fn playground_design_with_palette(
  design_id : String,
  palette_id : String,
) -> @style.DesignSystemSpec {
  let base = playground_base_design(design_id)
  let skin = match design_id {
    "shadcn" | "@holt/shadcn" | "@ui-kit/shadcn" => "shadcn"
    "8bit" | "@holt/8bit" | "@ui-kit/8bit" => "8bit"
    "cartridge" | "@holt/cartridge" | "@ui-kit/cartridge" => "cartridge"
    "tokyo90s" | "@holt/tokyo90s" | "@ui-kit/tokyo90s" => "tokyo90s"
    "material3" | "@holt/material3" | "@ui-kit/material3" => "material3"
    "apple-hig" | "@holt/apple-hig" | "@ui-kit/apple-hig" => "apple-hig"
    "winui3" | "@holt/winui3" | "@ui-kit/winui3" => "winui3"
    _ => "default"
  }
  let norm_pal = palette_id.trim().to_owned().to_lower()
  if (
      skin == "shadcn" ||
      skin == "8bit" ||
      skin == "cartridge" ||
      skin == "tokyo90s" ||
      skin == "material3" ||
      skin == "apple-hig" ||
      skin == "winui3"
    ) &&
    (norm_pal == "" || norm_pal == "indigo") {
    return base
  }
  let (pname, light_fill, dark_fill, light_on, dark_on, light_ring, dark_ring) = playground_palette_tokens(
    palette_id,
  )
  // ColorOnlyThemePass: one quieter fill for primary+accent (brand fill is shared by primary and accent).
  base.extend_spec(name=skin + "-" + pname, tokens_patch={
    ..@style.DesignTokensPatch::empty(),
    light: Some(
      Map([
        ("primary", light_fill),
        ("accent", light_fill),
        ("on-accent", light_on),
        ("primary-foreground", light_on),
        ("ring", light_ring),
      ]),
    ),
    dark: Some(
      Map([
        ("primary", dark_fill),
        ("accent", dark_fill),
        ("on-accent", dark_on),
        ("primary-foreground", dark_on),
        ("ring", dark_ring),
      ]),
    ),
  })
}

///|
/// Resolve `SemanticPalette` directly from the active `DesignSystemSpec`
/// light/dark token maps so custom skins (Shadcn, 8-bit, etc.) keep proper contrast.
fn playground_semantic_palette(
  spec : @style.DesignSystemSpec,
  fallback : @theme.SemanticPalette,
  dark : Bool,
) -> @theme.SemanticPalette {
  // Translucent material tokens (apple-hig glass: `line` = black @ 10%) are
  // composited over the opaque canvas; dropping the alpha byte would turn
  // them into solid black/white palette slots.
  fn flatten(rgba : UInt32, under : UInt32) -> UInt32 {
    let a = (rgba & 0xFFU).reinterpret_as_int()
    if a >= 255 {
      return (rgba >> 8) & 0xFFFFFFU
    }
    fn ch(c : UInt32, shift : Int32) -> Int32 {
      ((c >> shift) & 0xFFU).reinterpret_as_int()
    }
    fn mix(src : Int32, dst : Int32, a : Int32) -> UInt32 {
      ((src * a + dst * (255 - a) + 127) / 255).reinterpret_as_uint()
    }
    (mix(ch(rgba, 24), ch(under, 16), a) << 16) |
    (mix(ch(rgba, 16), ch(under, 8), a) << 8) |
    mix(ch(rgba, 8), ch(under, 0), a)
  }
  let base : UInt32 = if dark { 0x000000U } else { 0xFFFFFFU }
  let under = match spec.resolve_color("background", dark~) {
    Some(c) => flatten(c, base)
    None => fallback.canvas
  }
  fn pick(names : Array[String], fb : UInt32) -> UInt32 {
    for n in names {
      match spec.resolve_color(n, dark~) {
        Some(c) => return flatten(c, under)
        None => ()
      }
    }
    fb
  }
  {
    canvas: pick(["background", "canvas"], fallback.canvas),
    surface: pick(["card", "surface", "background"], fallback.surface),
    panel: pick(["panel", "secondary", "elevated"], fallback.panel),
    raised: pick(["elevated", "popover", "secondary"], fallback.raised),
    label: pick(["foreground", "label"], fallback.label),
    muted: pick(["muted-foreground", "muted"], fallback.muted),
    accent: pick(["primary", "accent"], fallback.accent),
    inactive_accent: pick(
      ["inactive-accent", "muted-foreground"],
      fallback.inactive_accent,
    ),
    on_accent: pick(["primary-foreground", "on-accent"], fallback.on_accent),
    border: pick(["border", "line"], fallback.border),
    danger: pick(["destructive", "danger"], fallback.danger),
    success: pick(["success"], fallback.success),
  }
}

///|
fn playground_apply_locale(locale_id : String, dir_id : String) -> L10nCatalog {
  let cat = playground_locale_catalog_dir(locale_id, dir_id)
  set_app_locale(cat)
  cat
}

///|
pub fn initial_playground_model() -> PlaygroundModel {
  let dt_cols = @state.TableColumns::new([
    @state.ColumnSpec::new("widget", "Widget", pin=Left, sortable=true),
    @state.ColumnSpec::new("tier", "Tier", pin=Center, sortable=true),
    @state.ColumnSpec::new("notes", "Notes", pin=Center, grow=1.0),
  ])
  let sidebar_state = @state.SidebarShellState::new(
    [
      @state.SidebarSection::new("core", "Core Kit", [
        @state.SidebarItem::new("buttons", "Buttons"),
        @state.SidebarItem::new("inputs", "Inputs"),
      ]),
      @state.SidebarSection::new("pro", "Pro Kit", [
        @state.SidebarItem::new("table", "DataTable"),
        @state.SidebarItem::new("tree", "TreeView"),
      ]),
    ],
    selected_id="table",
  )
  let cmd_state = @state.CommandPaletteState::new([
    @state.CommandItem::new(
      "open-dt",
      "Inspect DataTable",
      group="Pro",
      shortcut="Cmd+1",
    ),
    @state.CommandItem::new(
      "toggle-theme",
      "Toggle Color Scheme",
      group="View",
      shortcut="Cmd+T",
    ),
    @state.CommandItem::new(
      "open-code",
      "Show CodeView",
      group="Editor",
      shortcut="Cmd+2",
    ),
  ])
  let combo_state = @state.ComboboxState::new(
    [
      @state.SelectOption::new("mbt", "MoonBit"),
      @state.SelectOption::new("holt", "Holt UI"),
      @state.SelectOption::new("taffy", "Taffy Layout"),
    ],
    selected=["mbt"],
  )
  let token_state = @state.ComboboxState::new(
    [
      @state.SelectOption::new("native", "Native"),
      @state.SelectOption::new("js", "JS"),
      @state.SelectOption::new("pro", "Phase 8 Pro"),
    ],
    selected=["native", "js"],
    multiple=true,
  )
  let apps_items : Array[@state.SidebarItem] = []
  for p in deep_pages_in_group(Apps) {
    apps_items.push(@state.SidebarItem::new(p.id, p.name, badge=p.badge))
  }
  // Elements: kit parts as subheading rows + verify arenas kept visible.
  let elements_items : Array[@state.SidebarItem] = []
  elements_items.push(
    @state.SidebarItem::new("_h-kit", "Kit parts", disabled=true),
  )
  elements_items.push(
    @state.SidebarItem::new("All", "All", badge="\{count_in_category(None)}"),
  )
  for cat in all_categories() {
    let cname = category_name(cat)
    elements_items.push(
      @state.SidebarItem::new(
        cname,
        cname,
        badge="\{count_in_category(Some(cat))}",
      ),
    )
  }
  elements_items.push(
    @state.SidebarItem::new("_h-verify", "Verify arenas", disabled=true),
  )
  for p in deep_pages_in_group(Elements) {
    elements_items.push(@state.SidebarItem::new(p.id, p.name, badge=p.badge))
  }
  let styling_items : Array[@state.SidebarItem] = []
  for p in deep_pages_in_group(Styling) {
    styling_items.push(@state.SidebarItem::new(p.id, p.name, badge=p.badge))
  }
  let motion_items : Array[@state.SidebarItem] = []
  for p in deep_pages_in_group(Motion) {
    motion_items.push(@state.SidebarItem::new(p.id, p.name, badge=p.badge))
  }
  let platform_items : Array[@state.SidebarItem] = []
  for p in deep_pages_in_group(Platform) {
    platform_items.push(@state.SidebarItem::new(p.id, p.name, badge=p.badge))
  }
  // Gallery group order: Apps → Elements → Styling → Motion → Platform
  let nav_sidebar = @state.SidebarShellState::new(
    [
      @state.SidebarSection::new("apps", "Apps", apps_items, collapsible=true),
      @state.SidebarSection::new(
        "elements",
        "Elements",
        elements_items,
        collapsible=true,
      ),
      @state.SidebarSection::new(
        "styling",
        "Styling",
        styling_items,
        collapsible=true,
      ),
      @state.SidebarSection::new(
        "motion",
        "Motion",
        motion_items,
        collapsible=true,
      ),
      @state.SidebarSection::new(
        "platform",
        "Platform",
        platform_items,
        collapsible=true,
      ),
    ],
    selected_id="Actions",
    mode=@state.SidebarMode::Auto,
    width=216.0,
    min_width=180.0,
    max_width=280.0,
  )
  let form_field = @form.Field::new("ada@engine.org", name="email")
  let _ = @router.RouteEntry::new("home", "root")
  @theme.set_app_appearance_dark(false)
  @theme.set_app_design_system(
    playground_design_with_palette("default", "indigo"),
  )
  set_app_locale(playground_locale_catalog_dir("en", "ltr"))
  {
    selected_demo: "text",
    query: "",
    dark_mode: false,
    hud_visible: false,
    sig_hud_visible: @components.owned_signal(false),
    sig_settings_open: @components.owned_signal(false),
    design_id: "default",
    sig_design: @components.owned_signal("default"),
    locale_id: "en",
    sig_locale: @components.owned_signal("en"),
    dir_id: "ltr",
    sig_dir: @components.owned_signal("ltr"),
    palette_id: "indigo",
    sig_palette: @components.owned_signal("indigo"),
    stepper_val: 2,
    switch_on: true,
    ptr_refreshing: false,
    rating_val: 3,
    dots_page: 1,
    modal_open: false,
    active_tab: 0,
    draft_note: "",
    events: [],
    sig_events: @components.owned_signal([]),
    sig_chip: @components.owned_signal(true),
    sig_select_open: @components.owned_signal(false),
    sig_popup_idx: @components.owned_signal(0),
    sig_switch: @components.owned_signal(true),
    sig_checkbox: @components.owned_signal(true),
    sig_radio: @components.owned_signal("balanced"),
    sig_toggle_single: @components.owned_signal(["notes"]),
    sig_toggle_multi: @components.owned_signal(["bold", "code"]),
    sig_page: @components.owned_signal(5),
    sig_tab: @components.owned_signal(0),
    sig_stepper: @components.owned_signal(2),
    sig_segmented: @components.owned_signal("week"),
    sig_select: @components.owned_signal("mbt"),
    sig_slider: @components.owned_signal(65.0),
    sig_text_area: @components.owned_signal("Analytical Engine notes."),
    sig_date: @components.owned_signal(@state.CalDate::new(2026, 11, 25)),
    sig_time: @components.owned_signal(@state.TimeOfDay::new(14, 30)),
    sig_color: @components.owned_signal(0x3b82f6U),
    sig_toast: @components.owned_signal(false),
    sig_menu: @components.owned_signal(false),
    sig_ctx_menu: @components.owned_signal(false),
    sig_popover: @components.owned_signal(false),
    sig_hover_card: @components.owned_signal(false),
    sig_tooltip: @components.owned_signal(false),
    sig_modal: @components.owned_signal(false),
    sig_cmd_open: @components.owned_signal(false),
    sig_shortcut_open: @components.owned_signal(false),
    sig_accordion: @components.owned_signal(false),
    sig_tree_sel: @components.owned_signal(Some("dt")),
    sig_tree_expanded: @components.owned_signal(["app", "kit"]),
    sig_dock: @components.owned_signal(
      @state.DockAreaState::new(
        @state.DockPanelState::tabs(["Inspector", "Console"]),
        left_dock=Some({
          panel: @state.DockPanelState::leaf("Files"),
          placement: @state.DockPlacement::parse("left"),
          size: 180.0,
          open: true,
        }),
        right_dock=Some({
          panel: @state.DockPanelState::leaf("Outline"),
          placement: @state.DockPlacement::parse("right"),
          size: 160.0,
          open: true,
        }),
        bottom_dock=Some({
          panel: @state.DockPanelState::leaf("Terminal"),
          placement: @state.DockPlacement::parse("bottom"),
          size: 96.0,
          open: true,
        }),
      ),
    ),
    sig_split_px: @components.owned_signal(220.0),
    sig_lazy_grid_cols: @components.owned_signal(3),
    sig_lazy_grid_scroll: @components.owned_signal(0.0),
    sig_reorder_items: @components.owned_signal([
      "Pinned Header (locked)", "Canvas Renderer", "Taffy Layout Engine", "Fabric VirtualList",
      "Overlay Stack",
    ]),
    form_field,
    combo_state,
    token_state,
    otp_state: @state.OtpState::new(length=6),
    cmd_state,
    sidebar_state,
    nav_sidebar,
    sig_nav_drawer: @components.owned_signal(false),
    table_cols: dt_cols,
    table_sel: @state.TableSelectionState::new(
      mode=@state.SelectionMode::Row,
      rows=3,
      cols=3,
    ),
    rich_text_val: "**Holt** rich text specimen on *native and js*.",
    sig_obj_expanded: @components.owned_signal(["$", "$.phase8"]),
    sig_sheet_open: @components.owned_signal(false),
    sig_sheet_side: @components.owned_signal(@components.SheetSide::Right),
    sig_alert_open: @components.owned_signal(false),
    sig_secure_val: @components.owned_signal("holt-secret-42"),
    sig_number_val: @components.owned_signal(25.0),
    sig_collapsible_open: @components.owned_signal(false),
    sig_carousel_idx: @components.owned_signal(0),
    sig_menubar_active: @components.owned_signal(""),
    sig_emoji_selected: @components.owned_signal("🚀"),
    sig_terminal_lines: @components.owned_signal([
      @components.TerminalLine::new(
        "holt/runtime v0.12.0 ready (native+js)",
        tone=Info,
      ),
      @components.TerminalLine::new(
        "soak gate: topo_slots Δ0, unowned_live_signals=0",
        tone=Success,
      ),
      @components.TerminalLine::new(
        "cache: warm (91 kit specimens + gallery shell)",
        tone=Warn,
      ),
      @components.TerminalLine::new(
        "probe stderr: simulated warning trace",
        tone=Error,
      ),
      @components.TerminalLine::new(
        "type 'help', 'status', or 'clear' below",
        tone=Dim,
      ),
    ]),
    rich_editor_ctrl: @editor.RichEditorController::from_markdown(
      "# RichEditorViewport\n\nLive **inline** spans with IME composition hooks and undo/redo.",
      viewport_width=420.0,
      line_height=20.0,
    ),
    lab: LabState::new(),
  }
}

///|
pub fn update_playground(
  ctx : @effect_ui.UpdateCtx[
    Unit,
    PlaygroundModel,
    PlaygroundMsg,
    @effect_ui.NoEnv,
  ],
  msg : PlaygroundMsg,
) -> @effect_ui.UpdateStep[PlaygroundModel, PlaygroundMsg, @effect_ui.NoEnv] {
  let model = ctx.model()
  match msg {
    SelectDemo(id) =>
      ctx.set({ ..model, selected_demo: id, query: model.query, })
    SetQuery(q) => ctx.set({ ..model, query: q, })
    ToggleTheme => {
      let next_dark = !model.dark_mode
      @theme.set_app_appearance_dark(next_dark)
      let label = if next_dark { "Theme: dark" } else { "Theme: light" }
      ctx.set({
        ..model,
        dark_mode: next_dark,
        events: append_event_log(model.events, label),
      })
    }
    ToggleHud => {
      let next_hud = !model.hud_visible
      ignore(model.sig_hud_visible.set(next_hud))
      let label = if next_hud { "HUD: on" } else { "HUD: off" }
      model.log_event(label)
      ctx.set({
        ..model,
        hud_visible: next_hud,
        events: append_event_log(model.events, label),
      })
    }
    LogEvent(ev) => {
      model.log_event(ev)
      ctx.set({ ..model, events: append_event_log(model.events, ev), })
    }
    StepCount(delta) => {
      let raw = model.stepper_val + delta
      let clamped = if raw < 1 { 1 } else if raw > 8 { 8 } else { raw }
      ignore(model.sig_stepper.set(clamped))
      model.log_event("Copies: \{clamped}")
      ctx.set({
        ..model,
        stepper_val: clamped,
        events: append_event_log(model.events, "Copies: \{clamped}"),
      })
    }
    SetStepper(v) => {
      let clamped = if v < 0 { 0 } else if v > 12 { 12 } else { v }
      ignore(model.sig_stepper.set(clamped))
      model.log_event("Kit Stepper: \{clamped}")
      ctx.set({
        ..model,
        stepper_val: clamped,
        events: append_event_log(model.events, "Kit Stepper: \{clamped}"),
      })
    }
    ToggleSwitch => {
      let next_on = !model.switch_on
      ignore(model.sig_switch.set(next_on))
      let ev_lbl = if next_on { "Switch: on" } else { "Switch: off" }
      model.log_event(ev_lbl)
      ctx.set({
        ..model,
        switch_on: next_on,
        events: append_event_log(model.events, ev_lbl),
      })
    }
    SetPtrRefreshing(on) => {
      let ev_lbl = if on {
        "PullToRefresh: refreshing"
      } else {
        "PullToRefresh: done"
      }
      model.log_event(ev_lbl)
      ctx.set({
        ..model,
        ptr_refreshing: on,
        events: append_event_log(model.events, ev_lbl),
      })
    }
    SetRating(v) => {
      let ev_lbl = "Rating: \{v}"
      model.log_event(ev_lbl)
      ctx.set({
        ..model,
        rating_val: v,
        events: append_event_log(model.events, ev_lbl),
      })
    }
    SetDotsPage(p) => {
      let ev_lbl = "PageIndicator: \{p}"
      model.log_event(ev_lbl)
      ctx.set({
        ..model,
        dots_page: p,
        events: append_event_log(model.events, ev_lbl),
      })
    }
    ToggleModal(open) => {
      ignore(model.sig_modal.set(open))
      ctx.set({ ..model, modal_open: open, })
    }
    SelectTab(tab_idx) => {
      ignore(model.sig_tab.set(tab_idx))
      ctx.set({ ..model, active_tab: tab_idx, })
    }
    SetDraftNote(txt) => ctx.set({ ..model, draft_note: txt, })
    ToggleToast(open) => {
      ignore(model.sig_toast.set(open))
      ctx.set({
        ..model,
        events: append_event_log(
          model.events,
          if open {
            "Toast: shown"
          } else {
            "Toast: hidden"
          },
        ),
      })
    }
    ToggleCommandPalette(open) => {
      ignore(model.sig_cmd_open.set(open))
      ctx.set({
        ..model,
        events: append_event_log(
          model.events,
          if open {
            "Palette: open"
          } else {
            "Palette: closed"
          },
        ),
      })
    }
    ToggleShortcutSheet(open) => {
      ignore(model.sig_shortcut_open.set(open))
      ctx.set({
        ..model,
        events: append_event_log(
          model.events,
          if open {
            "Shortcuts: open"
          } else {
            "Shortcuts: closed"
          },
        ),
      })
    }
    SetRichText(txt) => ctx.set({ ..model, rich_text_val: txt, })
    SelectDesign(ds) => {
      let norm_id = match ds {
        "shadcn" | "@holt/shadcn" | "@ui-kit/shadcn" => "shadcn"
        "8bit" | "@holt/8bit" | "@ui-kit/8bit" => "8bit"
        "cartridge" | "@holt/cartridge" | "@ui-kit/cartridge" => "cartridge"
        "tokyo90s" | "@holt/tokyo90s" | "@ui-kit/tokyo90s" => "tokyo90s"
        "material3" | "@holt/material3" | "@ui-kit/material3" => "material3"
        "apple-hig" | "@holt/apple-hig" | "@ui-kit/apple-hig" => "apple-hig"
        "winui3" | "@holt/winui3" | "@ui-kit/winui3" => "winui3"
        _ => "default"
      }
      ignore(model.sig_design.set(norm_id))
      let spec = playground_design_with_palette(norm_id, model.palette_id)
      @theme.set_app_design_system(spec)
      ctx.set({
        ..model,
        design_id: norm_id,
        events: append_event_log(model.events, "Design: " + norm_id),
      })
    }
    SelectLocale(loc) => {
      // Language switch also snaps direction to the catalog default (AR→RTL, else LTR).
      let auto_dir = match loc.trim().to_owned().to_lower() {
        "ar" | "ar-sa" => "rtl"
        _ => "ltr"
      }
      ignore(model.sig_dir.set(auto_dir))
      let cat = playground_apply_locale(loc, auto_dir)
      let dir_str = if cat.is_rtl() { "RTL" } else { "LTR" }
      ignore(model.sig_locale.set(cat.locale()))
      let ev = cat.t_fmt("playground.locale_switched", [
        ("locale", cat.locale()),
        ("dir", dir_str),
      ])
      model.log_event(ev)
      ctx.set({
        ..model,
        locale_id: cat.locale(),
        dir_id: auto_dir,
        events: append_event_log(model.events, ev),
      })
    }
    SelectDir(dir) => {
      let norm = match dir.trim().to_owned().to_lower() {
        "rtl" => "rtl"
        _ => "ltr"
      }
      ignore(model.sig_dir.set(norm))
      let cat = playground_apply_locale(model.locale_id, norm)
      let ev = "Dir: " + (if cat.is_rtl() { "RTL" } else { "LTR" })
      model.log_event(ev)
      ctx.set({
        ..model,
        dir_id: norm,
        events: append_event_log(model.events, ev),
      })
    }
    SelectPalette(pid) => {
      let norm = match pid.trim().to_owned().to_lower() {
        "crimson" => "crimson"
        "emerald" => "emerald"
        _ => "indigo"
      }
      ignore(model.sig_palette.set(norm))
      let spec = playground_design_with_palette(model.design_id, norm)
      @theme.set_app_design_system(spec)
      let ev = "ColorOnlyThemePass: " + norm
      model.log_event(ev)
      ctx.set({
        ..model,
        palette_id: norm,
        events: append_event_log(model.events, ev),
      })
    }
  }
}

///|
pub fn view_playground(
  model : PlaygroundModel,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let scheme : @theme.ResolvedScheme = if model.dark_mode {
      Dark
    } else {
      Light
    }
    let family : @theme.ThemeFamily = match model.design_id {
      "shadcn" => Neutral
      "8bit" | "tokyo90s" => Synth
      _ => Apple
    }
    let active_design = playground_design_with_palette(
      model.design_id,
      model.palette_id,
    )
    let pal = playground_semantic_palette(
      active_design,
      @theme.resolve_palette(family, scheme),
      model.dark_mode,
    )
    let demos = filter_demos(model.query)
    let active = match find_demo(model.selected_demo) {
      Some(d) => d
      None =>
        match find_demo("text") {
          Some(d) => d
          None =>
            {
              id: "text",
              name: "Text",
              detail: "",
              group: Elements,
              part: "Primitives",
              icon: "type",
              status: Ready,
            }
        }
    }

    fn demo_row(d : DemoEntry) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
      let selected = d.id == model.selected_demo
      let badge = demo_status_label(d.status)
      // Rail row: compact, readable; selected = raised surface pill.
      let label_cls = if selected {
        "text-[13] font-medium truncate flex-1 min-w-0 text-label"
      } else {
        "text-[13] font-normal truncate flex-1 min-w-0 text-label"
      }
      let row_children : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = [
        @components.icon_by_name(
          d.icon,
          size=15.0,
          palette=Some(pal),
          fallback=@icons.IconId::Layers,
          id="nav-icon-" + d.id,
        ),
        @view.label(d.name, class=label_cls),
      ]
      if badge != "" {
        row_children.push(
          @view.label(badge, class="text-[10px] text-muted shrink-0"),
        )
      }
      let row_cls = "mx-2 h-[30] px-2.5 rounded-(--radius-control) flex-row items-center gap-2.5 shrink-0 " +
        (if selected {
          "bg-surface border border-line shadow-(--shadow-control)"
        } else {
          "bg-transparent border border-transparent hover:bg-hover"
        })
      ui_pressable(
        id="nav-" + d.id,
        class=row_cls,
        on_click=Some(fn() { dispatch(SelectDemo(d.id)) }),
        children=row_children,
      )
    }

    fn part_heading(
      label : String,
    ) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
      // Part label under ELEMENTS — quieter than group caps, stronger than rows.
      @view.label(
        label,
        class="text-[11] font-semibold text-muted tracking-wide px-5 pt-3 pb-1",
      )
    }

    // Search well — raised on the sidebar rail.
    let rail_kids : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = [
      @view.hstack(
        class="mx-3 mb-2.5 h-[32] px-2.5 rounded-(--radius-control) bg-surface border border-input shadow-(--shadow-control) items-center gap-2 shrink-0",
        [
          @components.icon_by_name(
            "search",
            size=14.0,
            palette=Some(pal),
            fallback=@icons.IconId::Search,
            id="gallery-search-icon",
          ),
          ui_input(
            value=model.query,
            placeholder="Search demos",
            class="flex-1 min-w-0 h-[30] px-0 bg-transparent text-label text-[13] border-0",
            id="gallery-search",
            on_input=Some(fn(v) { dispatch(SetQuery(v)) }),
          ),
        ],
      ),
    ]

    // Build sections in gallery order; Elements expands parts as subheadings.
    for g in all_top_groups() {
      let group_demos = if model.query.trim() == "" {
        demos_in_group(g)
      } else {
        let out : Array[DemoEntry] = []
        for d in demos {
          if d.group == g {
            out.push(d)
          }
        }
        out
      }
      if group_demos.length() == 0 {
        continue
      }
      rail_kids.push(
        @view.label(
          top_group_name(g).to_upper(),
          class="text-[10] font-semibold text-muted tracking-wider px-5 pt-4 pb-1",
        ),
      )
      if g == Elements {
        let mut last_part = ""
        for d in group_demos {
          if d.part != last_part {
            last_part = d.part
            rail_kids.push(part_heading(d.part))
          }
          rail_kids.push(demo_row(d))
        }
      } else {
        for d in group_demos {
          rail_kids.push(demo_row(d))
        }
      }
    }

    // Compact gallery chrome: locale / skin in the rail footer, palettes + extras in a gear popover.
    let settings_popover = @components.popover(
      ctx,
      open_sig=model.sig_settings_open,
      trigger=@components.button(
        ctx,
        "⚙",
        variant="ghost",
        size="sm",
        on_press=fn(_) { ignore(model.sig_settings_open.update(fn(o) { !o })) },
        testid="gallery-settings-btn",
      ),
      placement=@components.OverlaySide::Top,
      align=@components.OverlayAlign::End,
      id="gallery-settings-popover",
      content_key=playground_msg_key,
      content={
        let snap = read_hud_snapshot(model)
        @view.vstack(class="w-64 gap-2", [
          @view.label(
            "Gallery Settings",
            class="text-sm font-semibold tracking-tight text-label",
          ),
          @view.label(
            "\{snap.theme_label} · \{snap.dir_label} · \{model.palette_id}",
            class="text-[11] font-mono text-muted",
          ),
          @view.label(
            "Palette",
            class="text-[11] font-semibold text-muted tracking-wide",
          ),
          @components.segmented_control(
            ctx,
            [
              ("indigo", "Indigo"),
              ("crimson", "Crimson"),
              ("emerald", "Emerald"),
            ],
            model.sig_palette,
            on_change=fn(v) { dispatch(SelectPalette(v)) },
            id="gallery-palette-switch",
          ),
          @view.hstack(class="gap-1.5 flex-wrap", [
            @components.button(
              ctx,
              if model.hud_visible {
                "Hide HUD"
              } else {
                "Show HUD"
              },
              variant=if model.hud_visible { "primary" } else { "secondary" },
              size="sm",
              on_press=fn(_) { dispatch(ToggleHud) },
              testid="settings-hud-toggle",
            ),
            @components.button(
              ctx,
              if model.dark_mode {
                "Light"
              } else {
                "Dark"
              },
              variant="secondary",
              size="sm",
              on_press=fn(_) { dispatch(ToggleTheme) },
              testid="settings-theme-toggle",
            ),
          ]),
          @view.label(
            "Slots: \{snap.topo_slots} · Live: \{snap.active_nodes} · Evals: \{snap.evaluations}",
            class="text-[10px] font-mono text-muted",
          ),
        ])
      },
    )

    let chrome_footer = @view.vstack(
      testid="gallery-chrome-footer",
      class="w-full shrink-0 px-3 pt-3 pb-1 mt-1 border-t border-line gap-2",
      [
        @view.label(
          "Language",
          class="text-[10] font-semibold text-muted tracking-wide uppercase",
        ),
        @components.segmented_control(
          ctx,
          [("en", "EN"), ("zh-CN", "中文"), ("ar", "AR")],
          model.sig_locale,
          on_change=fn(v) { dispatch(SelectLocale(v)) },
          id="gallery-locale-switch",
        ),
        @view.label(
          "Direction",
          class="text-[10] font-semibold text-muted tracking-wide uppercase",
        ),
        @components.segmented_control(
          ctx,
          [("ltr", "LTR"), ("rtl", "RTL")],
          model.sig_dir,
          on_change=fn(v) { dispatch(SelectDir(v)) },
          id="gallery-dir-switch",
        ),
        @view.label(
          "Skin",
          class="text-[10] font-semibold text-muted tracking-wide uppercase",
        ),
        @components.segmented_control(
          ctx,
          [("default", "Default"), ("shadcn", "Shadcn"), ("8bit", "8-bit")],
          model.sig_design,
          on_change=fn(v) { dispatch(SelectDesign(v)) },
          id="gallery-ds-switch",
        ),
        @components.segmented_control(
          ctx,
          [("cartridge", "Cartridge"), ("tokyo90s", "Tokyo")],
          model.sig_design,
          on_change=fn(v) { dispatch(SelectDesign(v)) },
          id="gallery-sig-switch-a",
        ),
        @components.segmented_control(
          ctx,
          [("material3", "M3"), ("apple-hig", "HIG"), ("winui3", "WinUI")],
          model.sig_design,
          on_change=fn(v) { dispatch(SelectDesign(v)) },
          id="gallery-sig-switch-b",
        ),
        @view.hstack(class="items-center justify-between gap-1", [
          @components.button(
            ctx,
            if model.hud_visible {
              "HUD On"
            } else {
              "HUD"
            },
            variant=if model.hud_visible { "primary" } else { "ghost" },
            size="sm",
            on_press=fn(_) { dispatch(ToggleHud) },
            testid="gallery-hud-btn",
          ),
          settings_popover,
        ]),
      ],
    )

    // min-h-0 so flex-1 Scroll shrinks and the footer does not cover the last rail items.
    // Distinctive Language / Direction / Skin footer stays fused below the rail.
    let sidebar_bg = if model.design_id == "8bit" ||
      model.design_id == "tokyo90s" {
      "bg-elevated"
    } else {
      "bg-sidebar"
    }
    let sidebar = @view.vstack(
      testid="gallery-sidebar",
      class="w-[240] h-full shrink-0 border-r border-line \{sidebar_bg} pt-10 pb-2 gap-0 overflow-hidden flex-col",
      [
        @view.hstack(
          class="items-center justify-between mb-2.5 px-3.5 shrink-0",
          [
            @view.label(
              "Gallery",
              class="text-sm font-semibold tracking-tight text-label",
            ),
            @components.button(
              ctx,
              if model.dark_mode {
                "Light"
              } else {
                "Dark"
              },
              variant="ghost",
              size="sm",
              on_press=fn(_) { dispatch(ToggleTheme) },
              testid="gallery-theme-toggle",
            ),
          ],
        ),
        @view.scroll(
          testid="gallery-sidebar-scroll",
          class="w-full flex-1 min-h-0",
          [@view.vstack(class="w-full gap-0 pb-3 pr-3.5", rail_kids)],
        ),
        chrome_footer,
      ],
    )

    let content = match active.id {
      "text" => text_demo_page(model, pal, dispatch)
      "button" => button_demo_page(model, pal, dispatch)
      "image" => image_demo_page(model, pal, dispatch)
      "scroll" => scroll_demo_page(model, pal, dispatch)
      "link" => link_demo_page(model, pal, dispatch)
      "toggle" => toggle_demo_page(model, pal, dispatch)
      "input" => input_demo_page(model, pal, dispatch)
      "switch" | "checkbox" | "radio" => switch_demo_page(model, pal, dispatch)
      "list" => list_demo_page(model, pal, dispatch)
      "toolbar" => toolbar_demo_page(model, pal, dispatch)
      "command" => command_demo_page(model, pal, dispatch)
      "tabs" => tabs_demo_page(model, pal, dispatch)
      "split-view" => split_view_demo_page(model, pal, dispatch)
      "pagination" => pagination_demo_page(model, pal, dispatch)
      "accordion" => accordion_demo_page(model, pal, dispatch)
      "carousel" => carousel_demo_page(model, pal, dispatch)
      "avatar" => avatar_demo_page(model, pal, dispatch)
      "tooltip" => tooltip_demo_page(model, pal, dispatch)
      "overlays" | "overlay" => overlays_demo_page(model, pal, dispatch)
      "popover" => popover_demo_page(model, pal, dispatch)
      "toast" => toast_demo_page(model, pal, dispatch)
      "menu" => menu_demo_page(model, pal, dispatch)
      "sheet" => sheet_demo_page(model, pal, dispatch)
      "hover-card" => hover_card_demo_page(model, pal, dispatch)
      "canvas" => canvas_demo_page(model, pal, dispatch)
      "webview" => webview_demo_page(model, pal, dispatch)
      "otp-input" => otp_input_demo_page(model, pal, dispatch)
      "date-picker" => date_picker_demo_page(model, pal, dispatch)
      "color-picker" => color_picker_demo_page(model, pal, dispatch)
      "emoji-picker" => emoji_picker_demo_page(model, pal, dispatch)
      "plot" => plot_demo_page(model, pal, dispatch)
      "diff-view" => diff_view_demo_page(model, pal, dispatch)
      "text-view" => text_view_demo_page(model, pal, dispatch)
      "standard" => standard_demo_page(model, pal, dispatch)
      "number-input" => number_input_demo_page(model, pal, dispatch)
      "styles" => styles_demo_page(model, pal, dispatch)
      "tailwind" => tailwind_demo_page(model, pal, dispatch)
      "terminal" => terminal_demo_page(model, pal, dispatch)
      "empty-state" => empty_state_demo_page(model, pal, dispatch)
      "object-inspector" => object_inspector_demo_page(model, pal, dispatch)
      "editor" => editor_demo_page(model, pal, dispatch)
      "rich-editor" => rich_editor_demo_page(model, pal, dispatch)
      "animations" => animations_demo_page(model, pal, dispatch)
      "gestures" => gestures_demo_page(model, pal, dispatch)
      "physics" => physics_demo_page(model, pal, dispatch)
      "apple-platform" => apple_platform_demo_page(model, pal, dispatch)
      "system" => system_demo_page(model, pal, dispatch)
      "storage" => storage_demo_page(model, pal, dispatch)
      "keyboard" => keyboard_demo_page(model, pal, dispatch)
      "stocks" => stocks_demo_page(model, pal, dispatch)
      "block-editor" => block_editor_demo_page(model, pal, dispatch)
      "photos" => photos_demo_page(model, pal, dispatch)
      "chat" => chat_demo_page(model, pal, dispatch)
      "progress" => progress_demo_page(model, pal, dispatch)
      "slider" => slider_demo_page(model, pal, dispatch)
      "select" | "combobox" => select_demo_page(model, pal, dispatch)
      "collapsible" => collapsible_demo_page(model, pal, dispatch)
      "tree" => tree_demo_page(model, pal, dispatch)
      "data-table" => data_table_demo_page(model, pal, dispatch)
      "resizable" => resizable_demo_page(model, pal, dispatch)
      "dock" => dock_demo_page(model, pal, dispatch)
      "patterns" => patterns_demo_page(model, pal, dispatch)
      "video" => video_demo_page(model, pal, dispatch)
      "collapsing-header" => collapsing_header_demo_page(model, pal, dispatch)
      "nav-stack" => nav_stack_demo_page(model, pal, dispatch)
      _ =>
        match deep_page_id_for_demo(active.id) {
          Some(pid) =>
            match find_deep_page(pid) {
              Some(page) =>
                // One DemoHead (breadcrumb + title + detail) then the arena —
                // do not skip chrome now that deep_page_view no longer prints name/summary.
                gallery_demo_page(
                  top_group_name(active.group),
                  active.name,
                  active.detail,
                  [
                    gallery_body_block(
                      [deep_page_view(page, model, pal, dispatch)],
                      id="demo-deep-body",
                    ),
                  ],
                  id="demo-deep-page",
                )
              None =>
                gallery_gap_page(
                  top_group_name(active.group),
                  active.name,
                  active.detail,
                )
            }
          None =>
            match active.status {
              Gap =>
                gallery_gap_page(
                  top_group_name(active.group),
                  active.name,
                  active.detail,
                )
              Ready | Partial => {
                // Fallback: show matching kit specimens as cards when a dedicated page is not ready.
                let kit_ids = match active.id {
                  "link" => ["link-view"]
                  "toggle" => ["toggle-group", "segmented"]
                  "toolbar" => ["kit-toolbar", "toolbar", "title-bar"]
                  "list-rows" => ["list-section"]
                  "indicators" => ["meter", "rating", "page-indicator"]
                  "pull-to-refresh" => ["pull-to-refresh"]
                  "token-input" => ["token-input"]
                  "command" => ["command-palette"]
                  "input" => ["field", "text-area", "search", "secure-field"]
                  "switch" => ["switch"]
                  "checkbox" => ["checkbox"]
                  "radio" => ["radio"]
                  "slider" => ["slider"]
                  "select" => ["select"]
                  "combobox" => ["combobox"]
                  "image" => ["icon", "avatar"]
                  "canvas" => ["drawing-canvas", "lab-media-probe"]
                  "list" => ["lazy-grid", "reorder"]
                  "avatar" => ["avatar", "avatar-group"]
                  "progress" =>
                    ["progress", "progress-ring", "spinner", "status"]
                  "data-table" => ["data-table"]
                  "plot" => ["bars", "line-area", "pie-chart"]
                  "toast" => ["toast"]
                  "menu" => ["menu", "context-menu", "menubar"]
                  "popover" => ["popover"]
                  "tooltip" => ["tooltip"]
                  "sheet" => ["sheet-panel", "modal", "alert-dialog"]
                  "tabs" => ["tabs"]
                  "split-view" => ["split-view", "sidebar-shell"]
                  "tree" => ["tree-view"]
                  "terminal" => ["terminal-view"]
                  "empty-state" => ["empty-state"]
                  "object-inspector" => ["object-inspector"]
                  "editor" => ["rich-text"]
                  "rich-editor" => ["rich-editor-viewport"]
                  "text-view" => ["code-view", "markdown-view"]
                  "system" | "storage" | "standard" => ["lab-caps-probe"]
                  _ => []
                }
                let cards : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                let entries = entries_for_ids(kit_ids)
                if entries.length() == 0 {
                  cards.push(
                    gallery_card(
                      active.name,
                      active.detail,
                      [
                        @view.label(
                          "Dedicated page pending — slot is catalogued.",
                          class="text-[12] text-muted",
                        ),
                      ],
                      hug=true,
                    ),
                  )
                } else {
                  for e in entries {
                    cards.push(
                      gallery_card(
                        e.name,
                        e.summary,
                        // The card already shows name + summary.
                        [specimen_view(e, model, pal, dispatch, embed=true)],
                        id="card-" + e.id,
                        hug=true,
                      ),
                    )
                  }
                }
                gallery_demo_page(
                  top_group_name(active.group),
                  active.name,
                  active.detail,
                  cards,
                  id="demo-page-" + active.id,
                )
              }
            }
        }
    }

    @view.vstack(
      testid="playground-root",
      class="w-full h-full flex-col overflow-hidden bg-canvas",
      [
        @view.hstack(class="w-full flex-1 min-h-0 overflow-hidden", [
          sidebar,
          @view.vstack(
            class="flex-1 min-w-0 h-full overflow-hidden bg-canvas",
            [content, hud_overlay(model)],
          ),
        ]),
      ],
    )
  })
}

///|
pub fn category_from_name(name : String) -> Category? {
  match name.to_lower() {
    "primitives" | "primitive" => Some(Primitives)
    "actions" | "action" | "button" => Some(Actions)
    "inputs" | "input" | "choice" => Some(Inputs)
    "navigation" | "nav" | "layout" => Some(Navigation)
    "overlays" | "overlay" | "feedback" => Some(Overlays)
    "data" | "charts" | "display" => Some(Data)
    "documents" | "document" | "editor" | "chat" | "lab" | "workbench" =>
      Some(Documents)
    _ => None
  }
}

///|
fn _extract_query_param_unused(url : String, key : String) -> String? {
  let prefix = key + "="
  let mut q_start = -1
  let chars = url.to_array()
  for i in 0..<chars.length() {
    if chars[i] == '?' {
      q_start = i + 1
      break
    }
  }
  if q_start < 0 {
    return None
  }
  let query_str = url[q_start:].to_owned()
  for part in query_str.split("&") {
    let seg = part.to_owned()
    if seg.has_prefix(prefix) {
      let val = seg[prefix.length():].to_owned()
      let mut hash_idx = -1
      let vchars = val.to_array()
      for i in 0..<vchars.length() {
        if vchars[i] == '#' {
          hash_idx = i
          break
        }
      }
      return Some(if hash_idx >= 0 { val[:hash_idx].to_owned() } else { val })
    }
  }
  None
}

///|
pub fn resolve_boot_settings() -> Bool {
  let args = @env.args()
  for i in 0..<args.length() {
    let arg = args[i]
    if arg == "--settings" || arg == "--settings=1" || arg == "--settings=true" {
      return true
    } else if arg.has_prefix("--demo-open=") {
      let v = arg[12:].to_owned()
      if v == "settings" {
        return true
      }
    } else if arg == "--demo-open" && i + 1 < args.length() {
      if args[i + 1] == "settings" {
        return true
      }
    }
  }
  false
}

///|
pub fn resolve_boot_demo() -> String {
  let args = @env.args()
  for i in 0..<args.length() {
    let arg = args[i]
    if arg == "--demo" && i + 1 < args.length() {
      return args[i + 1]
    } else if arg.has_prefix("--demo=") {
      return arg[7:].to_owned()
    } else if arg == "--category" && i + 1 < args.length() {
      // back-compat: map old category names to a demo id
      match category_from_name(args[i + 1]) {
        Some(Actions) => return "button"
        Some(Primitives) => return "text"
        Some(Inputs) => return "input"
        Some(_) => return "text"
        None => ()
      }
    }
  }
  match @caps.env_var("HOLT_PLAYGROUND_DEMO") {
    Some(name) => return name
    None => ()
  }
  "text"
}

///|
pub fn resolve_boot_dark() -> Bool {
  let args = @env.args()
  for i in 0..<args.length() {
    let arg = args[i]
    if arg == "--dark" || arg == "--dark=1" || arg == "--dark=true" {
      return true
    } else if arg == "--appearance" && i + 1 < args.length() {
      if args[i + 1] == "dark" {
        return true
      }
    } else if arg == "--appearance=dark" {
      return true
    }
  }
  match @caps.env_var("HOLT_PLAYGROUND_DARK") {
    Some(v) => return v == "1" || v == "true" || v == "dark"
    None => ()
  }
  match @caps.env_var("HOLT_THEME") {
    Some(v) => v == "dark"
    None => false
  }
}

///|
pub fn resolve_boot_design() -> String {
  let args = @env.args()
  for i in 0..<args.length() {
    let arg = args[i]
    if arg == "--design" && i + 1 < args.length() {
      return args[i + 1]
    } else if arg.has_prefix("--design=") {
      return arg.clamped_view(start=9).to_owned()
    }
  }
  match @caps.env_var("HOLT_PLAYGROUND_DESIGN") {
    Some(name) if name.trim() != "" => return name
    _ => ()
  }
  "default"
}

///|
pub fn playground_comp_with(
  dark_mode~ : Bool = false,
  design_id~ : String = "default",
  initial_demo~ : String = "text",
  demo_open~ : String = "",
  settings_open~ : Bool = false,
) -> @effect_ui.UiComp[Unit, PlaygroundModel, PlaygroundMsg, @effect_ui.NoEnv] {
  let dispatch_ref : Ref[((PlaygroundMsg) -> Unit)?] = { val: None, }
  @effect_ui.unit_component(
    "UiPlayground",
    shares=[@components.app_kit_env_share()],
    init=fn(ctx) {
      let base = initial_playground_model()
      if settings_open {
        ignore(base.sig_settings_open.set(true))
      }
      let norm_id = match design_id.trim().to_owned().to_lower() {
        "shadcn" | "@holt/shadcn" | "@ui-kit/shadcn" => "shadcn"
        "8bit" | "@holt/8bit" | "@ui-kit/8bit" => "8bit"
        "cartridge" | "@holt/cartridge" | "@ui-kit/cartridge" => "cartridge"
        "tokyo90s" | "tokyo" | "@holt/tokyo90s" | "@ui-kit/tokyo90s" =>
          "tokyo90s"
        "material3" | "m3" | "@holt/material3" | "@ui-kit/material3" =>
          "material3"
        "apple-hig" | "hig" | "@holt/apple-hig" | "@ui-kit/apple-hig" =>
          "apple-hig"
        "winui3" | "winui" | "@holt/winui3" | "@ui-kit/winui3" => "winui3"
        _ => "default"
      }
      let spec = playground_design_with_palette(norm_id, base.palette_id)
      @theme.set_app_appearance_dark(dark_mode)
      ignore(@theme.set_app_design_system(spec))
      ignore(base.sig_design.set(norm_id))
      ignore(base.sig_palette.set(base.palette_id))
      ignore(base.sig_dir.set(base.dir_id))
      let _ = playground_apply_locale(base.locale_id, base.dir_id)
      let mut modal_open = base.modal_open
      match demo_open {
        "select" => ignore(ignore(base.sig_select_open.set(true)))
        "popover" => ignore(base.sig_popover.set(true))
        "modal" => {
          ignore(base.sig_modal.set(true))
          modal_open = true
        }
        _ => ()
      }
      let demo_id = if initial_demo.trim() == "" {
        "text"
      } else {
        initial_demo
      }
      base.nav_sidebar.set_selected_id(demo_id)
      ctx.set({
        ..base,
        selected_demo: demo_id,
        dark_mode,
        design_id: norm_id,
        modal_open,
      })
    },
    update=update_playground,
    view=fn(_ctx, model) {
      view_playground(model, fn(msg) {
        match dispatch_ref.val {
          Some(d) => d(msg)
          None => ()
        }
      })
    },
    subscriptions=fn(_) {
      [
        @effect_ui.sub_sync("pg-dispatch", fn(d) {
          dispatch_ref.val = Some(d)
          fn() { dispatch_ref.val = None }
        }),
      ]
    },
  )
}

///|
pub fn playground_comp() -> @effect_ui.UiComp[
  Unit,
  PlaygroundModel,
  PlaygroundMsg,
  @effect_ui.NoEnv,
] {
  playground_comp_with()
}

///|
pub fn app_preset(
  dark_mode~ : Bool = false,
  design_id~ : String = "default",
  initial_demo~ : String = "text",
  demo_open~ : String = "",
) -> @view.ViewNode[Unit, @view.NoEnv] {
  @effect_ui.ViewCtx::make(()).child(
    playground_comp_with(dark_mode~, design_id~, initial_demo~, demo_open~),
    (),
  )
}

///|
let gallery_comp_singleton : Ref[
  @effect_ui.UiComp[Unit, PlaygroundModel, PlaygroundMsg, @effect_ui.NoEnv]?,
] = { val: None, }

///|
pub fn gallery_app() -> @view.ViewNode[Unit, @view.NoEnv] {
  if is_stress_mode() {
    stress_app()
  } else {
    let comp = match gallery_comp_singleton.val {
      Some(c) => c
      None => {
        let c = playground_comp_with(
          dark_mode=resolve_boot_dark(),
          design_id=resolve_boot_design(),
          initial_demo=resolve_boot_demo(),
          settings_open=resolve_boot_settings(),
        )
        gallery_comp_singleton.val = Some(c)
        c
      }
    }
    @effect_ui.ViewCtx::make(()).child(comp, ())
  }
}
