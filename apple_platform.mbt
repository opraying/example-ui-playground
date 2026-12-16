///|
/// Apple Platform interactive demo:
/// routes, sandboxed file+db counter, knob drag clamp, i18n catalog (`en`/`zh-Hans`/`zh-TW`/`ja`),
/// and Effect UI lab component hosted inside `example-ui-playground`.

///|
pub fn build_apple_lab_catalog() -> Map[(String, String), Map[String, String]] {
  let cat : Map[(String, String), Map[String, String]] = Map([])
  let en : Map[String, String] = Map([
    ("overview.title", "Native macOS host"),
    (
      "overview.body", "One window. Metal paints the Verx tree. AppKit sits on top for chrome and widgets.",
    ),
    ("overview.tag", "{{locale}} · {{language}}"),
    ("menu.system", "System"),
    ("menu.back", "Back"),
    ("menu.hostDetail", "Host Detail"),
    ("host.title", "Host data"),
    ("host.detail", "Host detail"),
    ("host.open", "Open detail"),
    ("host.add", "Add one"),
    ("host.summary", "File {{file}} · DB {{db}}"),
    ("files_one", "{{count}} file"),
    ("files_other", "{{count}} files"),
  ])
  let zh_hans : Map[String, String] = Map([
    ("overview.title", "你好"),
    ("overview.tag", "中文 {{language}}"),
    ("host.title", "中文"),
    ("files_other", "{{count}} 个人"),
  ])
  let zh_tw : Map[String, String] = Map([
    ("overview.title", "中文"),
    ("overview.tag", "中文 {{language}}"),
    ("host.title", "你好"),
    ("files_other", "{{count}} 人"),
  ])
  let ja : Map[String, String] = Map([
    ("overview.title", "こんにちは"),
    ("overview.tag", "日本語 {{language}}"),
    ("host.title", "日本語"),
    ("files_other", "{{count}} 件"),
  ])
  cat.set((@i18n.canonicalize("en"), "translation"), en)
  cat.set((@i18n.canonicalize("zh-Hans"), "translation"), zh_hans)
  cat.set((@i18n.canonicalize("zh-TW"), "translation"), zh_tw)
  cat.set((@i18n.canonicalize("ja"), "translation"), ja)
  cat
}

///|
pub fn translate_apple_lab(
  catalog : Map[(String, String), Map[String, String]],
  lang : String,
  key : String,
  vars~ : Map[String, String] = Map([]),
  count~ : Int32? = None,
) -> String {
  let category = match count {
    Some(n) => {
      vars.set("count", "\{n}")
      Some(@i18n.plural(lang, n.to_double()))
    }
    None => None
  }
  @i18n.lookup(catalog, key, lang, "en", "translation", category, vars)
}

///|
#derive(Eq)
pub(all) enum AppleLabRoute {
  Actions
  Appearance
  Privacy
  Observe
  Defaults
  Host
  HostDetail
}

///|
pub fn apple_lab_route_path(r : AppleLabRoute) -> String {
  match r {
    Actions => "/system"
    Appearance => "/system/appearance"
    Privacy => "/system/privacy"
    Observe => "/system/observe"
    Defaults => "/system/defaults"
    Host => "/system/host"
    HostDetail => "/system/host-detail"
  }
}

///|
pub fn apple_lab_route_label(r : AppleLabRoute) -> String {
  match r {
    Actions => "Overview"
    Appearance => "Appearance"
    Privacy => "Privacy"
    Observe => "Observe"
    Defaults => "Defaults"
    Host => "Host"
    HostDetail => "HostDetail"
  }
}

///|
pub fn all_apple_lab_routes() -> Array[AppleLabRoute] {
  [Actions, Appearance, Privacy, Observe, Defaults, Host, HostDetail]
}

///|
pub const APPLE_LAB_KNOB_WIDTH : Double = 28.0

///|
pub fn clamp_apple_knob_offset(
  finger_x : Double,
  track_x : Double,
  track_w : Double,
) -> Double {
  if track_w <= APPLE_LAB_KNOB_WIDTH {
    return 0.0
  }
  let raw = finger_x - APPLE_LAB_KNOB_WIDTH / 2.0
  let max_left = track_x + track_w - APPLE_LAB_KNOB_WIDTH
  let clamped = if raw < track_x {
    track_x
  } else if raw > max_left {
    max_left
  } else {
    raw
  }
  (clamped - track_x).round()
}

///|
pub struct AppleHostCountsStore {
  sandbox : @sandbox.FileSandbox
  mut file_value : String
  mut db_count : Int32
}

///|
pub fn AppleHostCountsStore::new() -> AppleHostCountsStore {
  let sb = @sandbox.FileSandbox::new(
    root_name="apple-lab",
    mode=ReadWrite,
    quota_bytes=Some(4096L),
  )
  sb.write_text("counter.txt", "0") catch {
    _ => ()
  }
  { sandbox: sb, file_value: "0", db_count: 0, }
}

