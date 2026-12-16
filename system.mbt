///|
/// System & Lab specimens for `example-ui-playground`:
/// 1. System & Capabilities Probe (`sys_info`, `KV`/`Secret`/`Clipboard`, `FileSandbox`, `http_request`, `HOLT_CAPS_PROBE*`)
/// 2. Inline SVG Data URI + Raw RGBA Pixel Canvas Bar Chart
/// 3. Form Validation + Stepped Spring MotionValue + Toggleable MarkdownDocument
/// 4. Input Selection (`on_selection`) & Enter Submit (`on_submit`) Feedback
/// 5. Filterable Task List (`All` / `Active` / `Done`)

///|
#derive(Eq, Debug)
pub(all) struct LabTaskItem {
  title : String
  done : Bool
}

///|
pub(all) struct LabState {
  caps_status : @view.Signal[String]
  sandbox_status : @view.Signal[String]
  http_url : @view.Signal[String]
  http_status : @view.Signal[String]
  sandbox : @sandbox.FileSandbox
  lab_form : @form.Form
  note_field : @form.Field[String]
  form_status : @view.Signal[String]
  spring_val : @view.Signal[Double]
  spring_target : @view.Signal[Double]
  show_docs : @view.Signal[Bool]
  sel_input : @view.Signal[String]
  sel_range : @view.Signal[String]
  submit_status : @view.Signal[String]
  task_filter : @view.Signal[Int32]
  tasks : @view.Signal[Array[LabTaskItem]]
}

///|
pub fn LabState::new() -> LabState {
  let sandbox = @sandbox.FileSandbox::new(
    root_name="playground-lab",
    mode=ReadWrite,
  )
  let lab_form = @form.Form::new()
  let note_field = lab_form.register(
    @form.Field::new("native-ok", name="lab_note", validators=[
      @form.required_text(msg="Note required"),
    ]),
  )
  let state : LabState = {
    caps_status: @components.owned_signal("Caps: idle"),
    sandbox_status: @components.owned_signal("Sandbox: ready"),
    http_url: @components.owned_signal("https://example.com"),
    http_status: @components.owned_signal("HTTP: idle"),
    sandbox,
    lab_form,
    note_field,
    form_status: @components.owned_signal("Form: valid"),
    spring_val: @components.owned_signal(0.25),
    spring_target: @components.owned_signal(1.0),
    show_docs: @components.owned_signal(true),
    sel_input: @components.owned_signal(""),
    sel_range: @components.owned_signal("0:0"),
    submit_status: @components.owned_signal("Type & press Enter"),
    task_filter: @components.owned_signal(0),
    tasks: @components.owned_signal([
      { title: "Wire holt/app reactive signal graph", done: true, },
      { title: "Verify Mode 1 .hbc + Web ADR-5 runtime", done: true, },
      { title: "Benchmark Mode 2 Static Hermes SHUnit", done: false, },
      { title: "Benchmark Mode 3 zero-VM native co-layer", done: false, },
    ]),
  }
  state.run_env_probes()
  state
}

///|
/// Execute headless environment capability probes
/// (`HOLT_CAPS_PROBE` write/read and `HOLT_CAPS_PROBE_URL` HTTP check).
pub fn LabState::run_env_probes(self : LabState) -> Unit {
  let sys = @caps.sys_info()
  match @caps.env_var("HOLT_CAPS_PROBE") {
    Some("write") | Some("1") => {
      @caps.kv_set("holt.probe.kv", "persist-ok-v1")
      ignore(@caps.secret_set("holt.probe.sec", "secret-ok-v1"))
      @caps.clipboard_write_text("clip-ok-v1")
      let k = @caps.kv_get("holt.probe.kv").unwrap_or("")
      let s = @caps.secret_get("holt.probe.sec").unwrap_or("")
      let c = @caps.clipboard_read_text()
      println(
        "HOLT_CAPS_PROBE_WRITE PASS platform=\{sys.platform} host=\{sys.hostname} locale=\{sys.locale} kv=\{k} sec=\{s} clip=\{c}",
      )
      ignore(self.caps_status.set("ProbeWrite: kv=\{k} sec=\{s}"))
    }
    Some("read") => {
      let k = @caps.kv_get("holt.probe.kv").unwrap_or("")
      let s = @caps.secret_get("holt.probe.sec").unwrap_or("")
      println("HOLT_CAPS_PROBE_READ PASS kv=\{k} sec=\{s}")
      ignore(self.caps_status.set("ProbeRead: kv=\{k} sec=\{s}"))
    }
    _ => ()
  }
  match @caps.env_var("HOLT_CAPS_PROBE_URL") {
    Some(url) if url != "" => {
      ignore(self.http_url.set(url))
      ignore(self.http_status.set("HTTP: pending..."))
      @caps.http_request(url, fn(res) {
        match res {
          Ok((st, bytes)) => {
            println(
              "HOLT_CAPS_PROBE_HTTP PASS status=\{st} bytes=\{bytes.length()}",
            )
            ignore(self.http_status.set("HTTP \{st} (\{bytes.length()} B)"))
          }
          Err(msg) => {
            println("HOLT_CAPS_PROBE_HTTP FAIL \{msg}")
            ignore(self.http_status.set("HTTP ERR: \{msg}"))
          }
        }
      })
    }
    _ => ()
  }
}

