///|
/// Track 3 (`verify-lists-styling-platform`) deep verification specimens for
/// Wave 10 `example-ui-playground`:
/// - `lists-scale`: 1,000-row `ProjectedList` + O(1) `SelectorIndex`, `LazyGrid`
///   (2/3/4/6 cols) + `ReorderController`, and 50-item `lazy_input` stress arena.
/// - `styles-craft`: Anti-blur 4 iron laws, `Baked Glass` 9-slice card grid,
///   and one-click 11-cell `conformance_app()` preview.
/// - `tailwind-theme`: `ColorOnlyThemePass` vs `LocalePass` with focused input
///   + live state counter + responsive breakpoint indicator.
/// - `stress-5200`: Embedded `stress.mbt` 5,200-row virtualized async feed.
/// - `task-workbench`: Integrated `Lab` task, selection & form workbench.
/// - `chat-docs`: Composite Chat thread + `RichEditorViewport` + Markdown docs.
/// - `platform-caps`: `sys_info` / KV / Secret / Clipboard / FileSandbox,
///   hidden-tab 24px image downgrade, SVG/RGBA canvas, `ReadyGate(300/1500ms)`,
///   and `NativeSplit` toggle.
/// - `motion-springs`, `motion-presence`, `motion-layout`, `motion-gestures`:
///   Interactive Motion Showcase in `demos_motion.mbt`.

///|
priv struct ScaleRow {
  id : Int32
  name : String
  tier : String
  score : Int32
}

///|
priv struct ProjectedList[T, K] {
  source : Array[T]
  mut predicate : ((T) -> Bool)?
  mut key_fn : (T) -> K
  mut cmp_fn : (K, K) -> Int32
  mut cached : Array[T]
  ver_sig : @view.Signal[Int32]
}

///|
fn[T, K] ProjectedList::recompute(self : ProjectedList[T, K]) -> Unit {
  let filtered : Array[T] = []
  for it in self.source {
    let keep = match self.predicate {
      Some(p) => p(it)
      None => true
    }
    if keep {
      filtered.push(it)
    }
  }
  let kf = self.key_fn
  let cf = self.cmp_fn
  filtered.sort_by(fn(a, b) { cf(kf(a), kf(b)) })
  self.cached = filtered
  ignore(self.ver_sig.set(self.ver_sig.peek() + 1))
}

///|
fn[T, K] create_projected_list(
  initial : ArrayView[T],
  predicate~ : (T) -> Bool,
  key~ : (T) -> K,
  compare~ : (K, K) -> Int32,
) -> ProjectedList[T, K] {
  let pl : ProjectedList[T, K] = {
    source: initial.to_owned(),
    predicate: Some(predicate),
    key_fn: key,
    cmp_fn: compare,
    cached: [],
    ver_sig: @components.owned_signal(0),
  }
  pl.recompute()
  pl
}

///|
fn[T, K] ProjectedList::set_predicate(
  self : ProjectedList[T, K],
  pred : ((T) -> Bool)?,
) -> Unit {
  self.predicate = pred
  self.recompute()
}

///|
fn[T, K] ProjectedList::set_sort_by(
  self : ProjectedList[T, K],
  key : (T) -> K,
  compare~ : (K, K) -> Int32,
) -> Unit {
  self.key_fn = key
  self.cmp_fn = compare
  self.recompute()
}

///|
fn[T, K] ProjectedList::len(self : ProjectedList[T, K]) -> Int32 {
  ignore(self.ver_sig.get())
  self.cached.length()
}

///|
fn[T, K] ProjectedList::items(self : ProjectedList[T, K]) -> Array[T] {
  ignore(self.ver_sig.get())
  self.cached
}

///|
fn build_scale_rows(count : Int32) -> Array[ScaleRow] {
  let tiers : Array[String] = ["Core", "Fabric", "Layout", "Paint", "Native"]
  let rows : Array[ScaleRow] = Array(capacity=count)
  for i in 0..<count {
    let tier = tiers[i % tiers.length()]
    let score = (i * 37 + 13) % 1000
    rows.push({ id: i, name: "Row #\{i} · \{tier} Kernel", tier, score, })
  }
  rows
}

///|
fn ve_card(
  title : String,
  subtitle : String,
  badge_text : String,
  children : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]],
  id~ : String = "",
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let body_children : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = [
    @view.hstack(class="w-full items-start justify-between gap-2", [
      @view.vstack(class="flex-1 min-w-0 gap-0.5", [
        @view.label(title, class="text-[12] font-bold text-label"),
        @view.paragraph(subtitle, class="text-[11px] text-muted"),
      ]),
      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @components.badge(ctx, label=badge_text, tone="info")
      }),
    ]),
  ]
  for child in children {
    body_children.push(child)
  }
  @view.vstack(
    testid=id,
    class="w-full rounded-(--radius-card) bg-elevated border border-line p-3 gap-2.5",
    body_children,
  )
}

///|
fn reuse_lab_specimen(
  lab_id : String,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  for e in catalog_entries() {
    if e.id == lab_id {
      match specimen_lab_view(e, model, pal, dispatch) {
        Some(node) => return node
        None => ()
      }
    }
  }
  @view.label(
    "Lab specimen '\{lab_id}' unavailable",
    class="text-[12] text-muted",
  )
}

