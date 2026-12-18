///|
/// Specimen demo builders driven by pure `@tea` actions + `holt/app/kit`.

///|
pub(all) enum PlaygroundMsg {
  SelectDemo(String)
  SetQuery(String)
  ToggleTheme
  ToggleHud
  LogEvent(String)
  StepCount(Int32)
  SetStepper(Int32)
  ToggleSwitch
  SetPtrRefreshing(Bool)
  SetRating(Int32)
  SetDotsPage(Int32)
  ToggleModal(Bool)
  SelectTab(Int32)
  SetDraftNote(String)
  ToggleToast(Bool)
  ToggleCommandPalette(Bool)
  ToggleShortcutSheet(Bool)
  SetRichText(String)
  SelectDesign(String)
  SelectLocale(String)
  SelectDir(String)
  SelectPalette(String)
}

///|
pub(all) struct PlaygroundModel {
  selected_demo : String
  query : String
  dark_mode : Bool
  hud_visible : Bool
  sig_hud_visible : @view.Signal[Bool]
  sig_settings_open : @view.Signal[Bool]
  design_id : String
  sig_design : @view.Signal[String]
  locale_id : String
  sig_locale : @view.Signal[String]
  dir_id : String
  sig_dir : @view.Signal[String]
  palette_id : String
  sig_palette : @view.Signal[String]
  mut stepper_val : Int32
  mut switch_on : Bool
  modal_open : Bool
  ptr_refreshing : Bool
  rating_val : Int32
  dots_page : Int32
  active_tab : Int32
  draft_note : String
  events : Array[String]
  sig_events : @view.Signal[Array[String]]
  sig_chip : @view.Signal[Bool]
  sig_select_open : @view.Signal[Bool]
  sig_popup_idx : @view.Signal[Int32]
  // Live Phase 8 Pro widget signals & state controllers
  sig_switch : @view.Signal[Bool]
  sig_checkbox : @view.Signal[Bool]
  sig_radio : @view.Signal[String]
  sig_toggle_single : @view.Signal[Array[String]]
  sig_toggle_multi : @view.Signal[Array[String]]
  sig_page : @view.Signal[Int32]
  sig_tab : @view.Signal[Int32]
  sig_stepper : @view.Signal[Int32]
  sig_segmented : @view.Signal[String]
  sig_select : @view.Signal[String]
  sig_slider : @view.Signal[Double]
  sig_text_area : @view.Signal[String]
  sig_date : @view.Signal[@state.CalDate]
  sig_time : @view.Signal[@state.TimeOfDay]
  sig_color : @view.Signal[UInt32]
  sig_toast : @view.Signal[Bool]
  sig_menu : @view.Signal[Bool]
  sig_ctx_menu : @view.Signal[Bool]
  sig_popover : @view.Signal[Bool]
  sig_hover_card : @view.Signal[Bool]
  sig_tooltip : @view.Signal[Bool]
  sig_modal : @view.Signal[Bool]
  sig_cmd_open : @view.Signal[Bool]
  sig_shortcut_open : @view.Signal[Bool]
  sig_accordion : @view.Signal[Bool]
  sig_tree_sel : @view.Signal[String?]
  sig_tree_expanded : @view.Signal[Array[String]]
  sig_dock : @view.Signal[@state.DockAreaState]
  sig_split_px : @view.Signal[Double]
  sig_lazy_grid_cols : @view.Signal[Int32]
  sig_lazy_grid_scroll : @view.Signal[Double]
  sig_reorder_items : @view.Signal[Array[String]]
  form_field : @form.Field[String]
  combo_state : @state.ComboboxState
  token_state : @state.ComboboxState
  otp_state : @state.OtpState
  cmd_state : @state.CommandPaletteState
  sidebar_state : @state.SidebarShellState
  nav_sidebar : @state.SidebarShellState
  sig_nav_drawer : @view.Signal[Bool]
  table_cols : @state.TableColumns
  table_sel : @state.TableSelectionState
  rich_text_val : String
  sig_obj_expanded : @view.Signal[Array[String]]
  sig_sheet_open : @view.Signal[Bool]
  sig_sheet_side : @view.Signal[@components.SheetSide]
  sig_alert_open : @view.Signal[Bool]
  sig_secure_val : @view.Signal[String]
  sig_number_val : @view.Signal[Double]
  sig_collapsible_open : @view.Signal[Bool]
  sig_carousel_idx : @view.Signal[Int32]
  sig_menubar_active : @view.Signal[String]
  sig_emoji_selected : @view.Signal[String]
  sig_terminal_lines : @view.Signal[Array[@components.TerminalLine]]
  rich_editor_ctrl : @editor.RichEditorController
  lab : LabState
}