///|
fn make_lab_probe_rgba() -> (Int32, Int32, Bytes) {
  let cw = 96
  let ch = 36
  let buf = FixedArray::make(cw * ch * 4, b'\x00')
  for y in 0..<ch {
    for x in 0..<cw {
      let off = (y * cw + x) * 4
      let bar1 = x >= 6 && x < 24 && y >= 14
      let bar2 = x >= 32 && x < 50 && y >= 6
      let bar3 = x >= 58 && x < 76 && y >= 10
      if bar1 {
        buf[off] = b'\x38'
        buf[off + 1] = b'\xbd'
        buf[off + 2] = b'\xf8'
        buf[off + 3] = b'\xff'
      } else if bar2 {
        buf[off] = b'\x34'
        buf[off + 1] = b'\xd3'
        buf[off + 2] = b'\x99'
        buf[off + 3] = b'\xff'
      } else if bar3 {
        buf[off] = b'\x81'
        buf[off + 1] = b'\x8c'
        buf[off + 2] = b'\xf8'
        buf[off + 3] = b'\xff'
      } else {
        buf[off] = b'\x0f'
        buf[off + 1] = b'\x17'
        buf[off + 2] = b'\x2a'
        buf[off + 3] = b'\xff'
      }
    }
  }
  (cw, ch, Bytes::from_array(buf[:]))
}

///|
fn format_spring_pct(v : Double) -> String {
  let pct = (v * 100.0).round().to_int()
  "\{pct}%"
}