///|
fn verify_lists_scale_view(
  dispatch : (PlaygroundMsg) -> Unit,
  projected_only~ : Bool = false,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      // 1. 1,000-row ProjectedList + O(1) SelectorIndex arena
      let source_rows = build_scale_rows(1000)
      let proj = create_projected_list(
        source_rows,
        predicate=fn(_) { true },
        key=fn(r) { r.score },
        compare=fn(a, b) { a.compare(b) },
      )
      let sig_selected_id = @components.owned_signal(0)
      let key_buckets : Map[Int32, @view.Signal[Bool]] = Map([])
      let sig_query = @components.owned_signal("")
      let sig_asc = @components.owned_signal(true)
      let sig_scroll_y = @components.owned_signal(0.0)
      let row_eval_counter : Ref[Int32] = { val: 0, }
      let sig_last_recompute = @components.owned_signal(0)
      let sig_switch_count = @components.owned_signal(0)

      let select_row = fn(rid : Int32) {
        let prev = sig_selected_id.peek()
        let before = row_eval_counter.val
        if prev != rid {
          ignore(sig_selected_id.set(rid))
          match key_buckets.get(prev) {
            Some(s) => ignore(s.set(false))
            None => ()
          }
          match key_buckets.get(rid) {
            Some(s) => ignore(s.set(true))
            None => ()
          }
        }
        let delta = row_eval_counter.val - before
        ignore(sig_last_recompute.set(delta))
        ignore(sig_switch_count.update(fn(c) { c + 1 }))
        dispatch(LogEvent("Scale Select #\{rid} (recompute=\{delta})"))
      }

      let apply_filter = fn(q : String) {
        ignore(sig_query.set(q))
        let needle = q.trim().to_owned().to_lower()
        if needle == "" {
          ignore(proj.set_predicate(Some(fn(_) { true })))
        } else {
          ignore(
            proj.set_predicate(
              Some(fn(r) {
                r.name.to_lower().contains(needle) ||
                r.tier.to_lower().contains(needle) ||
                "\{r.score}".contains(needle)
              }),
            ),
          )
        }
        ignore(sig_scroll_y.set(0.0))
      }

      let toggle_sort = fn() {
        let next_asc = !sig_asc.peek()
        ignore(sig_asc.set(next_asc))
        ignore(
          proj.set_sort_by(
            fn(r) { r.score },
            compare=if next_asc {
              fn(a, b) { a.compare(b) }
            } else {
              fn(a, b) { b.compare(a) }
            },
          ),
        )
        dispatch(
          LogEvent(
            if next_asc {
              "Scale Sort: Asc"
            } else {
              "Scale Sort: Desc"
            },
          ),
        )
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let projected_card = ve_card(
          "1,000-Row ProjectedList + O(1) SelectorIndex",
          "Filter, toggle asc/desc sort, or click any row; SelectorIndex wakes at most 2 key buckets.",
          "O(1) <= 2",
          [
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-2", [
              ui_input(
                value="",
                placeholder="Filter 1,000 rows (e.g. Fabric, Core, 900)...",
                class="flex-1 min-w-[180px] h-8 px-3 rounded-(--radius-control) bg-canvas border-(length:--border-w-control) border-line text-label text-[12] focus:border-accent",
                on_input=Some(apply_filter),
                id="ve-scale-filter-input",
              ),
              @components.reactive_dyn(
                fn() {
                  let asc = sig_asc.get()
                  @components.button(
                    ctx,
                    if asc {
                      "Sort: Asc ↑"
                    } else {
                      "Sort: Desc ↓"
                    },
                    size="sm",
                    variant="secondary",
                    on_press=fn(_) { toggle_sort() },
                    testid="ve-scale-sort-btn",
                  )
                },
                key="ve-scale-sort-dyn",
              ),
              @components.button(
                ctx,
                "Select #0",
                size="sm",
                variant="outline",
                on_press=fn(_) { select_row(0) },
                testid="ve-scale-sel-0",
              ),
              @components.button(
                ctx,
                "Select #42",
                size="sm",
                variant="outline",
                on_press=fn(_) { select_row(42) },
                testid="ve-scale-sel-42",
              ),
              @components.button(
                ctx,
                "Select #999",
                size="sm",
                variant="outline",
                on_press=fn(_) { select_row(999) },
                testid="ve-scale-sel-999",
              ),
            ]),
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2 px-2.5 py-1.5 rounded-(--radius-control) bg-surface border border-line",
              [
                @view.dyn_label(
                  fn() {
                    let visible = proj.len()
                    let selected_id = sig_selected_id.get()
                    "Matched: \{visible} / 1000 · Selected: #\{selected_id}"
                  },
                  testid="ve-scale-summary",
                )
                |> @view.with_class("text-[12] font-mono text-label"),
                @view.dyn_label(
                  fn() {
                    let delta = sig_last_recompute.get()
                    let switches = sig_switch_count.get()
                    let status = if delta <= 2 { "PASS" } else { "WARN" }
                    "recompute_count=\{delta} (switches=\{switches}) [\{status}]"
                  },
                  testid="ve-scale-recompute-readout",
                )
                |> @view.with_class(
                  "text-[12] font-mono font-semibold text-accent",
                ),
              ],
            ),
            ui_virtual_list(
              fn() { proj.items() },
              key=fn(r) { r.id },
              estimated_row_height=34.0,
              viewport_height=fn() { 280.0 },
              scroll_offset=fn() { sig_scroll_y.get() },
              on_scroll=Some(fn(y) { ignore(sig_scroll_y.set(y)) }),
              overscan=2.0,
              class="w-full h-[280px] min-h-[280px] rounded-(--radius-control) border border-line bg-canvas",
              id="ve-scale-vlist",
              render=fn(row, _idx) {
                let rid = row.id
                let row_sel = @components.owned_signal(
                  sig_selected_id.peek() == rid,
                )
                key_buckets.set(rid, row_sel)
                @view.on_cleanup(fn() { key_buckets.remove(rid) })
                ui_pressable(
                  id="ve-scale-row-\{rid}",
                  class="w-full h-[34px] px-3 flex-row items-center gap-2 border-b border-line bg-surface min-w-0",
                  on_click=Some(fn() { select_row(rid) }),
                  children=[
                    @view.label(
                      row.name,
                      class="text-[12] text-label truncate flex-1 min-w-0",
                    ),
                    @view.hstack(class="flex-row items-center gap-2 shrink-0", [
                      @view.label(
                        "score \{row.score}",
                        class="text-[11px] font-mono text-muted shrink-0",
                      ),
                      @view.dyn_label(fn() {
                        let active = row_sel.get()
                        row_eval_counter.val += 1
                        if active {
                          "[SELECTED]"
                        } else {
                          "idle"
                        }
                      })
                      |> @view.with_class(
                        "text-[11px] font-mono font-semibold text-accent shrink-0",
                      ),
                    ]),
                  ],
                )
              },
            ),
          ],
          id="ve-card-projected-list",
        )

        // 2. LazyGrid (2/3/4/6 cols) + ReorderController
        let grid_items : Array[Int32] = Array::makei(120, fn(i) { i })
        let sig_cols = @components.owned_signal(3)
        let sig_grid_scroll = @components.owned_signal(0.0)
        let sig_reorder = @components.owned_signal([
          "0. Pinned Header (locked)", "1. ProjectedList Engine", "2. LazyGrid Window",
          "3. SelectorIndex Buckets", "4. LazyInput Demoter",
        ])

        let grid_reorder_card = ve_card(
          "LazyGrid (2/3/4/6 Cols) + ReorderController",
          "Dynamic windowed column switching plus true-layer drag/keyboard reorder with pinned index 0.",
          "Windowed",
          [
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2",
              [
                @view.dyn_label(
                  fn() { "120 tiles · \{sig_cols.get()} columns" },
                  testid="ve-grid-cols-label",
                )
                |> @view.with_class("text-[12] font-mono text-muted"),
                @view.hstack(class="flex-row flex-wrap items-center gap-1.5", [
                  @components.button(
                    ctx,
                    "2 Cols",
                    size="sm",
                    variant="outline",
                    on_press=fn(_) { ignore(sig_cols.set(2)) },
                    testid="ve-grid-cols-2",
                  ),
                  @components.button(
                    ctx,
                    "3 Cols",
                    size="sm",
                    variant="outline",
                    on_press=fn(_) { ignore(sig_cols.set(3)) },
                    testid="ve-grid-cols-3",
                  ),
                  @components.button(
                    ctx,
                    "4 Cols",
                    size="sm",
                    variant="outline",
                    on_press=fn(_) { ignore(sig_cols.set(4)) },
                    testid="ve-grid-cols-4",
                  ),
                  @components.button(
                    ctx,
                    "6 Cols",
                    size="sm",
                    variant="outline",
                    on_press=fn(_) { ignore(sig_cols.set(6)) },
                    testid="ve-grid-cols-6",
                  ),
                ]),
              ],
            ),
            @components.reactive_dyn(
              fn() {
                let cols = sig_cols.get()
                @components.lazy_grid(
                  fn() { grid_items },
                  render=fn(n, _idx) {
                    @view.vstack(
                      class="w-full h-full p-2 rounded-[6] border border-line bg-surface justify-between",
                      [
                        @view.label(
                          "#\{n + 1}",
                          class="text-[12] font-semibold text-label",
                        ),
                        @view.label(
                          "r\{n / cols}",
                          class="text-[10px] font-mono text-muted",
                        ),
                      ],
                    )
                  },
                  config=@components.LazyGridConfig::new(
                    columns=cols,
                    col_spacing=6.0,
                    row_spacing=6.0,
                    cell_height=48.0,
                    overscan=48.0,
                  ),
                  viewport_width=fn() { 540.0 },
                  viewport_height=fn() { 156.0 },
                  scroll_offset=Some(sig_grid_scroll),
                  id="ve-scale-lazy-grid",
                )
              },
              key="ve-scale-lazy-grid-wrap",
            ),
            @components.reorderable_list(
              fn() { sig_reorder.get() },
              render=fn(label, idx, dragging) {
                @view.hstack(class="items-center gap-2", [
                  @view.label(
                    "#\{idx + 1}",
                    class="text-[12] font-mono text-muted",
                  ),
                  @view.label(
                    label,
                    class=if dragging {
                      "text-[12] font-bold text-accent"
                    } else {
                      "text-[12] text-label"
                    },
                  ),
                ])
              },
              on_reorder=fn(from_idx, to_idx) {
                ignore(
                  sig_reorder.update(fn(arr) {
                    @components.reorder_array(arr, from_idx, to_idx)
                  }),
                )
                dispatch(LogEvent("Scale Reorder: \{from_idx} -> \{to_idx}"))
              },
              item_height=34.0,
              spacing=4.0,
              disabled_indices=[0],
              id="ve-scale-reorder",
            ),
          ],
          id="ve-card-grid-reorder",
        )

        // 3. 50-item long form lazy_input stress arena
        let form_count = 50
        let sig_values = @components.owned_signal(
          Array::makei(form_count, fn(i) { "Field value #\{i + 1}" }),
        )
        let sig_active_idx : @view.Signal[Int32?] = @components.owned_signal(
          None,
        )

        let lazy_rows : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = Array(
          capacity=form_count,
        )
        for i in 0..<form_count {
          let idx = i
          lazy_rows.push(
            @components.reactive_dyn(
              fn() {
                let active = sig_active_idx.get() == Some(idx)
                let cur_val = sig_values.peek()[idx]
                if active {
                  @view.hstack(
                    class="w-full h-[34px] px-2 items-center gap-2 border-b border-line bg-surface",
                    [
                      @view.label(
                        "F\{idx + 1}",
                        class="w-[34px] text-[11px] font-mono text-accent shrink-0",
                      ),
                      @view.ViewBuilder::make(
                        @view.NativeKind::Custom("lazy_input").tag(),
                      )
                      .attr("id", "ve-lazy-input-\{idx}")
                      .attr("data-testid", "ve-lazy-input-\{idx}")
                      .prop_str("testid", "ve-lazy-input-\{idx}")
                      .prop_str(
                        "class", "flex-1 h-7 px-2 rounded-(--radius-control) bg-canvas border border-accent text-label text-[12]",
                      )
                      .prop_str("chrome", @view.encode_chrome_mode(Styled))
                      .prop_str("value", cur_val)
                      .prop_bool("demote_on_blur", true)
                      .prop_str("placeholder", "Edit field #\{idx + 1}")
                      .on_ex("input", fn(ev) {
                        let txt = ev.value()
                        ignore(
                          sig_values.update(fn(prev) {
                            let next = prev.copy()
                            next[idx] = txt
                            next
                          }),
                        )
                        None
                      })
                      .on_ex("submit", fn(_) {
                        ignore(sig_active_idx.set(None))
                        None
                      })
                      .to_node(),
                      @components.button(
                        ctx,
                        "Blur",
                        size="sm",
                        variant="ghost",
                        on_press=fn(_) { ignore(sig_active_idx.set(None)) },
                        testid="ve-lazy-blur-\{idx}",
                      ),
                    ],
                  )
                } else {
                  ui_pressable(
                    id="ve-lazy-preview-\{idx}",
                    class="w-full h-[34px] px-2 flex-row items-center justify-between gap-2 border-b border-line bg-canvas",
                    on_click=Some(fn() {
                      ignore(sig_active_idx.set(Some(idx)))
                      dispatch(LogEvent("LazyInput materialize #\{idx + 1}"))
                    }),
                    children=[
                      @view.hstack(
                        class="flex-row items-center gap-2 min-w-0",
                        [
                          @view.label(
                            "F\{idx + 1}",
                            class="w-[34px] text-[11px] font-mono text-muted shrink-0",
                          ),
                          @view.label(
                            cur_val,
                            class="text-[12] text-label truncate",
                          ),
                        ],
                      ),
                      @view.label(
                        "preview",
                        class="text-[10px] font-mono text-muted shrink-0",
                      ),
                    ],
                  )
                }
              },
              key="ve-lazy-row-\{idx}",
            ),
          )
        }

        let lazy_form_card = ve_card(
          "50-Item Long Form lazy_input Stress Arena",
          "Cold mount stays 100% lightweight preview (0 native inputs). Click any row to upgrade in-place; Blur/Enter downgrades.",
          "50 Fields",
          [
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2",
              [
                @view.dyn_label(
                  fn() {
                    let mat = match sig_active_idx.get() {
                      Some(_) => 1
                      None => 0
                    }
                    let prev = form_count - mat
                    "preview: \{prev} · materialized: \{mat} / \{form_count}"
                  },
                  testid="ve-lazy-counts",
                )
                |> @view.with_class(
                  "text-[12] font-mono font-semibold text-label",
                ),
                @view.hstack(class="flex-row items-center gap-1.5", [
                  @components.button(
                    ctx,
                    "Upgrade #1",
                    size="sm",
                    variant="primary",
                    on_press=fn(_) { ignore(sig_active_idx.set(Some(0))) },
                    testid="ve-lazy-upgrade-0",
                  ),
                  @components.button(
                    ctx,
                    "Downgrade All",
                    size="sm",
                    variant="secondary",
                    on_press=fn(_) { ignore(sig_active_idx.set(None)) },
                    testid="ve-lazy-downgrade-all",
                  ),
                ]),
              ],
            ),
            @view.scroll(
              testid="ve-lazy-form-scroll",
              class="w-full h-[204px] rounded-(--radius-control) border border-line bg-canvas",
              [@view.vstack(class="w-full", lazy_rows)],
            ),
          ],
          id="ve-card-lazy-input",
        )

        let kids = if projected_only {
          [projected_card]
        } else {
          [projected_card, grid_reorder_card, lazy_form_card]
        }
        @view.vstack(
          testid="verify-engine-lists-scale",
          class="w-full gap-3",
          kids,
        )
      })
    },
    key="verify-engine:lists-scale",
  )
}

