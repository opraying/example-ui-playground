///|
/// Specimens for the kit components added in the E4c / §6.6 rounds:
/// Toolbar, ListRow / ListSection, Meter, Rating, PageIndicator,
/// PullToRefresh, TokenInput.

///|
let kit_addition_ids : Array[String] = [
  "kit-toolbar", "list-section", "meter", "rating", "page-indicator", "pull-to-refresh",
  "token-input",
]

///|
pub fn try_kit_additions_view(
  id : String,
  model : PlaygroundModel,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv]? {
  guard kit_addition_ids.contains(id) else { return None }
  Some(
    @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
      match id {
        "kit-toolbar" =>
          @view.vstack(
            class="w-[440] max-w-full rounded-(--radius-control) border border-line overflow-hidden",
            [
              @components.toolbar(
                ctx,
                title="Inbox",
                leading=[
                  @components.button(ctx, "Back", size="sm", variant="ghost", on_press=fn(
                    _,
                  ) {
                    dispatch(LogEvent("Toolbar: Back"))
                  }),
                ],
                trailing=[
                  @components.button(ctx, "Edit", size="sm", variant="ghost", on_press=fn(
                    _,
                  ) {
                    dispatch(LogEvent("Toolbar: Edit"))
                  }),
                  @components.button(
                    ctx,
                    "Share",
                    size="sm",
                    variant="secondary",
                    on_press=fn(_) { dispatch(LogEvent("Toolbar: Share")) },
                  ),
                ],
                drag=false,
                testid="demo-kit-toolbar",
              ),
              @view.vstack(
                class="w-full h-[72] items-center justify-center bg-canvas",
                [
                  @view.label(
                    "Content between a top toolbar and a status bar",
                    class="text-[12] text-muted",
                  ),
                ],
              ),
              @components.toolbar(
                ctx,
                placement=@components.ToolbarPlacement::Bottom,
                leading=[@view.label("3 items", class="text-[11] text-muted")],
                trailing=[@view.label("Synced", class="text-[11] text-muted")],
                testid="demo-kit-statusbar",
              ),
            ],
          )
        "list-section" =>
          @view.vstack(class="w-[380] max-w-full gap-4", [
            @components.list_section(
              ctx,
              title="Network",
              footer="Rows are ListRow; the inset group is ListSection.",
              children=[
                @components.list_row(
                  ctx,
                  "Wi-Fi",
                  detail="Home",
                  chevron=true,
                  on_press=fn() { dispatch(LogEvent("ListRow: Wi-Fi")) },
                  testid="demo-row-wifi",
                ),
                @components.list_row(
                  ctx,
                  "Bluetooth",
                  subtitle="2 devices connected",
                  detail="On",
                  chevron=true,
                  on_press=fn() { dispatch(LogEvent("ListRow: Bluetooth")) },
                  testid="demo-row-bt",
                ),
                @components.list_row(
                  ctx,
                  "VPN",
                  detail="Not configured",
                  disabled=true,
                  on_press=fn() { dispatch(LogEvent("ListRow: VPN")) },
                  testid="demo-row-vpn",
                ),
              ],
              testid="demo-list-section",
            ),
            @components.list_section(
              ctx,
              title="Sidebar (compact)",
              children=[
                @components.list_row(
                  ctx,
                  "Inbox",
                  detail="12",
                  selected=true,
                  compact=true,
                  testid="demo-row-inbox",
                ),
                @components.list_row(
                  ctx,
                  "Drafts",
                  detail="3",
                  compact=true,
                  testid="demo-row-drafts",
                ),
              ],
              testid="demo-list-compact",
            ),
          ])
        "meter" =>
          @view.vstack(class="w-[360] max-w-full gap-3", [
            @components.meter(
              ctx,
              value=0.62,
              label="Disk (no thresholds: neutral)",
              testid="demo-meter-disk",
            ),
            @components.meter(
              ctx,
              value=86.0,
              max=100.0,
              low=20.0,
              high=80.0,
              optimum=100.0,
              label="Battery 86% (optimum high: good)",
              testid="demo-meter-battery",
            ),
            @components.meter(
              ctx,
              value=64.0,
              max=100.0,
              low=50.0,
              high=80.0,
              optimum=20.0,
              label="CPU 64°C (one region off: warn)",
              testid="demo-meter-cpu",
            ),
            @components.meter(
              ctx,
              value=12.0,
              max=100.0,
              low=20.0,
              high=80.0,
              optimum=100.0,
              label="Signal 12% (two regions off: danger)",
              testid="demo-meter-signal",
            ),
          ])
        "rating" =>
          @view.vstack(class="gap-3 items-start", [
            @components.rating(
              ctx,
              value=model.rating_val,
              label="Quality",
              on_change=fn(v) { dispatch(SetRating(v)) },
              testid="demo-rating",
            ),
            @components.rating(
              ctx,
              value=4,
              max=5,
              read_only=true,
              label="Average (read-only)",
              testid="demo-rating-ro",
            ),
          ])
        "page-indicator" =>
          @view.vstack(class="gap-3 items-center", [
            @components.page_indicator(
              ctx,
              count=5,
              page=model.dots_page,
              on_change=fn(p) { dispatch(SetDotsPage(p)) },
              testid="demo-page-dots",
            ),
          ])
        "pull-to-refresh" => {
          let rows : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
          for i in 1..<=12 {
            rows.push(
              @components.list_row(
                ctx,
                "Message \{i}",
                subtitle="Pull down, or use Refresh",
                compact=true,
              ),
            )
          }
          let state = if model.ptr_refreshing { "refreshing" } else { "idle" }
          @view.vstack(class="w-[380] max-w-full gap-2", [
            @view.hstack(class="items-center gap-2", [
              @components.button(
                ctx,
                "Refresh",
                size="sm",
                variant="secondary",
                on_press=fn(_) { dispatch(SetPtrRefreshing(true)) },
                testid="demo-ptr-refresh",
              ),
              @components.button(
                ctx,
                "Finish",
                size="sm",
                variant="ghost",
                on_press=fn(_) { dispatch(SetPtrRefreshing(false)) },
                testid="demo-ptr-finish",
              ),
              @view.label(
                state,
                class="text-[12] text-muted",
                testid="demo-ptr-state",
              ),
            ]),
            @view.vstack(
              class="w-full h-[240] rounded-(--radius-control) border border-line overflow-hidden",
              [
                @components.pull_to_refresh(
                  ctx,
                  refreshing=model.ptr_refreshing,
                  title="Fetching mail…",
                  indicator="inline",
                  on_refresh=fn() { dispatch(SetPtrRefreshing(true)) },
                  children=rows,
                  testid="demo-ptr",
                ),
              ],
            ),
          ])
        }
        "token-input" =>
          @view.vstack(class="w-[380] max-w-full gap-2", [
            @components.token_input(
              ctx,
              tokens=["moonbit", "ui-kit"],
              placeholder="Add a tag",
              on_add=fn(t) { dispatch(LogEvent("TokenInput: +" + t)) },
              on_remove=fn(t) { dispatch(LogEvent("TokenInput: -" + t)) },
              testid="demo-token-input",
            ),
            @view.label(
              "Comma or Enter adds; × or Backspace on an empty draft removes.",
              class="text-[11] text-muted",
            ),
          ])
        _ => @view.label(id)
      }
    }),
  )
}