///|
pub fn AppleHostCountsStore::increment(self : AppleHostCountsStore) -> Unit {
  let cur = self.db_count + 1
  self.db_count = cur
  let next_str = "\{cur}"
  self.sandbox.write_text("counter.txt", next_str) catch {
    _ => ()
  }
  self.file_value = self.sandbox.read_text("counter.txt") catch {
    _ => next_str
  }
}

///|
pub(all) enum AppleLabMsg {
  Navigate(AppleLabRoute)
  PopRoute
  SetScheme(@theme.ColorScheme)
  SetLanguage(String)
  DragKnob(Double)
  IncrementHostCount
  ResetDefaults
  TogglePrivacyPermission(String)
  RecordObserve(String)
}

///|
pub(all) struct AppleLabModel {
  stack : Array[AppleLabRoute]
  scheme : @theme.ColorScheme
  lang : String
  knob_x : Double
  counts : AppleHostCountsStore
  privacy_mic : Bool
  privacy_camera : Bool
  observe_events : Array[String]
  defaults_prefix : String
  catalog : Map[(String, String), Map[String, String]]
}

///|
pub fn initial_apple_lab_model() -> AppleLabModel {
  {
    stack: [Actions],
    scheme: @theme.ColorScheme::System,
    lang: "en",
    knob_x: 16.0,
    counts: AppleHostCountsStore::new(),
    privacy_mic: false,
    privacy_camera: true,
    observe_events: ["boot: apple-platform ready"],
    defaults_prefix: "holt.lab",
    catalog: build_apple_lab_catalog(),
  }
}

///|
pub fn AppleLabModel::current_route(self : AppleLabModel) -> AppleLabRoute {
  self.stack[self.stack.length() - 1]
}

///|
pub fn AppleLabModel::can_pop(self : AppleLabModel) -> Bool {
  self.stack.length() > 1
}

///|
pub fn update_apple_lab(
  ctx : @effect_ui.UpdateCtx[Unit, AppleLabModel, AppleLabMsg, @effect_ui.NoEnv],
  msg : AppleLabMsg,
) -> @effect_ui.UpdateStep[AppleLabModel, AppleLabMsg, @effect_ui.NoEnv] {
  let model = ctx.model()
  match msg {
    Navigate(route) => {
      if model.current_route() == route {
        return ctx.set(model)
      }
      let next = model.stack.copy()
      next.push(route)
      ctx.set({ ..model, stack: next, })
    }
    PopRoute => {
      if model.stack.length() <= 1 {
        return ctx.set(model)
      }
      let next = model.stack.copy()
      ignore(next.pop())
      ctx.set({ ..model, stack: next, })
    }
    SetScheme(sc) => ctx.set({ ..model, scheme: sc, })
    SetLanguage(lang) => ctx.set({ ..model, lang, })
    DragKnob(finger_x) => {
      let next_x = clamp_apple_knob_offset(finger_x, 0.0, 240.0)
      ctx.set({ ..model, knob_x: next_x, })
    }
    IncrementHostCount => {
      model.counts.increment()
      let evs = model.observe_events.copy()
      evs.push("host.add -> \{model.counts.file_value}")
      ctx.set({ ..model, observe_events: evs, })
    }
    ResetDefaults =>
      ctx.set({ ..model, lang: "en", scheme: @theme.ColorScheme::System, })
    TogglePrivacyPermission(kind) =>
      if kind == "mic" {
        ctx.set({ ..model, privacy_mic: !model.privacy_mic, })
      } else {
        ctx.set({ ..model, privacy_camera: !model.privacy_camera, })
      }
    RecordObserve(ev) => {
      let evs = model.observe_events.copy()
      evs.push(ev)
      ctx.set({ ..model, observe_events: evs, })
    }
  }
}

///|
let apple_lab_msg_key : @view.SlotKey[AppleLabMsg] = @view.SlotKey::new()

