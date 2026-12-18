///|
/// Overlays demo page — popover, menu, tooltip, sheet, toast cards.

///|
pub fn overlays_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  fn embed(id : String) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    match find_entry(id) {
      Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
      None => @view.label(id + " missing", class="text-[12] text-muted")
    }
  }
  gallery_demo_page(
    "Elements",
    "Overlays",
    "Floating surfaces: popover, hover card, menu, tooltip, sheet, and toast",
    [
      gallery_card(
        "Popover",
        "Anchored popover",
        [embed("popover")],
        id="overlays-card-popover",
        hug=true,
      ),
      gallery_card(
        "Hover card",
        "Hover preview card",
        [embed("hover-card")],
        id="overlays-card-hover",
        hug=true,
      ),
      gallery_card(
        "Menu",
        "Menus and context menus",
        [embed("menu")],
        id="overlays-card-menu",
        hug=true,
      ),
      gallery_card(
        "Tooltip",
        "Hover and focus tips",
        [embed("tooltip")],
        id="overlays-card-tooltip",
        hug=true,
      ),
      gallery_card(
        "Sheet",
        "Sheet panel, modal, alert",
        [embed("sheet-panel")],
        id="overlays-card-sheet",
        wide=true,
      ),
      gallery_card(
        "Toast",
        "Toast banners",
        [embed("toast")],
        id="overlays-card-toast",
        hug=true,
      ),
    ],
    id="overlays-demo-page",
  )
}

///|
/// Phase 8 Pro widget specimen builders for `example-ui-playground` (`demos_pro.mbt`).