///|
fn verify_styles_craft_view(
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let sig_show_conf = @components.owned_signal(false)

      // Law 2: 10 seamless dual-edge aligned columns (zero hairline gaps)
      let col_colors : Array[String] = [
        "bg-[#2563eb]", "bg-[#3b82f6]", "bg-[#0ea5e9]", "bg-[#06b6d4]", "bg-[#14b8a6]",
        "bg-[#10b981]", "bg-[#22c55e]", "bg-[#84cc16]", "bg-[#eab308]", "bg-[#f97316]",
      ]
      let seamless_cols : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
      for i in 0..<col_colors.length() {
        seamless_cols.push(
          @view.vstack(
            class="flex-1 h-[36px] items-center justify-center " + col_colors[i],
            [@view.label("\{i + 1}", class="text-[10px] font-mono text-white")],
          ),
        )
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let iron_laws_card = ve_card(
          "Anti-Blur 4 Iron Laws Comparison Board",
          "Physical-pixel hairline dividers, dual-edge 10-column seamless grid, shadowPath cards, and 1px corner moat.",
          "4 Laws",
          [
            // Law 1: 1px single-side hairline
            @view.vstack(
              class="w-full gap-1.5 p-2.5 rounded-(--radius-control) bg-surface border border-line",
              [
                @view.label(
                  "Law 1 · 1px Single-Side Hairline (top / bottom / left / right)",
                  class="text-[12] font-semibold text-label",
                ),
                @view.vstack(class="w-full h-[1px] bg-line", []),
                @view.hstack(class="w-full items-center gap-3 pt-1", [
                  @view.vstack(
                    class="flex-1 h-7 px-2 border-b border-line justify-center",
                    [
                      @view.label(
                        "border-b 1px crisp",
                        class="text-[11px] text-muted",
                      ),
                    ],
                  ),
                  @view.vstack(
                    class="flex-1 h-7 px-2 border-l border-line justify-center",
                    [
                      @view.label(
                        "border-l 1px crisp",
                        class="text-[11px] text-muted",
                      ),
                    ],
                  ),
                ]),
              ],
            ),
            // Law 2: Dual-edge aligned 10 seamless columns
            @view.vstack(
              class="w-full gap-1.5 p-2.5 rounded-(--radius-control) bg-surface border border-line",
              [
                @view.label(
                  "Law 2 · Dual-Edge Aligned 10 Seamless Columns (0px gap, zero seam)",
                  class="text-[12] font-semibold text-label",
                ),
                @view.hstack(
                  testid="ve-seamless-10-cols",
                  class="w-full flex-row gap-0 rounded-[6px] overflow-hidden",
                  seamless_cols,
                ),
              ],
            ),
            // Law 3: shadowPath elevation cards
            @view.vstack(
              class="w-full gap-1.5 p-2.5 rounded-(--radius-control) bg-surface border border-line",
              [
                @view.label(
                  "Law 3 · Explicit shadowPath Elevation Cards",
                  class="text-[12] font-semibold text-label",
                ),
                @view.hstack(class="w-full flex-row flex-wrap gap-3 py-1", [
                  @view.vstack(
                    class="flex-1 min-w-[120px] p-2.5 rounded-[10px] bg-canvas border border-line shadow-[0px_2px_6px_0px_#00000022]",
                    [
                      @view.label(
                        "Elevation Sm",
                        class="text-[12] font-semibold text-label",
                      ),
                      @view.label(
                        "0 2px 6px",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ],
                  ),
                  @view.vstack(
                    class="flex-1 min-w-[120px] p-2.5 rounded-[10px] bg-canvas border border-line shadow-[0px_6px_16px_0px_#0000002e]",
                    [
                      @view.label(
                        "Elevation Md",
                        class="text-[12] font-semibold text-label",
                      ),
                      @view.label(
                        "0 6px 16px",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ],
                  ),
                  @view.vstack(
                    class="flex-1 min-w-[120px] p-2.5 rounded-[10px] bg-canvas border border-line shadow-[0px_12px_28px_0px_#00000038]",
                    [
                      @view.label(
                        "Elevation Lg",
                        class="text-[12] font-semibold text-label",
                      ),
                      @view.label(
                        "0 12px 28px",
                        class="text-[10px] font-mono text-muted",
                      ),
                    ],
                  ),
                ]),
              ],
            ),
            // Law 4: Offscreen rounded-corner 1px moat
            @view.vstack(
              class="w-full gap-1.5 p-2.5 rounded-(--radius-control) bg-surface border border-line",
              [
                @view.label(
                  "Law 4 · Offscreen Rounded-Corner 1px Moat (clean anti-aliased clip)",
                  class="text-[12] font-semibold text-label",
                ),
                @view.hstack(
                  class="w-full flex-row flex-wrap items-center gap-3",
                  [
                    @view.vstack(
                      class="p-[1px] rounded-[16px] bg-accent overflow-hidden",
                      [
                        @view.vstack(
                          class="px-3 py-2 rounded-[15px] bg-canvas overflow-hidden",
                          [
                            @view.label(
                              "1px Moat Shielded Corner",
                              class="text-[12] font-semibold text-label",
                            ),
                            @view.label(
                              "Zero fringe bleed on HiDPI",
                              class="text-[10px] text-muted",
                            ),
                          ],
                        ),
                      ],
                    ),
                    @view.vstack(
                      class="p-[1px] rounded-[16px] bg-line overflow-hidden",
                      [
                        @view.vstack(
                          class="px-3 py-2 rounded-[15px] bg-gradient-to-r from-indigo-500/20 to-cyan-500/20 overflow-hidden",
                          [
                            @view.label(
                              "Clipped Gradient Surface",
                              class="text-[12] font-semibold text-label",
                            ),
                            @view.label(
                              "corner-round + overflow-hidden",
                              class="text-[10px] text-muted",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
          id="ve-card-iron-laws",
        )

        // Baked Glass 9-slice card grid
        let glass_card = ve_card(
          "Baked Glass 9-Slice Card Grid",
          "Translucent frosted glass tiles over vibrant backdrop exercising 9-slice corner baking.",
          "9-Slice",
          [
            @view.hstack(
              class="w-full p-3 rounded-(--radius-card) bg-gradient-to-r from-sky-500/25 via-indigo-500/20 to-fuchsia-500/25 flex-row flex-wrap gap-3",
              [
                @macos.glass_panel(
                  corner_radius=14.0,
                  padding=12.0,
                  gap=4.0,
                  id="ve-glass-tile-1",
                  children=[
                    @view.label(
                      "Glass Sheet A",
                      class="text-[12] font-bold text-label",
                    ),
                    @view.label(
                      "Radius 14pt · 9-slice",
                      class="text-[11px] text-muted",
                    ),
                  ],
                ),
                @macos.glass_panel(
                  corner_radius=14.0,
                  padding=12.0,
                  gap=4.0,
                  id="ve-glass-tile-2",
                  children=[
                    @view.label(
                      "Glass Sheet B",
                      class="text-[12] font-bold text-label",
                    ),
                    @view.label(
                      "Zero per-frame blur cost",
                      class="text-[11px] text-muted",
                    ),
                  ],
                ),
                @macos.glass_panel(
                  corner_radius=14.0,
                  padding=12.0,
                  gap=4.0,
                  id="ve-glass-tile-3",
                  children=[
                    @view.label(
                      "Glass Sheet C",
                      class="text-[12] font-bold text-label",
                    ),
                    @view.label(
                      "Dark/Light adaptive",
                      class="text-[11px] text-muted",
                    ),
                  ],
                ),
              ],
            ),
          ],
          id="ve-card-baked-glass",
        )

        // 11-cell Conformance preview
        let conf_card = ve_card(
          "11-Cell Pixel Conformance Target",
          "One-click live preview of `conformance.mbt` fiducial sheet (background, pixel_aligned, corner_radius, border, dashed, opacity, group_opacity, clip, shadow, gradient, native button).",
          "11 Cells",
          [
            @view.hstack(class="w-full items-center gap-2 flex-wrap", [
              @components.reactive_dyn(
                fn() {
                  let shown = sig_show_conf.get()
                  @components.button(
                    ctx,
                    if shown {
                      "Hide 11-Cell Conformance Sheet"
                    } else {
                      "Preview 11-Cell Conformance Sheet"
                    },
                    size="sm",
                    variant="primary",
                    on_press=fn(_) {
                      let next = !sig_show_conf.peek()
                      ignore(sig_show_conf.set(next))
                      dispatch(
                        LogEvent(
                          if next {
                            "Conformance Preview: ON"
                          } else {
                            "Conformance Preview: OFF"
                          },
                        ),
                      )
                    },
                    testid="ve-toggle-conformance-btn",
                  )
                },
                key="ve-conf-toggle-dyn",
              ),
              @view.label(
                "CLI: HOLT_CONFORMANCE=1 HoltUiPlayground --headless --frames 3",
                class="text-[11px] font-mono text-muted",
              ),
            ]),
            @components.reactive_show(
              fn() { sig_show_conf.get() },
              fn() {
                @view.vstack(
                  testid="ve-conformance-preview-box",
                  class="w-[364px] h-[504px] rounded-(--radius-card) border border-line overflow-hidden relative",
                  [conformance_app().map(fn(_) { LogEvent("Conformance") })],
                )
              },
              key="ve-conformance-show",
            ),
          ],
          id="ve-card-conformance",
        )

        @view.vstack(
          testid="verify-engine-styles-craft",
          class="w-full gap-3",
          [iron_laws_card, glass_card, conf_card],
        )
      })
    },
    key="verify-engine:styles-craft",
  )
}

///|
fn verify_tailwind_theme_view(
  model : PlaygroundModel,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let sig_pal_idx = @components.owned_signal(0)
      let sig_counter = @components.owned_signal(0)
      let sig_focus_draft = @components.owned_signal(
        "Keep focus during theme swap",
      )
      let sig_last_pass = @components.owned_signal("Idle")

      let trigger_color_only = fn() {
        let next_pal = (sig_pal_idx.peek() + 1) % 3
        ignore(sig_pal_idx.set(next_pal))
        let loc_idx = match model.sig_locale.peek() {
          "zh-CN" => 1
          "ar" => 2
          _ => 0
        }
        @theme.set_app_design_system(stress_design_system(next_pal, loc_idx))
        let pname = stress_palette_name(next_pal)
        ignore(sig_last_pass.set("ColorOnlyThemePass -> \{pname} (0 layout)"))
        dispatch(LogEvent("ColorOnlyThemePass: \{pname}"))
      }

      let trigger_locale = fn(code : String) {
        ignore(
          sig_last_pass.set("LocalePass -> \{code} (state + focus retained)"),
        )
        dispatch(SelectLocale(code))
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let theme_card = ve_card(
          "ColorOnlyThemePass vs LocalePass Arena",
          "Focus the input below and increment state, then switch palette or locale to verify zero-layout swap & focus retention in HUD.",
          "Zero-Layout",
          [
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-2", [
              @components.button(
                ctx,
                "ColorOnlyThemePass (Cycle Palette)",
                size="sm",
                variant="primary",
                on_press=fn(_) { trigger_color_only() },
                testid="ve-theme-color-pass-btn",
              ),
              @components.button(
                ctx,
                "Toggle Dark / Light",
                size="sm",
                variant="secondary",
                on_press=fn(_) {
                  ignore(
                    sig_last_pass.set("Appearance Toggle (ColorOnlyThemePass)"),
                  )
                  dispatch(ToggleTheme)
                },
                testid="ve-theme-dark-btn",
              ),
              @components.button(
                ctx,
                "LocalePass: EN",
                size="sm",
                variant="outline",
                on_press=fn(_) { trigger_locale("en") },
                testid="ve-theme-locale-en",
              ),
              @components.button(
                ctx,
                "LocalePass: 中文",
                size="sm",
                variant="outline",
                on_press=fn(_) { trigger_locale("zh-CN") },
                testid="ve-theme-locale-zh",
              ),
              @components.button(
                ctx,
                "LocalePass: AR (RTL)",
                size="sm",
                variant="outline",
                on_press=fn(_) { trigger_locale("ar") },
                testid="ve-theme-locale-ar",
              ),
            ]),
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-2", [
              ui_input(
                value=sig_focus_draft.peek(),
                placeholder="Focus here before switching theme/locale...",
                class="flex-1 min-w-[200px] h-8 px-3 rounded-(--radius-control) bg-canvas border-(length:--border-w-control) border-line text-label text-[12] focus:border-accent",
                on_input=Some(fn(v) { ignore(sig_focus_draft.set(v)) }),
                id="ve-theme-focus-input",
              ),
              @components.button(
                ctx,
                "+1 State",
                size="sm",
                variant="secondary",
                on_press=fn(_) { ignore(sig_counter.update(fn(c) { c + 1 })) },
                testid="ve-theme-state-inc",
              ),
              @view.dyn_label(
                fn() { "State: \{sig_counter.get()}" },
                testid="ve-theme-state-val",
              )
              |> @view.with_class(
                "text-[12] font-mono font-semibold text-label",
              ),
            ]),
            @view.dyn_label(
              fn() {
                "Last Pass: \{sig_last_pass.get()} · Design: \{model.sig_design.get()} · Locale: \{model.sig_locale.get()}"
              },
              testid="ve-theme-pass-status",
            )
            |> @view.with_class("text-[12] font-mono text-muted"),
          ],
          id="ve-card-theme-pass",
        )

        let bp_card = ve_card(
          "Responsive Breakpoint Indicator",
          "Tracks live `ui_viewport_size()` and `ui_viewport_size_class()` (`Compact < 640`, `Medium 640..1023`, `Expanded >= 1024`).",
          "Responsive",
          [
            @components.reactive_dyn(
              fn() {
                let (vw, vh) = ui_viewport_size()
                let cls = ui_viewport_size_class()
                let cls_name = match cls {
                  Compact => "Compact (< 640pt)"
                  Medium => "Medium (640..1023pt)"
                  Expanded => "Expanded (>= 1024pt)"
                }
                @view.vstack(class="w-full gap-2", [
                  @view.label(
                    "Viewport: \{vw.to_int()} × \{vh.to_int()} pt · Active: \{cls_name}",
                    class="text-[12] font-mono font-semibold text-label",
                    testid="ve-breakpoint-readout",
                  ),
                  @view.hstack(class="w-full flex-row flex-wrap gap-2", [
                    @components.badge(
                      ctx,
                      label="Compact < 640",
                      tone=if cls == Compact { "success" } else { "neutral" },
                    ),
                    @components.badge(
                      ctx,
                      label="Medium 640..1023",
                      tone=if cls == Medium { "success" } else { "neutral" },
                    ),
                    @components.badge(
                      ctx,
                      label="Expanded >= 1024",
                      tone=if cls == Expanded { "success" } else { "neutral" },
                    ),
                  ]),
                ])
              },
              key="ve-vp-size-dyn",
            ),
          ],
          id="ve-card-breakpoints",
        )

        @view.vstack(
          testid="verify-engine-tailwind-theme",
          class="w-full gap-3",
          [theme_card, bp_card],
        )
      })
    },
    key="verify-engine:tailwind-theme",
  )
}

///|
fn verify_stress_5200_view() -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      @view.vstack(testid="verify-engine-stress-5200", class="w-full gap-2", [
        @view.label(
          "Embedded 5,200-row async image+text VirtualList (`stress.mbt`) with ColorOnlyThemePass, LocalePass, and stacked OverlayStack.",
          class="text-[12] text-muted",
        ),
        @view.vstack(
          testid="ve-stress-embed-frame",
          class="w-full h-[520px] rounded-(--radius-card) border border-line overflow-hidden",
          [
            stress_app(row_count=STRESS_ROW_COUNT).map(fn(_) {
              LogEvent("Stress")
            }),
          ],
        ),
      ])
    },
    key="verify-engine:stress-5200",
  )
}