///|
pub fn view_apple_lab(
  model : AppleLabModel,
  dispatch : (AppleLabMsg) -> Unit,
) -> @view.ViewNode[AppleLabMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=apple_lab_msg_key, fn(ctx) {
    let route = model.current_route()
    let _router = @router.Router::new(@router.RouteEntry::new("system", route))

    let nav_chips : Array[@view.ViewNode[AppleLabMsg, @view.NoEnv]] = []
    for r in all_apple_lab_routes() {
      let target = r
      nav_chips.push(
        @components.chip(
          ctx,
          apple_lab_route_label(target),
          selected=route == target,
          on_press=fn() { dispatch(Navigate(target)) },
          testid="lab-nav-" + apple_lab_route_label(target),
        ),
      )
    }

    let vars : Map[String, String] = Map([
      ("locale", model.lang),
      ("language", model.lang),
      ("file", model.counts.file_value),
      ("db", "\{model.counts.db_count}"),
    ])
    let title = translate_apple_lab(
      model.catalog,
      model.lang,
      "overview.title",
      vars~,
    )
    let body_txt = translate_apple_lab(
      model.catalog,
      model.lang,
      "overview.body",
      vars~,
    )

    let screen_body = match route {
      Actions =>
        @components.card(
          ctx,
          title~,
          subtitle=apple_lab_route_path(route),
          id="lab-screen-actions",
          content_key=apple_lab_msg_key,
          children=[
            @view.label(body_txt, class="text-xs text-muted"),
            @view.hstack(class="gap-2 flex-wrap", [
              @components.button(
                ctx,
                "Open Host",
                size="sm",
                on_press=fn(_) { dispatch(Navigate(Host)) },
                testid="btn-go-host",
              ),
              @components.button(
                ctx,
                "Observe",
                size="sm",
                variant="secondary",
                on_press=fn(_) { dispatch(RecordObserve("manual ping")) },
                testid="btn-ping",
              ),
            ]),
          ],
        )
      Appearance =>
        @components.card(
          ctx,
          title="Appearance",
          subtitle=@theme.scheme_label(model.scheme),
          id="lab-screen-appearance",
          content_key=apple_lab_msg_key,
          children=[
            @view.hstack(class="gap-2 flex-wrap", [
              @components.chip(
                ctx,
                "System",
                selected=model.scheme == @theme.ColorScheme::System,
                on_press=fn() {
                  dispatch(SetScheme(@theme.ColorScheme::System))
                },
                testid="scheme-system",
              ),
              @components.chip(
                ctx,
                "Light",
                selected=model.scheme == @theme.ColorScheme::Light,
                on_press=fn() { dispatch(SetScheme(@theme.ColorScheme::Light)) },
                testid="scheme-light",
              ),
              @components.chip(
                ctx,
                "Dark",
                selected=model.scheme == @theme.ColorScheme::Dark,
                on_press=fn() { dispatch(SetScheme(@theme.ColorScheme::Dark)) },
                testid="scheme-dark",
              ),
            ]),
            @view.hstack(class="gap-2 flex-wrap", [
              @components.chip(
                ctx,
                "en",
                selected=model.lang == "en",
                on_press=fn() { dispatch(SetLanguage("en")) },
                testid="lang-en",
              ),
              @components.chip(
                ctx,
                "zh-Hans",
                selected=model.lang == "zh-Hans",
                on_press=fn() { dispatch(SetLanguage("zh-Hans")) },
                testid="lang-zh",
              ),
              @components.chip(
                ctx,
                "ja",
                selected=model.lang == "ja",
                on_press=fn() { dispatch(SetLanguage("ja")) },
                testid="lang-ja",
              ),
            ]),
          ],
        )
      Privacy =>
        @components.card(
          ctx,
          title="Privacy Permissions",
          id="lab-screen-privacy",
          content_key=apple_lab_msg_key,
          children=[
            @view.hstack(class="gap-2 flex-wrap", [
              @components.button(
                ctx,
                "Mic: " + (if model.privacy_mic { "Granted" } else { "Denied" }),
                size="sm",
                on_press=fn(_) { dispatch(TogglePrivacyPermission("mic")) },
                testid="btn-toggle-mic",
              ),
              @components.button(
                ctx,
                "Camera: " +
                (if model.privacy_camera { "Granted" } else { "Denied" }),
                size="sm",
                on_press=fn(_) { dispatch(TogglePrivacyPermission("camera")) },
                testid="btn-toggle-cam",
              ),
            ]),
          ],
        )
      Observe =>
        @components.card(
          ctx,
          title="Observe Trace",
          id="lab-screen-observe",
          content_key=apple_lab_msg_key,
          children=[
            @view.label(
              "Events: \{model.observe_events.length()}",
              class="text-xs text-muted",
            ),
          ],
        )
      Defaults =>
        @components.card(
          ctx,
          title="UserDefaults",
          subtitle=model.defaults_prefix,
          id="lab-screen-defaults",
          content_key=apple_lab_msg_key,
          children=[
            @components.button(
              ctx,
              "Reset All",
              size="sm",
              variant="destructive",
              on_press=fn(_) { dispatch(ResetDefaults) },
              testid="btn-reset-defaults",
            ),
          ],
        )
      Host =>
        @components.card(
          ctx,
          title=translate_apple_lab(
            model.catalog,
            model.lang,
            "host.title",
            vars~,
          ),
          subtitle="knob=\{model.knob_x.to_int()}",
          id="lab-screen-host",
          content_key=apple_lab_msg_key,
          children=[
            @view.label(
              translate_apple_lab(
                model.catalog,
                model.lang,
                "host.summary",
                vars~,
              ),
              class="text-xs text-label",
              testid="host-summary-txt",
            ),
            @view.hstack(class="gap-2 flex-wrap items-center", [
              @components.button(
                ctx,
                "Knob 0",
                size="sm",
                variant="outline",
                on_press=fn(_) { dispatch(DragKnob(-10.0)) },
                testid="btn-knob-left",
              ),
              @components.button(
                ctx,
                "Knob 120",
                size="sm",
                variant="outline",
                on_press=fn(_) { dispatch(DragKnob(120.0)) },
                testid="btn-knob-mid",
              ),
              @components.button(
                ctx,
                "Knob Max",
                size="sm",
                variant="outline",
                on_press=fn(_) { dispatch(DragKnob(500.0)) },
                testid="btn-knob-right",
              ),
            ]),
            @view.hstack(class="gap-2 flex-wrap", [
              @components.button(
                ctx,
                translate_apple_lab(
                  model.catalog,
                  model.lang,
                  "host.open",
                  vars~,
                ),
                size="sm",
                on_press=fn(_) { dispatch(Navigate(HostDetail)) },
                testid="btn-open-detail",
              ),
            ]),
          ],
        )
      HostDetail =>
        @components.card(
          ctx,
          title=translate_apple_lab(
            model.catalog,
            model.lang,
            "host.detail",
            vars~,
          ),
          id="lab-screen-host-detail",
          content_key=apple_lab_msg_key,
          children=[
            @view.label(
              translate_apple_lab(
                model.catalog,
                model.lang,
                "host.summary",
                vars~,
              ),
              class="text-xs text-label",
              testid="host-detail-summary",
            ),
            @view.hstack(class="gap-2 flex-wrap", [
              @components.button(
                ctx,
                translate_apple_lab(
                  model.catalog,
                  model.lang,
                  "host.add",
                  vars~,
                ),
                size="sm",
                on_press=fn(_) { dispatch(IncrementHostCount) },
                testid="btn-host-add",
              ),
              @components.button(
                ctx,
                translate_apple_lab(
                  model.catalog,
                  model.lang,
                  "menu.back",
                  vars~,
                ),
                size="sm",
                variant="secondary",
                on_press=fn(_) { dispatch(PopRoute) },
                testid="btn-host-back",
              ),
            ]),
          ],
        )
    }

    @view.vstack(
      testid="apple-lab-root",
      class="w-full flex-col p-4 gap-3 rounded-(--radius-card) bg-surface border border-line",
      [
        @view.hstack(class="w-full items-center justify-between gap-2", [
          @view.label(
            "Apple Platform Lab",
            class="text-sm font-bold text-label",
            testid="apple-lab-title",
          ),
          @components.button(
            ctx,
            "Back",
            size="sm",
            variant="ghost",
            disabled=!model.can_pop(),
            on_press=fn(_) { dispatch(PopRoute) },
            testid="lab-back-btn",
          ),
        ]),
        @view.hstack(class="w-full gap-1 flex-wrap", nav_chips),
        screen_body,
        @view.label(
          "Route: \{apple_lab_route_path(route)} · Lang: \{model.lang} · Depth: \{model.stack.length()}",
          class="text-xs text-muted",
          testid="lab-footer",
        ),
      ],
    )
  })
}