///|
pub fn specimen_pro_view(
  entry : Entry,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
    match entry.id {
      "text-area" =>
        @components.text_area(
          ctx,
          value_sig=model.sig_text_area,
          label="Notes",
          placeholder="Enter multi-line remarks...",
          rows=3,
          max_length=240,
          on_input=fn(v) { dispatch(LogEvent("TextArea len: \{v.length()}")) },
          id="demo-text-area",
        )
      "otp-input" =>
        @components.otp_input(
          ctx,
          model.otp_state,
          on_complete=fn(code) { dispatch(LogEvent("OTP: " + code)) },
          id="demo-otp-input",
        )
      "date-picker" =>
        @view.vstack(class="gap-4 items-start self-start", [
          @view.vstack(class="gap-1.5 items-start self-start", [
            @view.label(
              "Date field",
              class="text-[11] font-semibold text-muted tracking-wide uppercase",
            ),
            @components.date_picker(
              ctx,
              model.sig_date,
              on_change=fn(d) { dispatch(LogEvent("Date: " + d.format_iso())) },
              id="demo-date-picker",
            ),
          ]),
          @view.vstack(class="gap-1.5 items-start self-start", [
            @view.label(
              "Calendar",
              class="text-[11] font-semibold text-muted tracking-wide uppercase",
            ),
            @components.calendar_grid(
              ctx,
              model.sig_date,
              on_change=fn(d) { dispatch(LogEvent("Cal: " + d.format_iso())) },
              id="demo-calendar-grid",
            ),
          ]),
        ])
      "time-field" =>
        @components.time_field(
          ctx,
          model.sig_time,
          use_24h=true,
          on_change=fn(t) { dispatch(LogEvent("Time: " + t.format_24h())) },
          id="demo-time-field",
        )
      "color-picker" =>
        @components.color_picker(
          ctx,
          model.sig_color,
          swatches=[0x3b82f6U, 0x10b981U, 0xf59e0bU, 0xef4444U, 0x8b5cf6U],
          on_change=fn(c) { dispatch(LogEvent("Color: \{c}")) },
          id="demo-color-picker",
        )
      "menu" =>
        @components.menu_popup(
          model.sig_menu,
          trigger=@components.button(
            ctx,
            "Open Menu",
            size="sm",
            variant="secondary",
            on_press=fn(_) { ignore(model.sig_menu.set(!model.sig_menu.get())) },
            class="self-start",
            testid="demo-menu-trigger",
          ),
          items=[
            @components.menu_item("new", "New File", shortcut="Cmd+N", on_select=fn() {
              dispatch(LogEvent("Menu: New"))
            }),
            @components.menu_item("dup", "Duplicate", shortcut="Cmd+D", on_select=fn() {
              dispatch(LogEvent("Menu: Duplicate"))
            }),
            @components.menu_separator(),
            @components.menu_submenu("export", "Export", [
              @components.menu_item("png", "PNG Image", on_select=fn() {
                dispatch(LogEvent("Menu: PNG"))
              }),
              @components.menu_item("svg", "SVG Vector", on_select=fn() {
                dispatch(LogEvent("Menu: SVG"))
              }),
            ]),
          ],
          palette=Some(pal),
          id="demo-menu-popup",
        )
      "context-menu" =>
        @components.context_menu(
          model.sig_ctx_menu,
          anchor_rect=fn() { None },
          items=[
            @components.menu_item("inspect", "Inspect Element", on_select=fn() {
              dispatch(LogEvent("Ctx: Inspect"))
            }),
            @components.menu_item("copy", "Copy Selector", on_select=fn() {
              dispatch(LogEvent("Ctx: Copy"))
            }),
          ],
          target=@components.button(
            ctx,
            "Context Target",
            size="sm",
            variant="secondary",
            on_press=fn(_) {
              ignore(model.sig_ctx_menu.set(!model.sig_ctx_menu.get()))
            },
            class="self-start",
            testid="demo-ctx-trigger",
          ),
          palette=Some(pal),
          id="demo-ctx-menu",
        )
      "popover" =>
        @components.popover(
          ctx,
          open_sig=model.sig_popover,
          trigger=@components.button(
            ctx,
            "Toggle Popover",
            size="sm",
            variant="secondary",
            on_press=fn(_) {
              ignore(model.sig_popover.set(!model.sig_popover.get()))
            },
            class="self-start",
            testid="demo-popover-trigger",
          ),
          content=@view.vstack(class="p-3 gap-1.5 min-w-[200]", [
            @view.label(
              "Anchored Popover",
              class="text-sm font-semibold tracking-tight text-label",
            ),
            @view.label(
              "Placement from @view.compute_overlay_rect — stays on-screen.",
              class="text-[12] text-muted leading-snug",
            ),
          ]),
          content_key=playground_msg_key,
          id="demo-popover",
        )
      "hover-card" =>
        @components.hover_card(
          ctx,
          open=model.sig_hover_card,
          trigger=@components.button(
            ctx,
            "Hover Preview",
            size="sm",
            variant="ghost",
            on_press=fn(_) {
              ignore(model.sig_hover_card.set(!model.sig_hover_card.get()))
            },
            class="self-start",
            testid="demo-hover-trigger",
          ),
          title="holt/ui/components",
          description="Pure native+js MoonBit widget suite with 66 specimens.",
          id="demo-hover-card",
          content_key=playground_msg_key,
        )
      "tooltip" =>
        @components.tooltip(
          ctx,
          text="Runs identically on macOS and Web",
          trigger=@components.button(
            ctx,
            "Tooltip Target",
            size="sm",
            variant="secondary",
            on_press=fn(_) {
              ignore(model.sig_tooltip.set(!model.sig_tooltip.get()))
            },
            class="self-start",
            testid="demo-tooltip-trigger",
          ),
          open_sig=model.sig_tooltip,
          content_key=playground_msg_key,
          id="demo-tooltip",
        )
      "modal" =>
        @view.vstack(class="gap-2 items-start", [
          @components.button(
            ctx,
            if model.modal_open {
              "Close Modal"
            } else {
              "Open Modal Dialog"
            },
            size="sm",
            variant="secondary",
            on_press=fn(_) { dispatch(ToggleModal(!model.modal_open)) },
            class="self-start",
            testid="demo-modal-btn",
          ),
          @components.modal_dialog(
            model.sig_modal,
            title="Confirm Action",
            body=fn() {
              @view.label(
                "Pure MoonBit modal_dialog mounted via @view.portal.",
                class="text-[13] text-label leading-snug",
              )
            },
            on_close=Some(fn() { dispatch(ToggleModal(false)) }),
            id="demo-modal-dialog",
          ),
        ])
      "command-palette" =>
        @view.vstack(class="gap-2 items-start", [
          @components.button(
            ctx,
            "Toggle Command Palette",
            size="sm",
            variant="primary",
            on_press=fn(_) {
              dispatch(ToggleCommandPalette(!model.sig_cmd_open.get()))
            },
            class="self-start",
            testid="demo-cmd-btn",
          ),
          @components.command_palette(
            ctx,
            state=model.cmd_state,
            open_sig=model.sig_cmd_open,
            on_execute=fn(item) { dispatch(LogEvent("Cmd: " + item.title)) },
            id="demo-command-palette",
          ),
        ])
      "shortcut-sheet" =>
        @view.vstack(class="gap-2 items-start", [
          @components.button(
            ctx,
            "Toggle Shortcut Sheet",
            size="sm",
            variant="secondary",
            on_press=fn(_) {
              dispatch(ToggleShortcutSheet(!model.sig_shortcut_open.get()))
            },
            class="self-start",
            testid="demo-shortcut-btn",
          ),
          @components.reactive_dyn(fn() {
            @components.shortcut_sheet(
              ctx,
              entries=Json::array([
                Json::object(
                  Map([
                    ("keys", Json::string("Cmd+K")),
                    ("description", Json::string("Open Command Palette")),
                  ]),
                ),
                Json::object(
                  Map([
                    ("keys", Json::string("Cmd+/")),
                    ("description", Json::string("Toggle Shortcuts")),
                  ]),
                ),
                Json::object(
                  Map([
                    ("keys", Json::string("Cmd+Enter")),
                    ("description", Json::string("Submit Prompt")),
                  ]),
                ),
              ]),
              open=model.sig_shortcut_open.get(),
              title="Keyboard Shortcuts",
              on_dismiss=fn() { dispatch(ToggleShortcutSheet(false)) },
              testid="demo-shortcut-sheet",
            )
          }),
        ])
      "title-bar" =>
        @components.title_bar(
          "Inspector Window",
          subtitle="native+js",
          leading=[@components.badge(ctx, label="v0.10", tone="info")],
          trailing=[
            @components.button(ctx, "Action", size="sm", variant="secondary", on_press=fn(
              _,
            ) {
              dispatch(LogEvent("TitleBar action"))
            }),
          ],
          id="demo-title-bar",
        )
      "toolbar" =>
        @view.vstack(
          class="w-[320] max-w-full rounded-(--radius-control) border border-line bg-card overflow-hidden",
          [
            @components.toolbar_header(
              "Workspace",
              actions=[
                {
                  id: "run",
                  label: "Run",
                  disabled: false,
                  on_press: fn() { dispatch(LogEvent("Toolbar: Run")) },
                },
                {
                  id: "build",
                  label: "Build",
                  disabled: false,
                  on_press: fn() { dispatch(LogEvent("Toolbar: Build")) },
                },
              ],
              id="demo-toolbar-header",
            ),
          ],
        )
      "sidebar-shell" =>
        @view.vstack(
          class="w-full h-[180] rounded-(--radius-card) border border-line overflow-hidden",
          [
            @components.sidebar_shell(
              model.sidebar_state,
              fn() {
                @view.vstack(class="p-3", [
                  @view.label(
                    "Selected item: " + model.sidebar_state.selected_id,
                    class="text-[12] text-label",
                  ),
                ])
              },
              on_select=Some(fn(id) { dispatch(LogEvent("Sidebar: " + id)) }),
              id="demo-sidebar-shell",
            ),
          ],
        )
      "split-view" =>
        @view.vstack(class="w-full gap-2", [
          @view.vstack(class="w-full h-[110]", [
            @components.split_view(
              fn() {
                @view.vstack(class="p-2.5", [
                  @view.label(
                    "Left Pane (drag divider)",
                    class="text-[12] text-label",
                  ),
                ])
              },
              fn() {
                @view.vstack(class="p-2.5", [
                  @view.label("Right Pane", class="text-[12] text-label"),
                ])
              },
              size_px=Some(model.sig_split_px),
              axis=@state.SplitAxis::Horizontal,
              palette=Some(pal),
              id="demo-split-view",
            ),
          ]),
          @view.vstack(
            class="w-full h-[190] rounded-(--radius-control) border border-line overflow-hidden",
            [
              @components.dock_area(
                model.sig_dock,
                render_panel=fn(panel_id) {
                  @view.vstack(class="p-2.5", [
                    @view.label(
                      "Dock Panel: " + panel_id,
                      class="text-[12] text-label",
                    ),
                  ])
                },
                palette=Some(pal),
                id="demo-dock-area",
              ),
            ],
          ),
        ])
      "lazy-grid" => {
        let grid_items : Array[Int32] = []
        for i in 0..<120 {
          grid_items.push(i)
        }
        @view.vstack(class="w-full gap-2", [
          @view.hstack(
            class="w-full flex-wrap items-center justify-between gap-2",
            [
              @view.dyn_label(fn() {
                "120 items · \{model.sig_lazy_grid_cols.get()} cols (windowed)"
              })
              |> @view.with_class("text-[12] text-muted"),
              @view.hstack(class="items-center gap-1.5", [
                @components.button(
                  ctx,
                  "2 Cols",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    ignore(model.sig_lazy_grid_cols.set(2))
                    dispatch(LogEvent("LazyGrid: 2 cols"))
                  },
                  testid="demo-lazy-grid-2col",
                ),
                @components.button(
                  ctx,
                  "3 Cols",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    ignore(model.sig_lazy_grid_cols.set(3))
                    dispatch(LogEvent("LazyGrid: 3 cols"))
                  },
                  testid="demo-lazy-grid-3col",
                ),
                @components.button(
                  ctx,
                  "4 Cols",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    ignore(model.sig_lazy_grid_cols.set(4))
                    dispatch(LogEvent("LazyGrid: 4 cols"))
                  },
                  testid="demo-lazy-grid-4col",
                ),
              ]),
            ],
          ),
          @components.reactive_dyn(
            fn() {
              let cols = model.sig_lazy_grid_cols.get()
              @components.lazy_grid(
                fn() { grid_items },
                render=fn(n, _idx) {
                  @view.vstack(
                    class="w-full h-full p-2 rounded-[6] border border-border bg-elevated justify-between",
                    [
                      @view.label(
                        "Tile #\{n + 1}",
                        class="text-[12] font-semibold text-label",
                      ),
                      @view.label(
                        "Row \{n / cols}",
                        class="text-[12] text-muted",
                      ),
                    ],
                  )
                },
                config=@components.LazyGridConfig::new(
                  columns=cols,
                  col_spacing=8.0,
                  row_spacing=8.0,
                  cell_height=56.0,
                  overscan=56.0,
                ),
                viewport_width=fn() { 320.0 },
                viewport_height=fn() { 184.0 },
                scroll_offset=Some(model.sig_lazy_grid_scroll),
                id="demo-lazy-grid",
              )
            },
            key="demo-lazy-grid-wrap",
          ),
        ])
      }
      "reorder" =>
        @view.vstack(class="w-auto max-w-[36rem] gap-2 self-start", [
          @view.label(
            "True-layer drag reorder (index 0 pinned; use :: handle or ↑/↓ to reorder)",
            class="text-[12] text-muted leading-snug",
          ),
          @components.reorderable_list(
            fn() { model.sig_reorder_items.get() },
            render=fn(label, idx, dragging) {
              @view.hstack(class="flex-1 min-w-0 items-center gap-2", [
                @view.label(
                  "#\{idx + 1}",
                  class="shrink-0 text-[12] font-mono text-muted",
                ),
                @view.label(
                  label,
                  class=if dragging {
                    "flex-1 min-w-0 truncate text-[12] font-bold text-accent"
                  } else {
                    "flex-1 min-w-0 truncate text-[12] text-label"
                  },
                ),
              ])
            },
            on_reorder=fn(from_idx, to_idx) {
              ignore(
                model.sig_reorder_items.update(fn(arr) {
                  @components.reorder_array(arr, from_idx, to_idx)
                }),
              )
              dispatch(LogEvent("Reorder: \{from_idx} -> \{to_idx}"))
            },
            item_height=38.0,
            spacing=6.0,
            disabled_indices=[0],
            id="demo-reorder",
          ),
        ])
      "metric" =>
        @view.hstack(class="gap-2", [
          @components.metric_card(
            "Throughput",
            fn() { "1,420 req/s" },
            detail="+12%",
            tone=SeriesSuccess,
            palette=Some(pal),
            id="demo-metric-card",
          ),
          @components.stat_card(
            ctx,
            "Frame Budget",
            "4.2 ms",
            accent=pal.accent,
            testid="demo-stat-card",
          ),
        ])
      "meter" =>
        @components.key_value_table(ctx, rows=[
          ("Notes", "64%"),
          ("Proofs", "24%"),
          ("Letters", "12%"),
        ])
      "data-table" =>
        @components.data_table(
          ctx,
          table_columns=model.table_cols,
          rows_fn=fn() {
            [
              @components.DataTableRow::new("r1", ["Button", "Core", "Stable"]),
              @components.DataTableRow::new("r2", [
                "DataTable", "Pro", "Pinned+Sort",
              ]),
              @components.DataTableRow::new("r3", [
                "TreeView", "Pro", "Filtered",
              ]),
            ]
          },
          selection=model.table_sel,
          on_row_click=fn(idx, row) {
            dispatch(LogEvent("Row \{idx}: " + row.id))
          },
          id="demo-data-table",
        )
      "tree-view" =>
        @components.tree_view_items(
          ctx,
          fn() {
            [
              @state.TreeItem::new("app", "app", "dir", children=[
                @state.TreeItem::new("kit", "kit", "dir", children=[
                  @state.TreeItem::new("dt", "data_table.mbt", "file"),
                  @state.TreeItem::new("tv", "tree_view.mbt", "file"),
                ]),
              ]),
            ]
          },
          model.sig_tree_sel,
          expanded_ids=model.sig_tree_expanded,
          on_select=fn(row) { dispatch(LogEvent("Tree: " + row.label)) },
          id="demo-tree-view",
        )
      "object-inspector" => {
        let obj_val = @state.ObjectValue::from_json_string(
          "{\"phase8\":{\"target\":\"native+js\",\"hermes\":false},\"kit\":[\"tree_view\",\"object_inspector\"]}",
        ).unwrap()
        @components.object_inspector(
          ctx,
          obj_val,
          expanded=model.sig_obj_expanded,
          on_copy_path=fn(p, _) { dispatch(LogEvent("ObjPath: " + p)) },
          id="demo-object-inspector",
        )
      }
      "drawing-canvas" => {
        let batch = @core.DrawBatchBuilder::new()
        batch.fill_rect(0.0, 0.0, 240.0, 72.0, 0.08, 0.11, 0.18, a=1.0)
        batch.fill_rect(16.0, 36.0, 24.0, 24.0, 0.23, 0.51, 0.96, a=0.9)
        batch.fill_rect(48.0, 20.0, 24.0, 40.0, 0.06, 0.73, 0.51, a=0.9)
        batch.fill_rect(80.0, 28.0, 24.0, 32.0, 0.96, 0.62, 0.04, a=0.9)
        batch.fill_circle(176.0, 36.0, 20.0, 0.55, 0.36, 0.96, a=0.95)
        batch.draw_line(120.0, 54.0, 148.0, 18.0, 2.0, 0.95, 0.97, 1.0, a=0.85)
        batch.draw_line(148.0, 18.0, 216.0, 44.0, 2.0, 0.95, 0.97, 1.0, a=0.85)
        @components.drawing_batch_canvas(
          batch.to_bytes(),
          240.0,
          72.0,
          id="demo-drawing-canvas",
        )
      }
      "bars" =>
        @components.bar_chart(
          [Some(18.0), Some(42.0), Some(31.0), Some(56.0), Some(48.0)],
          height=64.0,
          slots=5,
          palette=Some(pal),
          id="demo-bar-chart",
        )
      "band-bar" => {
        let dp = @chart.default_palette()
        @view.vstack(class="gap-1.5 self-start", [
          @chart.bar_chart(
            [("Q1", 24.0), ("Q2", 42.0), ("Q3", 36.0)],
            width=280.0,
            height=80.0,
            palette=[dp[0], dp[1], dp[2]],
            id="demo-band-bar",
          ),
          @view.hstack(width=420.0, class="justify-around px-4", [
            @view.hstack(class="items-center gap-1.5", [
              @view.vstack(class="w-2 h-2 rounded-full bg-accent", []),
              @view.label("Q1 (24)", class="text-[12] text-muted"),
            ]),
            @view.hstack(class="items-center gap-1.5", [
              @view.vstack(class="w-2 h-2 rounded-full bg-success", []),
              @view.label("Q2 (42)", class="text-[12] text-muted"),
            ]),
            @view.hstack(class="items-center gap-1.5", [
              @view.vstack(class="w-2 h-2 rounded-full bg-warning", []),
              @view.label("Q3 (36)", class="text-[12] text-muted"),
            ]),
          ]),
        ])
      }
      "line-area" => {
        let dp = @chart.default_palette()
        let (lx, ly) = chart_series_norm([12.0, 28.0, 19.0, 41.0, 35.0])
        let (ax, ay) = chart_series_norm([8.0, 18.0, 14.0, 30.0, 26.0])
        @view.hstack(class="items-start gap-4 flex-wrap self-start", [
          @view.vstack(class="gap-1.5 self-start", [
            @view.label("Line", class="text-[12] font-semibold text-label"),
            @chart.declarative_canvas(
              @chart.build_line_batch(
                { x: 4.0, y: 4.0, w: 252.0, h: 88.0, },
                lx,
                ly,
                curve=@chart.CurveKind::Monotone,
                stroke_color=dp[0],
              ),
              260.0,
              96.0,
              id="demo-line-chart",
            ),
          ]),
          @view.vstack(class="gap-1.5 self-start", [
            @view.label("Area", class="text-[12] font-semibold text-label"),
            @chart.declarative_canvas(
              @chart.build_area_batch(
                { x: 4.0, y: 4.0, w: 252.0, h: 88.0, },
                ax,
                None,
                ay,
                curve=@chart.CurveKind::Monotone,
                fill_color=dp[1],
              ),
              260.0,
              96.0,
              id="demo-area-chart",
            ),
          ]),
        ])
      }
      "pie-chart" => {
        let dp = @chart.default_palette()
        let slices = @chart.pie_layout([58.0, 28.0, 14.0], [dp[0], dp[1], dp[2]])
        @chart.declarative_canvas(
          @chart.build_pie_batch(48.0, 48.0, 20.0, 44.0, slices),
          96.0,
          96.0,
          id="demo-pie-chart",
        )
      }
      "stacked-frame" =>
        @view.vstack(class="gap-2", [
          @components.stacked_bar(
            [
              @components.StackedSegment::new("Layout", 3.5, SeriesAccent),
              @components.StackedSegment::new("Paint", 4.2, SeriesSuccess),
              @components.StackedSegment::new("Sync", 1.8, SeriesWarning),
            ],
            palette=Some(pal),
            id="demo-stacked-bar",
          ),
          @components.frame_timeline(
            [
              { stages: [2.1, 3.4, 1.2], },
              { stages: [1.9, 2.8, 1.5], },
              { stages: [2.4, 3.1, 1.1], },
            ],
            [SeriesAccent, SeriesSuccess, SeriesWarning],
            { start: 0, count: 3, },
            palette=Some(pal),
            id="demo-frame-timeline",
          ),
        ])
      "code-view" =>
        @editor.code_view(
          "pub fn hello() -> String {\n  let msg = \"native+js\" // zero extern js\n  msg\n}",
          language="mbt",
          viewport_height=96.0,
          highlight_line=Some(2),
          palette=Some(pal),
          id="demo-code-view",
        )
      "diff-view" =>
        @editor.diff_view(
          "let target = \"hermes\"\nlet mode = \"legacy\"",
          "let target = \"native+js\"\nlet mode = \"pure-mbt\"",
          palette=Some(pal),
          dark=model.dark_mode,
          id="demo-diff-view",
        )
      "markdown-view" =>
        @editor.markdown_document(
          "# Heading\n\nSupports **bold**, `inline`, and CJK混合 spacing.\n\n```mbt\nlet x = 42\n```",
          streaming=true,
          cjk_spacing=true,
          id="demo-markdown-doc",
        )
      "math-formula" =>
        @editor.math_formula_view(
          "E = mc^2 + \\frac{1}{2}mv^2",
          font_size=16.0,
          palette=Some(pal),
          id="demo-math-formula",
        )
      "rich-text" =>
        @view.vstack(class="gap-3 self-start max-w-[36rem]", [
          @view.vstack(class="gap-1.5 self-start w-full", [
            @view.label("Preview", class="text-[12] font-semibold text-muted"),
            @editor.rich_text_view(
              model.rich_text_val,
              palette=Some(pal),
              id="demo-rich-text-view",
            ),
          ]),
          @editor.rich_editor_view(
            model.rich_text_val,
            fn(s) { dispatch(SetRichText(s)) },
            palette=Some(pal),
            id="demo-rich-editor",
          ),
        ])
      "rich-editor-viewport" =>
        @view.vstack(class="w-[440] max-w-full", [
          @editor.rich_editor_viewport(
            model.rich_editor_ctrl,
            viewport_width=420.0,
            viewport_height=160.0,
            on_change=Some(fn(md) {
              dispatch(LogEvent("RichVP len: \{md.length()}"))
            }),
            palette=Some(pal),
            id="demo-rich-editor-viewport",
          ),
        ])
      "macos-glass" =>
        // Native AppKit glass only — tinted well is a backdrop, not fake glass.
        // Groups stay role-labeled; spacing tightened vs the prior dump feel.
        @view.vstack(
          testid="demo-macos-glass",
          class="w-full gap-2.5 self-start",
          [
            @view.vstack(
              class="w-full p-3 rounded-(--radius-card) bg-gradient-to-br from-sky-500/15 via-indigo-500/10 to-fuchsia-500/12 border border-line",
              [
                @macos.glass_panel(
                  corner_radius=14.0,
                  padding=12.0,
                  gap=12.0,
                  id="demo-native-glass-panel",
                  children=[
                    @view.vstack(class="w-full gap-1.5", [
                      @view.label(
                        "Actions",
                        class="text-[11] font-semibold text-muted tracking-wide uppercase",
                      ),
                      @view.hstack(class="items-center gap-2 flex-wrap", [
                        @native.button(
                          "Glass Action",
                          bezel=Glass,
                          on_click=fn() {
                            dispatch(LogEvent("Native Glass Button"))
                          },
                          id="demo-native-btn",
                        ),
                        @native.button(
                          "Accent",
                          bezel=Filled,
                          on_click=fn() { dispatch(LogEvent("Native Accent")) },
                          id="demo-native-accent-btn",
                        ),
                        @native.button("Push", bezel=Push, on_click=fn() {
                          dispatch(LogEvent("Native Push"))
                        }),
                        @native.button(
                          "Large Glass",
                          bezel=Glass,
                          size=Large,
                          on_click=fn() { dispatch(LogEvent("Native Large")) },
                        ),
                      ]),
                    ]),
                    @view.vstack(class="w-full gap-1.5", [
                      @view.label(
                        "Selection",
                        class="text-[11] font-semibold text-muted tracking-wide uppercase",
                      ),
                      @view.hstack(class="items-center gap-2.5 flex-wrap", [
                        @view.hstack(class="items-center gap-2", [
                          @components.reactive_dyn(fn() {
                            @native.switch_toggle(
                              checked=model.sig_switch.get(),
                              on_toggle=fn(v) {
                                if v != model.switch_on {
                                  dispatch(ToggleSwitch)
                                }
                              },
                              id="demo-native-switch",
                            )
                          }),
                          @view.label("Notify", class="text-[12] text-label"),
                        ]),
                        @components.reactive_dyn(fn() {
                          @native.checkbox(
                            "Include draft",
                            checked=model.sig_checkbox.get(),
                            on_toggle=fn(v) {
                              ignore(model.sig_checkbox.set(v))
                            },
                            id="demo-native-check",
                          )
                        }),
                        @components.reactive_dyn(fn() {
                          let idx = model.sig_tab.get()
                          let sel = match idx {
                            1 => "1"
                            2 => "2"
                            _ => "0"
                          }
                          @native.segmented(
                            [("0", "Day"), ("1", "Week"), ("2", "Month")],
                            selected=sel,
                            on_select=fn(k) {
                              let (next_idx, lbl) = match k {
                                "1" => (1, "Week")
                                "2" => (2, "Month")
                                _ => (0, "Day")
                              }
                              dispatch(SelectTab(next_idx))
                              dispatch(LogEvent("Native Segmented: " + lbl))
                            },
                            id="demo-native-segmented",
                          )
                        }),
                      ]),
                    ]),
                    @view.vstack(class="w-full gap-1.5", [
                      @view.label(
                        "Values",
                        class="text-[11] font-semibold text-muted tracking-wide uppercase",
                      ),
                      @view.hstack(class="items-center gap-2.5 flex-wrap", [
                        @view.hstack(class="items-center gap-2", [
                          @view.label("Copies", class="text-[12] text-muted"),
                          @components.reactive_dyn(fn() {
                            @native.stepper(
                              value=model.sig_stepper.get().to_double(),
                              min=0.0,
                              max=10.0,
                              on_value=fn(v) {
                                dispatch(SetStepper(v.round().to_int()))
                              },
                              id="demo-native-stepper",
                            )
                          }),
                        ]),
                        @view.hstack(class="items-center gap-2", [
                          @view.label("Target", class="text-[12] text-muted"),
                          @components.reactive_dyn(fn() {
                            let idx = model.sig_popup_idx.get()
                            let labels = [
                              "MoonBit", "Holt Fabric", "Taffy 0.15",
                            ]
                            let cur = if idx >= 0 && idx < labels.length() {
                              labels[idx]
                            } else {
                              "MoonBit"
                            }
                            @native.popup_select(
                              [
                                ("0", "MoonBit"),
                                ("1", "Holt Fabric"),
                                ("2", "Taffy 0.15"),
                              ],
                              title=cur,
                              on_pick=fn(k) {
                                let (next_idx, lbl) = match k {
                                  "1" => (1, "Holt Fabric")
                                  "2" => (2, "Taffy 0.15")
                                  _ => (0, "MoonBit")
                                }
                                ignore(model.sig_popup_idx.set(next_idx))
                                dispatch(LogEvent("Native PopUp: " + lbl))
                              },
                              id="demo-native-popup",
                            )
                          }),
                        ]),
                        @view.hstack(class="items-center gap-2", [
                          @view.label("Tint", class="text-[12] text-muted"),
                          @components.reactive_dyn(fn() {
                            let c = model.sig_color.get()
                            let hex_ch = fn(n : UInt32) -> Char {
                              let d = (n & 0xFU).reinterpret_as_int()
                              if d < 10 {
                                ('0'.to_int() + d).unsafe_to_char()
                              } else {
                                ('a'.to_int() + (d - 10)).unsafe_to_char()
                              }
                            }
                            let buf = StringBuilder()
                            buf.write_char('#')
                            buf.write_char(hex_ch(c >> 20))
                            buf.write_char(hex_ch(c >> 16))
                            buf.write_char(hex_ch(c >> 12))
                            buf.write_char(hex_ch(c >> 8))
                            buf.write_char(hex_ch(c >> 4))
                            buf.write_char(hex_ch(c))
                            @native.color_well(
                              hex=buf.to_string(),
                              on_color=fn(hex) {
                                dispatch(LogEvent("Native Color: " + hex))
                              },
                              id="demo-native-color",
                            )
                          }),
                        ]),
                      ]),
                    ]),
                    @view.vstack(class="w-full gap-1.5", [
                      @view.hstack(
                        class="w-full items-center justify-between",
                        [
                          @view.label(
                            "Level",
                            class="text-[11] font-semibold text-muted tracking-wide uppercase",
                          ),
                          @view.dyn_label(fn() {
                            let v = model.sig_slider.get().round().to_int()
                            "\{v}%"
                          })
                          |> @view.with_class(
                            "text-[12] font-medium text-label tabular-nums",
                          ),
                        ],
                      ),
                      @components.reactive_dyn(fn() {
                        @native.slider(
                          value=model.sig_slider.get(),
                          min=0.0,
                          max=100.0,
                          on_value=fn(v) { ignore(model.sig_slider.set(v)) },
                          grow=true,
                          id="demo-native-slider",
                        )
                      }),
                      @components.reactive_dyn(fn() {
                        @native.progress(
                          value=model.sig_slider.get(),
                          min=0.0,
                          max=100.0,
                          grow=true,
                          id="demo-native-progress",
                        )
                      }),
                    ]),
                  ],
                ),
              ],
            ),
          ],
        )
      _ =>
        @view.label(
          "[\{category_name(entry.category)}] \{entry.summary}",
          class="text-[12] text-muted",
        )
    }
  })
}