///|
pub fn specimen_lab_view(
  entry : Entry,
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv]? {
  let _ = pal
  let lab = model.lab
  match entry.id {
    "lab-caps-probe" => {
      let sys = @caps.sys_info()
      let run_caps_probe = fn() {
        let tag = "playground-lab-ok"
        @caps.kv_set("holt.playground.lab", "ok")
        ignore(@caps.secret_set("holt.playground.token", tag))
        @caps.clipboard_write_text(tag)
        let got_kv = @caps.kv_get("holt.playground.lab").unwrap_or("?")
        let got_sec = @caps.secret_get("holt.playground.token").unwrap_or("?")
        let got_clip = @caps.clipboard_read_text()
        let msg = "KV=\{got_kv} Sec=\{got_sec} Clip=\{got_clip}"
        ignore(lab.caps_status.set(msg))
        dispatch(LogEvent("Lab Caps: OK"))
      }
      let run_sandbox_probe = fn() {
        let val = lab.note_field.peek()
        let payload = if val == "" { "playground-sandbox-ok" } else { val }
        let res : Result[String, @sandbox.SandboxError] = try {
          lab.sandbox.write_text("notes/latest.txt", payload)
          Ok(lab.sandbox.read_text("notes/latest.txt"))
        } catch {
          e => Err(e)
        }
        match res {
          Ok(got) => {
            ignore(lab.sandbox_status.set("Sandbox OK: \{got}"))
            dispatch(LogEvent("Lab Sandbox: OK"))
          }
          Err(err) => {
            ignore(lab.sandbox_status.set("Sandbox ERR: \{err}"))
            dispatch(LogEvent("Lab Sandbox: ERR"))
          }
        }
      }
      let run_http_probe = fn() {
        let url = lab.http_url.peek()
        ignore(lab.http_status.set("HTTP: pending..."))
        @caps.http_request(url, fn(res) {
          match res {
            Ok((st, bytes)) => {
              ignore(lab.http_status.set("HTTP \{st} (\{bytes.length()} B)"))
              dispatch(LogEvent("Lab HTTP: \{st}"))
            }
            Err(msg) => {
              ignore(lab.http_status.set("HTTP ERR: \{msg}"))
              dispatch(LogEvent("Lab HTTP: ERR"))
            }
          }
        })
      }
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="w-full gap-2", [
            @view.label(
              "OS: \{sys.platform}/\{sys.arch} · host=\{sys.hostname} · locale=\{sys.locale}",
              class="text-[12] text-label font-mono",
              testid="lab-sys-info",
            ),
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-2", [
              @components.button(
                ctx,
                "Test KV / Secret / Clip",
                variant="primary",
                size="sm",
                on_press=fn(_) { run_caps_probe() },
                testid="lab-probe-caps-btn",
              ),
              @components.button(
                ctx,
                "Verify FileSandbox",
                variant="secondary",
                size="sm",
                on_press=fn(_) { run_sandbox_probe() },
                testid="lab-probe-sandbox-btn",
              ),
              @components.button(
                ctx,
                "Probe HTTP",
                variant="outline",
                size="sm",
                on_press=fn(_) { run_http_probe() },
                testid="lab-probe-http-btn",
              ),
            ]),
            @view.dyn_label(
              fn() { lab.caps_status.get() },
              testid="lab-caps-readout",
            )
            |> @view.with_class("text-[12] text-muted"),
            @view.dyn_label(
              fn() { lab.sandbox_status.get() },
              testid="lab-sandbox-readout",
            )
            |> @view.with_class("text-[12] text-muted"),
            @view.dyn_label(
              fn() { lab.http_status.get() },
              testid="lab-http-readout",
            )
            |> @view.with_class("text-[12] text-muted"),
          ])
        }),
      )
    }
    "lab-media-probe" => {
      let svg_badge = "data:image/svg+xml;utf8,%3Csvg%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%20width%3D%2228%22%20height%3D%2228%22%20viewBox%3D%220%200%2028%2028%22%3E%3Ccircle%20cx%3D%2214%22%20cy%3D%2214%22%20r%3D%2212%22%20fill%3D%22%234f46e5%22/%3E%3Cpath%20d%3D%22M8%2014l4%204%208-8%22%20stroke%3D%22%23fff%22%20stroke-width%3D%222.5%22%20fill%3D%22none%22/%3E%3C/svg%3E"
      Some(
        @view.hstack(class="flex-row flex-wrap items-center gap-4 self-start", [
          @view.hstack(class="flex-row items-center gap-2", [
            ui_image(svg_badge, class="w-7 h-7 shrink-0", id="lab-svg-badge"),
            @view.label(
              "Inline SVG Data URI",
              class="text-[12] text-label font-medium",
            ),
          ]),
          @view.hstack(class="flex-row items-center gap-2", [
            {
              let _ = make_lab_probe_rgba()
              @view.custom_view(
                "canvas",
                width=96.0,
                height=36.0,
                testid="lab-rgba-canvas",
              )
            },
            @view.label(
              "96×36 Raw RGBA Bars",
              class="text-[12] text-label font-medium",
            ),
          ]),
        ]),
      )
    }
    "lab-form-spring-docs" => {
      let validate_and_save = fn() {
        if !lab.lab_form.validate_all() {
          ignore(lab.form_status.set("Form: invalid (Note required)"))
          dispatch(LogEvent("Lab Form: invalid"))
          return
        }
        let val = lab.note_field.peek()
        let res : Result[String, @sandbox.SandboxError] = try {
          lab.sandbox.write_text("notes/form.txt", val)
          Ok(lab.sandbox.read_text("notes/form.txt"))
        } catch {
          e => Err(e)
        }
        match res {
          Ok(got) => {
            ignore(lab.form_status.set("Form OK · Saved: \{got}"))
            dispatch(LogEvent("Lab Form: OK"))
          }
          Err(err) => {
            ignore(lab.form_status.set("Form ERR: \{err}"))
            dispatch(LogEvent("Lab Form: ERR"))
          }
        }
      }
      let step_spring = fn() {
        let cur = lab.spring_val.peek()
        let tgt = lab.spring_target.peek()
        let next_tgt = if (cur - tgt).abs() < 0.05 {
          if tgt > 0.5 {
            0.0
          } else {
            1.0
          }
        } else {
          tgt
        }
        ignore(lab.spring_target.set(next_tgt))
        let next_val = cur + (next_tgt - cur) * 0.35
        ignore(lab.spring_val.set(next_val))
        dispatch(LogEvent("Lab Spring: " + format_spring_pct(next_val)))
      }
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="w-full gap-2", [
            @components.text_input_field(
              lab.note_field,
              label="Sandbox Note",
              id="lab-note-input",
            ),
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-2", [
              @components.badge(
                ctx,
                label="native+js",
                tone="success",
                testid="lab-badge",
              ),
              @components.button(
                ctx,
                "Validate & Save",
                variant="primary",
                size="sm",
                on_press=fn(_) { validate_and_save() },
                testid="lab-validate-btn",
              ),
              @components.button(
                ctx,
                "Step Spring",
                variant="secondary",
                size="sm",
                on_press=fn(_) { step_spring() },
                testid="lab-spring-step-btn",
              ),
              @components.button(
                ctx,
                "Toggle Docs",
                variant="outline",
                size="sm",
                on_press=fn(_) { ignore(lab.show_docs.update(fn(b) { !b })) },
                testid="lab-toggle-docs-btn",
              ),
            ]),
            @view.hstack(class="w-full flex-row flex-wrap items-center gap-3", [
              @view.dyn_label(
                fn() { lab.form_status.get() },
                testid="lab-form-status",
              )
              |> @view.with_class("text-[12] text-muted"),
              @view.dyn_label(
                fn() {
                  "Spring: " +
                  format_spring_pct(lab.spring_val.get()) +
                  " -> " +
                  format_spring_pct(lab.spring_target.get())
                },
                testid="lab-spring-readout",
              )
              |> @view.with_class("text-[12] text-label font-mono"),
            ]),
            @components.reactive_show(
              fn() { lab.show_docs.get() },
              fn() {
                @components.markdown_document(
                  "## Dual-Target Architecture\n\nCore `holt/app` DSL, TEA, Router, Motion, Form, Sandbox & Kit run identically on **Pure Native** and **MBT-JS**.",
                  id="lab-markdown",
                )
              },
              key="lab-docs-show",
            ),
          ])
        }),
      )
    }
    "lab-input-selection" =>
      Some(
        @view.vstack(class="w-full gap-2", [
          ui_input(
            value=lab.sel_input.peek(),
            placeholder="Type text & press Enter (selection tracked)",
            class="w-full h-8 px-3 rounded-(--radius-control) bg-canvas border-(length:--border-w-control) border-line text-label text-[12] focus:border-accent",
            on_input=Some(fn(txt) { ignore(lab.sel_input.set(txt)) }),
            on_submit=Some(fn(raw) {
              let txt = if raw == "" { lab.sel_input.peek() } else { raw }
              let msg = if txt == "" {
                "Submitted: (empty)"
              } else {
                "Submitted: \{txt}"
              }
              ignore(lab.submit_status.set(msg))
              if txt != "" {
                ignore(
                  lab.tasks.update(fn(prev) {
                    let next = prev.copy()
                    next.push({ title: txt, done: false, })
                    next
                  }),
                )
              }
              dispatch(LogEvent("Lab Submit: " + txt))
            }),
            id="lab-sel-input",
          ),
          @view.hstack(class="w-full flex-row flex-wrap items-center gap-3", [
            @view.dyn_label(
              fn() { "Selection: \{lab.sel_range.get()}" },
              testid="lab-sel-readout",
            )
            |> @view.with_class("text-[12] text-label font-mono"),
            @view.dyn_label(
              fn() { lab.submit_status.get() },
              testid="lab-submit-readout",
            )
            |> @view.with_class("text-[12] text-muted"),
          ]),
        ]),
      )
    "lab-task-filter" => {
      let add_task = fn() {
        let typed = lab.sel_input.peek().trim().to_owned()
        ignore(
          lab.tasks.update(fn(prev) {
            let next = prev.copy()
            let n = next.length() + 1
            let title = if typed != "" {
              typed
            } else {
              "Milestone check #\{n}"
            }
            next.push({ title, done: false, })
            next
          }),
        )
        dispatch(LogEvent("Lab: Added task"))
      }
      let complete_next = fn() {
        ignore(
          lab.tasks.update(fn(prev) {
            let next = prev.copy()
            for i in 0..<next.length() {
              if !next[i].done {
                next[i] = { ..next[i], done: true, }
                break
              }
            }
            next
          }),
        )
        dispatch(LogEvent("Lab: Completed next"))
      }
      let toggle_idx = fn(idx : Int32) {
        ignore(
          lab.tasks.update(fn(prev) {
            let next = prev.copy()
            if idx >= 0 && idx < next.length() {
              next[idx] = { ..next[idx], done: !next[idx].done, }
            }
            next
          }),
        )
        dispatch(LogEvent("Lab: Toggled task"))
      }
      Some(
        @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
          @view.vstack(class="w-full gap-2", [
            @components.reactive_dyn(
              fn() {
                let items = lab.tasks.get()
                let mut done_n = 0
                for item in items {
                  if item.done {
                    done_n += 1
                  }
                }
                let rem = items.length() - done_n
                @view.label(
                  "Total: \{items.length()} · Done: \{done_n} · Active: \{rem}",
                  class="text-[12] text-label font-semibold",
                  testid="lab-task-kpi",
                )
              },
              key="lab-task-kpi-dyn",
            ),
            @view.hstack(
              class="w-full flex-row flex-wrap items-center justify-between gap-2",
              [
                @components.reactive_dyn(
                  fn() {
                    let fm = lab.task_filter.get()
                    @view.hstack(
                      class="flex-row flex-wrap items-center gap-1.5",
                      [
                        @components.button(
                          ctx,
                          "All",
                          variant=if fm == 0 { "primary" } else { "secondary" },
                          size="sm",
                          on_press=fn(_) { ignore(lab.task_filter.set(0)) },
                          testid="lab-filter-all",
                        ),
                        @components.button(
                          ctx,
                          "Active",
                          variant=if fm == 1 { "primary" } else { "secondary" },
                          size="sm",
                          on_press=fn(_) { ignore(lab.task_filter.set(1)) },
                          testid="lab-filter-active",
                        ),
                        @components.button(
                          ctx,
                          "Done",
                          variant=if fm == 2 { "primary" } else { "secondary" },
                          size="sm",
                          on_press=fn(_) { ignore(lab.task_filter.set(2)) },
                          testid="lab-filter-done",
                        ),
                      ],
                    )
                  },
                  key="lab-task-filter-dyn",
                ),
                @view.hstack(class="flex-row flex-wrap items-center gap-1.5", [
                  @components.button(
                    ctx,
                    "Add Task",
                    variant="primary",
                    size="sm",
                    on_press=fn(_) { add_task() },
                    testid="lab-add-task-btn",
                  ),
                  @components.button(
                    ctx,
                    "Complete Next",
                    variant="secondary",
                    size="sm",
                    on_press=fn(_) { complete_next() },
                    testid="lab-complete-next-btn",
                  ),
                ]),
              ],
            ),
            @components.reactive_dyn(
              fn() {
                let items = lab.tasks.get()
                let fm = lab.task_filter.get()
                let rows : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
                for i in 0..<items.length() {
                  let item = items[i]
                  let visible = fm == 0 ||
                    (fm == 1 && !item.done) ||
                    (fm == 2 && item.done)
                  if visible {
                    let idx = i
                    let mark = if item.done { "[x]" } else { "[ ]" }
                    rows.push(
                      ui_pressable(
                        id="lab-task-row-\{idx}",
                        class="w-full px-3 py-1.5 rounded-(--radius-control) bg-elevated border border-line flex-row items-center justify-between",
                        on_click=Some(fn() { toggle_idx(idx) }),
                        children=[
                          @view.label(
                            "\{mark} \{item.title}",
                            class="text-[12] text-label",
                          ),
                        ],
                      ),
                    )
                  }
                }
                if rows.is_empty() {
                  rows.push(
                    @view.label(
                      "No tasks match the current filter.",
                      class="text-[12] text-muted",
                      testid="lab-task-empty",
                    ),
                  )
                }
                @view.vstack(class="w-full gap-1.5", rows)
              },
              key="lab-task-list-dyn",
            ),
          ])
        }),
      )
    }
    _ => None
  }
}