///|
pub fn apple_lab_comp() -> @effect_ui.UiComp[
  Unit,
  AppleLabModel,
  AppleLabMsg,
  @effect_ui.NoEnv,
] {
  let dispatch_ref : Ref[((AppleLabMsg) -> Unit)?] = { val: None, }
  @effect_ui.unit_component(
    "AppleLab",
    shares=[@components.app_kit_env_share()],
    init=fn(ctx) { ctx.set(initial_apple_lab_model()) },
    update=update_apple_lab,
    view=fn(_ctx, model) {
      view_apple_lab(model, fn(msg) {
        match dispatch_ref.val {
          Some(d) => d(msg)
          None => ()
        }
      })
    },
    subscriptions=fn(_) {
      [
        @effect_ui.sub_sync("apple-lab-dispatch", fn(d) {
          dispatch_ref.val = Some(d)
          fn() { dispatch_ref.val = None }
        }),
      ]
    },
  )
}

///|
pub fn apple_platform_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = (model, pal, dispatch)
  gallery_demo_page(
    "Platform",
    "Apple Platform",
    "Actions, appearance, privacy, observe, defaults, host sandbox + i18n",
    [
      gallery_body_block(
        [
          @view.vstack(class="w-full", [
            @effect_ui.ViewCtx::make(()).child(
              apple_lab_comp(),
              (),
              key="apple-lab",
            ),
          ]),
        ],
        id="apple-platform-body",
      ),
    ],
    id="apple-platform-demo-page",
  )
}