///|
fn verify_task_workbench_view(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.vstack(testid="verify-engine-task-workbench", class="w-full gap-3", [
    ve_card(
      "Filterable Task Queue",
      "Add, complete, and filter tasks across All / Active / Done with live reactive KPIs.",
      "Tasks",
      [reuse_lab_specimen("lab-task-filter", model, pal, dispatch)],
      id="ve-card-wb-tasks",
    ),
    ve_card(
      "Selection & Enter Submit Probe",
      "Tracks caret/selection ranges and submits directly into the task queue.",
      "Input",
      [reuse_lab_specimen("lab-input-selection", model, pal, dispatch)],
      id="ve-card-wb-input",
    ),
    ve_card(
      "Validated Form + Sandbox Persistence",
      "Validates required fields, persists to `FileSandbox`, and toggles embedded Markdown docs.",
      "Form",
      [reuse_lab_specimen("lab-form-spring-docs", model, pal, dispatch)],
      id="ve-card-wb-form",
    ),
  ])
}

///|
fn verify_chat_docs_view(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      let sig_draft = @components.owned_signal("")
      let sig_msgs = @components.owned_signal([
        (
          "Assistant", "Welcome to the Chat + Docs composite scene. Send a message or edit the live RichEditorViewport below.",
        ),
        (
          "You", "Verify native+js markdown rendering and inline rich text selection.",
        ),
        (
          "Assistant", "Both `RichEditorViewport` and `MarkdownDocument` share pure MoonBit layout and text geometry.",
        ),
      ])

      let send_msg = fn() {
        let txt = sig_draft.peek().trim().to_owned()
        let body = if txt == "" { "Ping from Chat Workbench" } else { txt }
        ignore(
          sig_msgs.update(fn(prev) {
            let next = prev.copy()
            next.push(("You", body))
            next
          }),
        )
        ignore(sig_draft.set(""))
        dispatch(LogEvent("ChatDocs send: " + body))
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let chat_card = ve_card(
          "Interactive Chat Thread",
          "Append messages live with keyboard Enter or Send button.",
          "Chat",
          [
            @components.reactive_dyn(
              fn() {
                let msgs = sig_msgs.get()
                let bubbles : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                for i in 0..<msgs.length() {
                  let (sender, body) = msgs[i]
                  let is_me = sender == "You"
                  bubbles.push(
                    @view.hstack(
                      class=if is_me {
                        "w-full justify-end"
                      } else {
                        "w-full justify-start"
                      },
                      [
                        @view.vstack(
                          class=if is_me {
                            "max-w-[380px] px-3 py-2 rounded-(--radius-card) bg-accent gap-0.5"
                          } else {
                            "max-w-[420px] px-3 py-2 rounded-(--radius-card) bg-surface border border-line gap-0.5"
                          },
                          [
                            @view.label(
                              sender,
                              class=if is_me {
                                "text-[10px] font-bold text-on-accent"
                              } else {
                                "text-[10px] font-bold text-muted"
                              },
                            ),
                            @view.label(
                              body,
                              class=if is_me {
                                "text-[12] text-on-accent select-text"
                              } else {
                                "text-[12] text-label select-text"
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                }
                @view.vstack(class="w-full gap-2", bubbles)
              },
              key="ve-chat-msgs-dyn",
            ),
            @view.hstack(class="w-full flex-row items-center gap-2", [
              ui_input(
                value="",
                placeholder="Write a message and press Enter...",
                class="flex-1 min-w-[160px] h-8 px-3 rounded-(--radius-control) bg-canvas border-(length:--border-w-control) border-line text-label text-[12] focus:border-accent",
                on_input=Some(fn(v) { ignore(sig_draft.set(v)) }),
                on_submit=Some(fn(_) { send_msg() }),
                id="ve-chat-input",
              ),
              @components.button(
                ctx,
                "Send",
                size="sm",
                variant="primary",
                on_press=fn(_) { send_msg() },
                testid="ve-chat-send-btn",
              ),
            ]),
          ],
          id="ve-card-chat-thread",
        )

        let docs_card = ve_card(
          "RichEditorViewport + Markdown Document",
          "Side-by-side live rich text editing and streaming-ready Markdown rendering.",
          "Docs",
          [
            @editor.rich_editor_viewport(
              model.rich_editor_ctrl,
              viewport_width=460.0,
              viewport_height=150.0,
              on_change=Some(fn(md) {
                dispatch(LogEvent("ChatDocs Editor len: \{md.length()}"))
              }),
              palette=Some(pal),
              id="ve-chat-rich-editor",
            ),
            @editor.markdown_document(
              "### Architecture Notes\n\n- **Zero-copy** reactive signal graph\n- **CJK混合** spacing & code blocks\n\n```mbt\nlet ok = true\n```",
              streaming=true,
              cjk_spacing=true,
              id="ve-chat-markdown",
            ),
          ],
          id="ve-card-docs-editor",
        )

        @view.vstack(testid="verify-engine-chat-docs", class="w-full gap-3", [
          chat_card, docs_card,
        ])
      })
    },
    key="verify-engine:chat-docs",
  )
}

///|
fn verify_platform_caps_view(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @components.reactive_scoped(
    fn() {
      // Hidden-tab 24px image downgrade state
      let sig_hidden_tab = @components.owned_signal(false)

      // Safe-state Media & WebView demo toggles (default false so headless layout audit never blocks)
      let sig_video_live = @components.owned_signal(false)
      let sig_webview_live = @components.owned_signal(false)

      // ReadyGate(300ms / 1500ms) demo state
      let sig_gate_ready = @components.owned_signal(false)
      let sig_gate_phase = @components.owned_signal("Pending (timeout=300ms)")
      let gate_handle = ReadyGateHandle::new(timeout_ms=300.0)
      let sig_gate_budget = @components.owned_signal(300)

      // NativeSplit toggle state
      let sig_native_split = @components.owned_signal(false)
      let split_sidebar_state = @state.SidebarShellState::new(
        [
          @state.SidebarSection::new("plat", "Platform", [
            @state.SidebarItem::new("caps", "Capabilities"),
            @state.SidebarItem::new("pipe", "Image Pipeline"),
            @state.SidebarItem::new("gate", "ReadyGate"),
          ]),
        ],
        selected_id="caps",
        mode=@state.SidebarMode::Split,
        width=156.0,
        min_width=132.0,
        max_width=220.0,
      )

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let caps_card = ve_card(
          "System, KV, Secret, Clipboard & FileSandbox",
          "Live host capability probes and sandboxed filesystem read/write.",
          "Capabilities",
          [reuse_lab_specimen("lab-caps-probe", model, pal, dispatch)],
          id="ve-card-plat-caps",
        )

        let media_card = ve_card(
          "SVG Data URI, Raw RGBA Canvas & 24px Hidden-Tab Image Downgrade",
          "Exercises inline SVG/RGBA canvas plus async image pipeline 24px decode downgrade for background tabs.",
          "Media",
          [
            reuse_lab_specimen("lab-media-probe", model, pal, dispatch),
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2 pt-1",
              [
                @components.reactive_dyn(
                  fn() {
                    let hidden = sig_hidden_tab.get()
                    @components.button(
                      ctx,
                      if hidden {
                        "Restore Active Tab (72px)"
                      } else {
                        "Simulate Hidden Tab (24px Downgrade)"
                      },
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) {
                        let next = !sig_hidden_tab.peek()
                        ignore(sig_hidden_tab.set(next))
                        dispatch(
                          LogEvent(
                            if next {
                              "ImagePipeline: Hidden Tab 24px"
                            } else {
                              "ImagePipeline: Active Tab 72px"
                            },
                          ),
                        )
                      },
                      testid="ve-img-tab-toggle",
                    )
                  },
                  key="ve-img-tab-toggle-dyn",
                ),
                @view.dyn_label(
                  fn() {
                    if sig_hidden_tab.get() {
                      "Tab: HIDDEN · decode=24×24px (LRU memory saved ~89%)"
                    } else {
                      "Tab: ACTIVE · decode=72×72px (full HiDPI)"
                    }
                  },
                  testid="ve-img-tab-status",
                )
                |> @view.with_class("text-[12] font-mono text-muted"),
              ],
            ),
            @components.reactive_dyn(
              fn() {
                let hidden = sig_hidden_tab.get()
                let sz_cls = if hidden {
                  "w-[24px] h-[24px] rounded-full shrink-0"
                } else {
                  "w-[56px] h-[56px] rounded-full shrink-0"
                }
                let imgs : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                for i in 0..<4 {
                  imgs.push(
                    ui_builder(
                      @view.NativeKind::Image.tag(),
                      "ve-img-pipe-\{i}",
                      sz_cls,
                    )
                    .prop_str("src", stress_avatar_data_uri(i))
                    .prop_str("minDecodePx", if hidden { "24" } else { "72" })
                    .to_node(),
                  )
                }
                @view.hstack(class="w-full items-center gap-3 py-1", imgs)
              },
              key="ve-img-pipe-dyn",
            ),
          ],
          id="ve-card-plat-media",
        )

        let media_webview_card = ve_card(
          "Media & WebView (Safe-State Preview)",
          "Defaults to deterministic zero-I/O preview cards; toggle live `@view.video` and `@view.webview` surfaces on demand.",
          "Media & WebView",
          [
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2",
              [
                @components.reactive_dyn(
                  fn() {
                    let live = sig_video_live.get()
                    @components.button(
                      ctx,
                      if live {
                        "Switch Video to Safe Preview"
                      } else {
                        "Enable Live Video Surface"
                      },
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) {
                        let next = !sig_video_live.peek()
                        ignore(sig_video_live.set(next))
                        dispatch(
                          LogEvent(
                            if next {
                              "Media: Video Live"
                            } else {
                              "Media: Video Safe Preview"
                            },
                          ),
                        )
                      },
                      testid="ve-video-toggle",
                    )
                  },
                  key="ve-video-btn-slot",
                ),
                @components.reactive_dyn(
                  fn() {
                    let live = sig_webview_live.get()
                    @components.button(
                      ctx,
                      if live {
                        "Switch WebView to Safe Preview"
                      } else {
                        "Enable Live WebView Surface"
                      },
                      size="sm",
                      variant="outline",
                      on_press=fn(_) {
                        let next = !sig_webview_live.peek()
                        ignore(sig_webview_live.set(next))
                        dispatch(
                          LogEvent(
                            if next {
                              "WebView: Live HTML"
                            } else {
                              "WebView: Safe Preview"
                            },
                          ),
                        )
                      },
                      testid="ve-webview-toggle",
                    )
                  },
                  key="ve-webview-btn-slot",
                ),
              ],
            ),
            @components.reactive_dyn(
              fn() {
                if sig_video_live.get() {
                  @view.vstack(
                    testid="ve-video-live-wrap",
                    class="w-full p-2.5 gap-1.5 rounded-(--radius-control) bg-surface border border-accent",
                    [
                      @view.hstack(
                        class="w-full items-center justify-between gap-2",
                        [
                          @view.label(
                            "Video Surface (Live)",
                            class="text-[12] font-semibold text-label",
                          ),
                          @components.badge(ctx, label="Live", tone="success"),
                        ],
                      ),
                      @view.custom_view(
                        "video",
                        props=[
                          ("src", Str("about:blank")),
                          ("controls", Bool(true)),
                          ("muted", Bool(true)),
                          ("autoplay", Bool(false)),
                          ("loop", Bool(false)),
                        ],
                        testid="ve-video-live",
                      )
                      |> @view.with_class(
                        "w-full h-[96px] rounded-(--radius-control) bg-canvas border border-line",
                      ),
                    ],
                  )
                } else {
                  @view.hstack(
                    testid="ve-video-safe-preview",
                    class="w-full p-2.5 rounded-(--radius-control) bg-surface border border-line items-center justify-between gap-2",
                    [
                      @view.vstack(class="flex-1 min-w-0 gap-0.5", [
                        @view.label(
                          "Video Player (Safe Preview)",
                          class="text-[12] font-semibold text-label",
                        ),
                        @view.label(
                          "Deterministic poster placeholder · muted=true controls=true",
                          class="text-[11px] font-mono text-muted",
                        ),
                      ]),
                      @components.badge(
                        ctx,
                        label="Safe Preview",
                        tone="neutral",
                      ),
                    ],
                  )
                }
              },
              key="ve-video-slot",
            ),
            @components.reactive_dyn(
              fn() {
                if sig_webview_live.get() {
                  @view.vstack(
                    testid="ve-webview-live-wrap",
                    class="w-full p-2.5 gap-1.5 rounded-(--radius-control) bg-surface border border-accent",
                    [
                      @view.hstack(
                        class="w-full items-center justify-between gap-2",
                        [
                          @view.label(
                            "WebView Surface (Live Inline HTML)",
                            class="text-[12] font-semibold text-label",
                          ),
                          @components.badge(ctx, label="Live", tone="info"),
                        ],
                      ),
                      @view.custom_view(
                        "webview",
                        props=[
                          (
                            "html",
                            Str(
                              "<!doctype html><html><body style='font-family:system-ui;padding:8px'>Holt WebView Ready</body></html>",
                            ),
                          ),
                        ],
                        testid="ve-webview-live",
                      )
                      |> @view.with_class(
                        "w-full h-[96px] rounded-(--radius-control) bg-canvas border border-line",
                      ),
                    ],
                  )
                } else {
                  @view.hstack(
                    testid="ve-webview-safe-preview",
                    class="w-full p-2.5 rounded-(--radius-control) bg-surface border border-line items-center justify-between gap-2",
                    [
                      @view.vstack(class="flex-1 min-w-0 gap-0.5", [
                        @view.label(
                          "Embedded WebView (Safe Preview)",
                          class="text-[12] font-semibold text-label",
                        ),
                        @view.label(
                          "Sandboxed inline HTML preview · zero network I/O on audit",
                          class="text-[11px] font-mono text-muted",
                        ),
                      ]),
                      @components.badge(
                        ctx,
                        label="Safe Preview",
                        tone="neutral",
                      ),
                    ],
                  )
                }
              },
              key="ve-webview-slot",
            ),
          ],
          id="ve-card-media-webview",
        )

        let gate_card = ve_card(
          "ReadyGate (300ms / 1500ms Timeout) Demo",
          "Holds first-frame atomic reveal until `ready()` flips true or timeout elapses, preventing blank-screen deadlock.",
          "ReadyGate",
          [
            @view.hstack(
              class="w-full flex-row flex-wrap items-center gap-1.5",
              [
                @components.button(
                  ctx,
                  "Mark Ready",
                  size="sm",
                  variant="primary",
                  on_press=fn(_) {
                    ignore(sig_gate_ready.set(true))
                    ignore(gate_handle.mark_ready())
                    ignore(sig_gate_phase.set("Ready (atomic reveal)"))
                    dispatch(LogEvent("ReadyGate: Ready"))
                  },
                  testid="ve-gate-ready-btn",
                ),
                @components.button(
                  ctx,
                  "Tick +300ms Timeout",
                  size="sm",
                  variant="secondary",
                  on_press=fn(_) {
                    ignore(sig_gate_budget.set(300))
                    ignore(gate_handle.tick(350.0))
                    ignore(
                      sig_gate_phase.set("TimedOut @ 300ms (fallback revealed)"),
                    )
                    dispatch(LogEvent("ReadyGate: TimedOut 300ms"))
                  },
                  testid="ve-gate-timeout-300-btn",
                ),
                @components.button(
                  ctx,
                  "Tick +1500ms Hard Timeout",
                  size="sm",
                  variant="outline",
                  on_press=fn(_) {
                    ignore(sig_gate_budget.set(1500))
                    ignore(gate_handle.tick(1550.0))
                    ignore(
                      sig_gate_phase.set("TimedOut @ 1500ms (hard ceiling)"),
                    )
                    dispatch(LogEvent("ReadyGate: TimedOut 1500ms"))
                  },
                  testid="ve-gate-timeout-1500-btn",
                ),
              ],
            ),
            @view.dyn_label(
              fn() {
                "Phase: \{sig_gate_phase.get()} · Budget: \{sig_gate_budget.get()}ms"
              },
              testid="ve-gate-status",
            )
            |> @view.with_class("text-[12] font-mono text-label"),
            ui_ready_gate(
              fn() { sig_gate_ready.get() },
              fn() {
                @view.hstack(
                  class="w-full p-2.5 rounded-(--radius-control) bg-surface border border-line items-center justify-between",
                  [
                    @view.label(
                      "ReadyGate Content Mounted (zero skeleton flash)",
                      class="text-[12] text-label font-medium",
                    ),
                    @components.badge(ctx, label="Revealed", tone="success"),
                  ],
                )
              },
              fallback=Some(fn() {
                @view.hstack(
                  class="w-full p-2.5 rounded-(--radius-control) bg-surface border border-line items-center justify-between",
                  [
                    @view.label(
                      "Timeout Fallback Surface Active",
                      class="text-[12] text-muted",
                    ),
                    @components.badge(ctx, label="Fallback", tone="warning"),
                  ],
                )
              }),
              timeout_ms=300.0,
              handle=Some(gate_handle),
              class="w-full",
              tag="ve-ready-gate-demo",
            ),
          ],
          id="ve-card-ready-gate",
        )

        let split_card = ve_card(
          "NativeSplit Sidebar Mode Toggle",
          "Switches `SidebarShell` between portable `Split` and host-reserved `NativeSplit` presentation.",
          "NativeSplit",
          [
            @view.hstack(
              class="w-full items-center justify-between gap-2 flex-wrap",
              [
                @components.reactive_dyn(
                  fn() {
                    let is_native = sig_native_split.get()
                    @components.button(
                      ctx,
                      if is_native {
                        "Mode: NativeSplit (Switch to Split)"
                      } else {
                        "Mode: Split (Switch to NativeSplit)"
                      },
                      size="sm",
                      variant="secondary",
                      on_press=fn(_) {
                        let next = !sig_native_split.peek()
                        ignore(sig_native_split.set(next))
                        dispatch(
                          LogEvent(
                            if next {
                              "SidebarMode: NativeSplit"
                            } else {
                              "SidebarMode: Split"
                            },
                          ),
                        )
                      },
                      testid="ve-native-split-toggle",
                    )
                  },
                  key="ve-native-split-toggle-dyn",
                ),
                @view.dyn_label(
                  fn() {
                    if sig_native_split.get() {
                      "Active: SidebarMode::NativeSplit"
                    } else {
                      "Active: SidebarMode::Split"
                    }
                  },
                  testid="ve-native-split-status",
                )
                |> @view.with_class("text-[12] font-mono text-muted"),
              ],
            ),
            @components.reactive_dyn(
              fn() {
                let mode = if sig_native_split.get() {
                  @state.SidebarMode::NativeSplit
                } else {
                  @state.SidebarMode::Split
                }
                @view.vstack(
                  class="w-full h-[148px] rounded-(--radius-control) border border-line overflow-hidden",
                  [
                    @components.sidebar_shell(
                      split_sidebar_state,
                      fn() {
                        @view.vstack(class="p-3 gap-1", [
                          @view.label(
                            if mode == @state.SidebarMode::NativeSplit {
                              "NativeSplit Detail Pane"
                            } else {
                              "Portable Split Detail Pane"
                            },
                            class="text-[12] font-semibold text-label",
                          ),
                          @view.label(
                            "Preserves sidebar navigation geometry on macOS & JS.",
                            class="text-[11px] text-muted",
                          ),
                        ])
                      },
                      mode=Some(mode),
                      on_select=Some(fn(sid) {
                        dispatch(LogEvent("NativeSplit select: " + sid))
                      }),
                      id="ve-native-split-shell",
                    ),
                  ],
                )
              },
              key="ve-native-split-wrap",
            ),
          ],
          id="ve-card-native-split",
        )

        @view.vstack(
          testid="verify-engine-platform-caps",
          class="w-full gap-3",
          [caps_card, media_card, media_webview_card, gate_card, split_card],
        )
      })
    },
    key="verify-engine:platform-caps",
  )
}

///|
/// Track 3 (`verify-lists-styling-platform`) specimen router.
pub fn try_verify_engine_view(
  id : String,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv]? {
  match id {
    "lists-scale" => Some(verify_lists_scale_view(dispatch))
    "styles-craft" => Some(verify_styles_craft_view(dispatch))
    "tailwind-theme" => Some(verify_tailwind_theme_view(model, dispatch))
    "stress-5200" => Some(verify_stress_5200_view())
    "task-workbench" => Some(verify_task_workbench_view(model, pal, dispatch))
    "chat-docs" => Some(verify_chat_docs_view(model, pal, dispatch))
    "platform-caps" => Some(verify_platform_caps_view(model, pal, dispatch))
    "motion-springs" => Some(verify_motion_springs_view(dispatch))
    "motion-presence" => Some(verify_motion_presence_view(dispatch))
    "motion-layout" => Some(verify_motion_layout_view(dispatch))
    "motion-gestures" => Some(verify_motion_gestures_view(dispatch))
    _ => None
  }
}