///|
pub fn PlaygroundModel::log_event(self : PlaygroundModel, ev : String) -> Unit {
  ignore(self.sig_events.update(fn(prev) { append_event_log(prev, ev) }))
}

///|
pub fn specimen_view(
  entry : Entry,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
  embed~ : Bool = false,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    let body = match entry.id {
      "button" =>
        @view.hstack(class="items-center gap-2 flex-wrap", [
          @components.button(
            ctx,
            "Save",
            variant="primary",
            on_press=fn(_) { dispatch(LogEvent("Button: Save")) },
            testid="demo-btn-save",
          ),
          @components.button(ctx, "Secondary", variant="secondary", on_press=fn(
            _,
          ) {
            dispatch(LogEvent("Button: Secondary"))
          }),
          @components.button(ctx, "Outline", variant="outline", on_press=fn(_) {
            dispatch(LogEvent("Button: Outline"))
          }),
          @components.button(ctx, "Ghost", variant="ghost", on_press=fn(_) {
            dispatch(LogEvent("Button: Ghost"))
          }),
          @components.button(ctx, "Delete", variant="destructive", on_press=fn(
            _,
          ) {
            dispatch(LogEvent("Button: Delete"))
          }),
          @native.button("Native Glass", bezel=Glass, on_click=fn() {
            dispatch(LogEvent("Button: Native Glass"))
          }),
          @native.button("Native Accent", bezel=Filled, on_click=fn() {
            dispatch(LogEvent("Button: Native Accent"))
          }),
        ])
      "icon-button" =>
        @view.hstack(class="items-center gap-2", [
          ui_pressable(
            id="demo-icon-btn-search",
            class=@theme.app_design_system().part_class(
              "button.root.secondary.sm",
              extra="w-8 px-0",
            ),
            on_click=Some(fn() { dispatch(LogEvent("IconBtn: search")) }),
            children=[
              @components.icon_by_name("search", size=15.0, palette=Some(pal)),
            ],
          ),
          ui_pressable(
            class=@theme.app_design_system().part_class(
              "button.root.outline.sm",
              extra="w-8 px-0",
            ),
            on_click=Some(fn() { dispatch(LogEvent("IconBtn: settings")) }),
            children=[
              @components.icon_by_name("settings", size=15.0, palette=Some(pal)),
            ],
          ),
          ui_pressable(
            class=@theme.app_design_system().part_class(
              "button.root.primary.sm",
              extra="w-8 px-0",
            ),
            on_click=Some(fn() { dispatch(LogEvent("IconBtn: plus")) }),
            children=[
              @components.icon_by_name(
                "plus",
                size=15.0,
                color=Some(pal.on_accent),
                palette=Some(pal),
              ),
            ],
          ),
          ui_pressable(
            class=@theme.app_design_system().part_class(
              "button.root.danger.sm",
              extra="w-8 px-0",
            ),
            on_click=Some(fn() { dispatch(LogEvent("IconBtn: trash")) }),
            children=[
              @components.icon_by_name(
                "trash",
                size=15.0,
                color=Some(0xFFFFFFFFU),
                palette=Some(pal),
              ),
            ],
          ),
        ])
      "copy-button" =>
        @components.button(
          ctx,
          "Copy Link",
          variant="secondary",
          size="sm",
          on_press=fn(_) { dispatch(LogEvent("Copied link")) },
          class="self-start",
          testid="demo-copy-btn",
        )
      "stepper" =>
        @view.vstack(class="gap-2 items-start", [
          @view.hstack(class="items-center gap-2", [
            @components.button(
              ctx,
              "-",
              size="sm",
              variant="secondary",
              on_press=fn(_) { dispatch(StepCount(-1)) },
              testid="demo-step-dec",
            ),
            @view.dyn_label(
              fn() { "\{model.sig_stepper.get()} copies" },
              testid="demo-step-val",
            )
            |> @view.with_class("text-[12] text-label font-semibold"),
            @components.button(
              ctx,
              "+",
              size="sm",
              variant="secondary",
              on_press=fn(_) { dispatch(StepCount(1)) },
              testid="demo-step-inc",
            ),
          ]),
          @components.stepper_control(
            ctx,
            model.sig_stepper,
            min=1,
            max=12,
            label="Kit Stepper",
            on_change=fn(v) { dispatch(SetStepper(v)) },
            id="demo-kit-stepper",
          ),
        ])
      "segmented" =>
        @view.hstack(class="items-center", [
          @components.segmented_control(
            ctx,
            [("day", "Day"), ("week", "Week"), ("month", "Month")],
            model.sig_segmented,
            on_change=fn(v) { dispatch(LogEvent("Segment: " + v)) },
            id="demo-segmented",
          ),
        ])
      "chip" =>
        @components.reactive_dyn(fn() {
          let on = model.sig_chip.get()
          @view.hstack(class="gap-2 flex-wrap items-center", [
            @components.chip(
              ctx,
              "Pinned",
              selected=on,
              on_press=fn() {
                ignore(model.sig_chip.set(true))
                dispatch(LogEvent("Chip: Pinned"))
              },
              testid="demo-chip-pin",
            ),
            @components.chip(ctx, "Archive", selected=!on, on_press=fn() {
              ignore(model.sig_chip.set(false))
              dispatch(LogEvent("Chip: Archive"))
            }),
          ])
        })
      "label" =>
        // flex-wrap + shrink-0 so "Danger notice" wraps instead of clipping the card edge
        @view.hstack(class="w-full flex-wrap gap-x-3 gap-y-1.5 items-center", [
          @view.label(
            "Primary Label",
            class="text-[12] font-bold text-label shrink-0",
          ),
          @view.label("Muted caption", class="text-[12] text-muted shrink-0"),
          @view.label(
            "Danger notice",
            class="text-[12] font-semibold text-danger shrink-0",
          ),
        ])
      "badge" =>
        @view.hstack(class="gap-2 flex-wrap items-center self-start", [
          @components.badge(ctx, label="Neutral", tone="neutral"),
          @components.badge(ctx, label="Info", tone="info"),
          @components.badge(ctx, label="Success", tone="success"),
          @components.badge(ctx, label="Warning", tone="warning"),
          @components.badge(ctx, label="Danger", tone="danger"),
        ])
      "avatar" =>
        @view.hstack(class="items-center gap-2.5 self-start", [
          @components.avatar(ctx, initials="AL"),
          @components.avatar(ctx, initials="GH", bg=0x059669U),
          @view.label("Ada Lovelace", class="text-[13] text-label"),
        ])
      "icon" =>
        @view.hstack(class="items-center gap-3", [
          @components.icon_view(
            @icons.IconId::Sparkles,
            size=18.0,
            palette=Some(pal),
          ),
          @components.icon_view(
            @icons.IconId::Terminal,
            size=18.0,
            palette=Some(pal),
          ),
          @components.icon_view(
            @icons.IconId::GitBranch,
            size=18.0,
            palette=Some(pal),
          ),
          @components.icon_by_name(
            "heart",
            size=18.0,
            palette=Some(pal),
            prefer_native_symbol=true,
          ),
        ])
      "kbd" =>
        @view.hstack(class="items-center gap-2", [
          @view.label(
            "Cmd",
            class="px-2.5 py-0.5 rounded bg-elevated border border-line text-[12] font-mono text-label",
          ),
          @view.label(
            "K",
            class="px-2.5 py-0.5 rounded bg-elevated border border-line text-[12] font-mono text-label",
          ),
          @view.label("Open Command Palette", class="text-[12] text-muted"),
        ])
      "card" =>
        @components.card(
          ctx,
          title="Analytical Engine",
          subtitle="Note G · 1843",
          content_key=playground_msg_key,
          children=[
            @view.label(
              "First published computer algorithm.",
              class="text-[12] text-muted",
            ),
          ],
        )
      "separator" => @components.divider()
      "skeleton" =>
        @view.vstack(class="gap-2", [
          @view.vstack(class="w-48 h-3 rounded bg-elevated", []),
          @view.vstack(class="w-32 h-3 rounded bg-elevated", []),
        ])
      "date-badge" =>
        @components.formatted_date_badge(
          "en-US",
          2026,
          11,
          25,
          id="demo-date-badge",
        )
      "switch" =>
        @view.vstack(class="gap-2 items-start", [
          // Ctx-mounted Switch: parts resolve from the active skin's design
          // (`switch_control` pins the Default parts, so a skin's thumb/track
          // overrides never applied and glass `bg-card` read as translucent).
          @view.hstack(class="items-center gap-2.5 px-2 py-1 self-start", [
            @components.switch(
              ctx,
              checked=model.sig_switch,
              on_change=fn(next, _source) {
                if next != model.switch_on {
                  dispatch(ToggleSwitch)
                }
              },
              testid="demo-kit-switch",
            ),
            @view.label("Notifications", class="text-sm text-foreground"),
          ]),
          @view.dyn_label(
            fn() {
              if model.sig_switch.get() {
                "Currently on"
              } else {
                "Currently off"
              }
            },
            testid="demo-switch-state",
          )
          |> @view.with_class("text-[12] text-muted"),
        ])
      "checkbox" =>
        @components.checkbox(
          ctx,
          label="Accept terms & conditions",
          checked_sig=model.sig_checkbox,
          on_change=fn(v) {
            dispatch(
              LogEvent(
                if v {
                  "Checkbox: checked"
                } else {
                  "Checkbox: unchecked"
                },
              ),
            )
          },
          id="demo-checkbox",
        )
      "radio" =>
        @components.radio_group(
          ctx,
          options=[
            ("fast", "Fast"),
            ("balanced", "Balanced"),
            ("accurate", "Accurate"),
          ],
          value_sig=model.sig_radio,
          direction="row",
          on_change=fn(v) { dispatch(LogEvent("Radio: " + v)) },
          id="demo-radio",
        )
      "toggle-group" =>
        @view.vstack(class="gap-2 items-start", [
          @components.toggle_group(
            ctx,
            items=[
              @components.ToggleItem::new("notes", "Notes"),
              @components.ToggleItem::new("proofs", "Proofs"),
              @components.ToggleItem::new("letters", "Letters"),
            ],
            selected_sig=model.sig_toggle_single,
            multiple=false,
            on_change=fn(vals) {
              dispatch(LogEvent("Toggle: " + vals.join(", ")))
            },
            id="demo-toggle-group",
          ),
          @components.toggle_group(
            ctx,
            items=[
              @components.ToggleItem::new("bold", "Bold"),
              @components.ToggleItem::new("italic", "Italic"),
              @components.ToggleItem::new("code", "Code"),
              @components.ToggleItem::new("locked", "Locked", disabled=true),
            ],
            selected_sig=model.sig_toggle_multi,
            multiple=true,
            on_change=fn(vals) {
              dispatch(LogEvent("ToggleMulti: " + vals.join(", ")))
            },
            id="demo-toggle-multi",
          ),
        ])
      "tabs" =>
        @view.vstack(class="gap-2", [
          @components.tabs_bar(
            [("a", "Overview"), ("b", "Inspect"), ("c", "Logs")],
            model.sig_tab,
            on_change=Some(fn(idx) { dispatch(SelectTab(idx)) }),
            id="demo-tabs-bar",
          ),
          @components.reactive_dyn(fn() {
            let (title, desc) = match model.sig_tab.get() {
              1 =>
                (
                  "Inspect", "Live node tree, computed Taffy rects, and FabricStyle tokens.",
                )
              2 =>
                (
                  "Logs", "Zero-VM Mode-3 event stream and layout audit diagnostics.",
                )
              _ =>
                (
                  "Overview", "Declarative pure-MoonBit tabs synced across native and Web.",
                )
            }
            @view.vstack(
              class="w-full p-2.5 rounded-(--radius-panel) bg-elevated border border-line gap-1",
              [
                @view.label(title, class="text-[12] font-bold text-label"),
                @view.label(desc, class="text-[12] text-muted"),
              ],
            )
          }),
        ])
      "select" =>
        @components.select_dropdown(
          [
            @state.SelectOption::new("mbt", "MoonBit", group="Lang"),
            @state.SelectOption::new("rs", "Rust", group="Lang"),
            @state.SelectOption::new("swift", "Swift", group="Lang"),
          ],
          model.sig_select,
          placeholder="Choose runtime",
          palette=Some(pal),
          open=Some(model.sig_select_open),
          on_change=Some(fn(v) { dispatch(LogEvent("Select: " + v)) }),
          id="demo-select",
        )
      "combobox" =>
        @components.combobox(
          ctx,
          state=model.combo_state,
          placeholder="Filter framework...",
          on_select=fn(v) { dispatch(LogEvent("Combo: " + v)) },
          id="demo-combobox",
        )
      "token-field" =>
        @components.token_field(
          model.token_state,
          placeholder="Add tags...",
          palette=Some(pal),
          id="demo-token-field",
        )
      "field" =>
        @view.vstack(class="w-[320] max-w-full gap-2.5 self-start", [
          @components.form_text_input(
            model.form_field,
            label="Email",
            placeholder="ada@engine.org",
            id="demo-form-field",
          ),
          @view.hstack(class="w-full gap-2 items-center", [
            ui_input(
              value=model.draft_note,
              placeholder="Write a quick note...",
              class="flex-1 min-w-0 h-[32] px-2.5 rounded-(--radius-control) bg-field border-(length:--border-w-control) border-input text-label text-[13] focus:border-accent",
              on_input=Some(fn(v) { dispatch(SetDraftNote(v)) }),
              on_submit=Some(fn(v) { dispatch(LogEvent("Submit: " + v)) }),
              id="demo-note-input",
            ),
            @components.button(ctx, "Save", size="sm", on_press=fn(_) {
              model.form_field.touch()
              dispatch(LogEvent("Field: " + model.form_field.peek()))
            }),
          ]),
        ])
      "composer" =>
        @view.hstack(class="w-full gap-2 items-center", [
          ui_input(
            value=model.draft_note,
            placeholder="Ask Holt assistant anything...",
            class="flex-1 min-h-[72] px-2.5 py-2 rounded-(--radius-panel) bg-field border-(length:--border-w-control) border-input text-label text-[13] focus:border-accent",
            on_input=Some(fn(v) { dispatch(SetDraftNote(v)) }),
            on_submit=Some(fn(v) {
              dispatch(LogEvent("Sent: " + v))
              dispatch(SetDraftNote(""))
            }),
            id="demo-composer-input",
          ),
          @components.button(
            ctx,
            "Send",
            size="sm",
            variant="primary",
            on_press=fn(_) {
              dispatch(LogEvent("Sent: " + model.draft_note))
              dispatch(SetDraftNote(""))
            },
            testid="demo-composer-send",
          ),
        ])
      "slider" =>
        // Styled (skin-drawn) and System (native, skin-tinted) realizations
        // share one signal: mixing them stays in sync.
        @view.vstack(class="gap-2", [
          @components.slider_bar(
            "Volume",
            model.sig_slider,
            min=0.0,
            max=100.0,
            step=5.0,
            on_change=Some(fn(v) {
              dispatch(LogEvent("Slider: \{v.round().to_int()}"))
            }),
            id="demo-slider",
          ),
          @components.slider_bar(
            "Native",
            model.sig_slider,
            min=0.0,
            max=100.0,
            step=5.0,
            native=true,
            on_change=Some(fn(v) {
              dispatch(LogEvent("Native slider: \{v.round().to_int()}"))
            }),
            id="demo-slider-native",
          ),
        ])
      "search" =>
        @view.hstack(class="w-full max-w-[360] gap-2 items-center", [
          ui_input(
            value=model.query,
            placeholder="Filter specimens by keyword...",
            class="flex-1 h-[32] px-2.5 rounded-(--radius-control) bg-field border-(length:--border-w-control) border-input text-label text-[13] focus:border-accent",
            on_input=Some(fn(v) { dispatch(SetQuery(v)) }),
            id="demo-search-field",
          ),
          @components.button(ctx, "Clear", size="sm", variant="ghost", on_press=fn(
            _,
          ) {
            dispatch(SetQuery(""))
          }),
        ])
      "progress" =>
        @components.progress_bar(
          fn() { 68.0 },
          max=100.0,
          label="Built",
          tone=Success,
          palette=Some(pal),
          id="demo-progress-bar",
        )
      "progress-ring" =>
        @view.hstack(class="items-center gap-3 self-start", [
          @components.progress_ring(
            fn() { 76.0 },
            max=100.0,
            size=48,
            palette=Some(pal),
            id="demo-progress-ring",
          ),
          @view.vstack(class="gap-0.5", [
            @view.label(
              "76%",
              class="text-[15] font-semibold tabular-nums text-label",
            ),
            @view.label("Determinate ring", class="text-[12] text-muted"),
          ]),
        ])
      "spinner" =>
        @components.spinner(
          ctx,
          label="Compiling native+js...",
          size=20,
          testid="demo-spinner",
        )
      "callout" =>
        @components.callout(
          ctx,
          title="Live Mode",
          body="Pure MoonBit UI DSL runs identically on native and JS.",
          tone="success",
        )
      "toast" =>
        @view.vstack(class="gap-2 items-start", [
          @components.reactive_dyn(fn() {
            let shown = model.sig_toast.get()
            @components.button(
              ctx,
              if shown {
                "Hide Toast"
              } else {
                "Show Toast"
              },
              size="sm",
              variant="secondary",
              on_press=fn(_) { dispatch(ToggleToast(!model.sig_toast.peek())) },
              class="self-start",
              testid="demo-toast-btn",
            )
          }),
          @components.toast_banner(
            model.sig_toast,
            message=fn() { "Saved specimen state!" },
            tone=Success,
            id="demo-toast-banner",
          ),
        ])
      "empty-state" =>
        @components.empty_state(
          "No notes yet",
          description="Ada's draft folder is empty.",
          icon=Some(@icons.IconId::Sparkles),
          action_label="New note",
          on_action=Some(fn() { dispatch(LogEvent("EmptyState: New note")) }),
          palette=Some(pal),
          id="demo-empty-state",
        )
      "status" =>
        @view.hstack(class="gap-4 items-center", [
          @view.hstack(class="gap-1.5 items-center", [
            @view.vstack(class="w-2.5 h-2.5 rounded-full bg-success", []),
            @view.label("Online", class="text-[13] font-medium text-label"),
          ]),
          @view.hstack(class="gap-1.5 items-center", [
            @view.vstack(class="w-2.5 h-2.5 rounded-full bg-warning", []),
            @view.label("Syncing", class="text-[13] font-medium text-label"),
          ]),
          @view.hstack(class="gap-1.5 items-center", [
            @view.vstack(class="w-2.5 h-2.5 rounded-full bg-danger", []),
            @view.label("Offline", class="text-[13] font-medium text-label"),
          ]),
        ])
      "breadcrumb" =>
        @components.breadcrumb_bar([
          ("Notes", fn() { dispatch(LogEvent("Crumb: Notes")) }),
          ("Ada Lovelace", fn() { dispatch(LogEvent("Crumb: Ada")) }),
          ("Engine", fn() { dispatch(LogEvent("Crumb: Engine")) }),
        ])
      "pagination" =>
        @components.pagination(
          ctx,
          page_sig=model.sig_page,
          total_pages=12,
          on_change=fn(p) { dispatch(LogEvent("Pagination: page \{p}")) },
          id="demo-pagination",
        )
      "accordion" =>
        @components.accordion_item(
          "Analytical Engine Notes",
          model.sig_accordion,
          fn() {
            @view.label(
              "Bernoulli numbers table B1..B7 computed symbolically.",
              class="text-[12] text-muted",
            )
          },
          id="demo-accordion",
        )
      "message" =>
        @view.vstack(class="w-full gap-2", [
          @view.hstack(class="w-full justify-end", [
            @view.vstack(
              class="max-w-[360] px-3 py-2 rounded-(--radius-card) bg-accent gap-0.5",
              [
                @view.label("You", class="text-[10px] font-bold text-on-accent"),
                @view.label(
                  "Render a pure MoonBit kit specimen gallery.",
                  class="text-[12] text-on-accent",
                ),
              ],
            ),
          ]),
          @view.hstack(class="w-full justify-start", [
            @view.vstack(
              class="max-w-[400] px-3 py-2 rounded-(--radius-card) bg-elevated border border-line gap-0.5",
              [
                @view.label(
                  "Holt Assistant",
                  class="text-[10px] font-bold text-muted",
                ),
                @view.label(
                  "Mounted 77 native+js specimens with 0 extern js and live macOS AppKit controls.",
                  class="text-[12] text-label",
                ),
              ],
            ),
          ]),
        ])
      _ =>
        match
          (match try_kit_additions_view(entry.id, model, dispatch) {
            Some(node) => Some(node)
            None => try_core_extra_view(entry.id, model, pal, dispatch)
          }) {
          Some(node) => node
          None =>
            match try_verify_events_view(entry.id, model, pal, dispatch) {
              Some(node) => node
              None =>
                match try_verify_engine_view(entry.id, model, pal, dispatch) {
                  Some(node) => node
                  None =>
                    match specimen_lab_view(entry, model, pal, dispatch) {
                      Some(node) => node
                      None => specimen_pro_view(entry, model, pal, dispatch)
                    }
                }
            }
        }
    }
    if embed {
      @view.with_keep_alive(body)
    } else {
      @view.vstack(testid="specimen-" + entry.id, class="w-full gap-2", [
        @view.label(entry.name, class="text-sm font-semibold text-label"),
        @view.label(entry.summary, class="text-[12] text-muted"),
        body,
      ])
      |> @view.with_keep_alive()
    }
  })
}

///|
/// Dispatch a Wave 10 deep verification page (`Apps` / `Elements->Primitives` /
/// `Styling` / `Platform` / `Motion`) to Track 2 (`demos_verify_events.mbt`)
/// and Track 3 (`demos_verify_engine.mbt`).
pub fn deep_page_view(
  page : DeepPage,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let body = match try_verify_events_view(page.id, model, pal, dispatch) {
    Some(node) => node
    None =>
      match try_verify_engine_view(page.id, model, pal, dispatch) {
        Some(node) => node
        None =>
          if page.badge == "gap" {
            @view.vstack(
              class="w-full gap-2 p-3 rounded-md bg-canvas border border-line",
              [
                @components.with_kit_ctx(content_key=playground_msg_key, fn(
                  ctx,
                ) {
                  @components.badge(ctx, label="Not ported yet", tone="warning")
                }),
                @view.label(
                  "Gallery slot reserved. Native infrastructure for this demo is not wired yet — no simulated stand-in.",
                  class="text-[12] text-muted",
                ),
                @view.label(
                  "Slot: " + page.name,
                  class="text-[11px] font-mono text-muted",
                ),
              ],
            )
          } else {
            @view.label(
              "Unknown verification suite: " + page.id,
              class="text-[12] text-muted",
            )
          }
      }
  }
  // No name/summary here — DemoPage (gallery_demo_page) owns breadcrumb + title + detail.
  @view.vstack(testid="specimen-" + page.id, class="w-full gap-3", [body])
  |> @view.with_keep_alive()
}
