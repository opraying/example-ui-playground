///|
/// Photos gallery — album chips + image LazyGrid from real kit primitives.
/// Holt composition, not Photos.app chrome.

///|
fn photos_tile_src(hue : String, label : String) -> String {
  // Compact SVG data URI — same approach as images.mbt (no asset pipeline).
  "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='160' height='160' viewBox='0 0 160 160' preserveAspectRatio='none'%3E%3Crect width='160' height='160' fill='%23\{hue}'/%3E%3Ctext x='80' y='88' text-anchor='middle' fill='white' font-size='22' font-family='sans-serif'%3E\{label}%3C/text%3E%3C/svg%3E"
}

///|
fn photos_album_hues(album : String) -> Array[String] {
  match album {
    "alps" => ["0ea5e9", "0284c7", "0369a1", "38bdf8", "7dd3fc", "075985"]
    "studio" => ["a855f7", "9333ea", "7e22ce", "c084fc", "d8b4fe", "6b21a8"]
    _ => ["6366f1", "ec4899", "f59e0b", "10b981", "3b82f6", "f43f5e"]
  }
}

///|
pub fn photos_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let _ = model
  @components.reactive_scoped(
    fn() {
      let album = @components.owned_signal("recent")
      let scroll_y = @components.owned_signal(0.0)
      let items : Array[Int32] = []
      for i in 0..<36 {
        items.push(i)
      }

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let album_bar = @components.reactive_dyn(
          fn() {
            let cur = album.get()
            @view.hstack(class="w-full flex-wrap items-center gap-1.5", [
              @components.chip(
                ctx,
                "Recent",
                selected=cur == "recent",
                on_press=fn() {
                  ignore(album.set("recent"))
                  ignore(scroll_y.set(0.0))
                  dispatch(LogEvent("Photos: album=recent"))
                },
                testid="photos-album-recent",
              ),
              @components.chip(
                ctx,
                "Alps",
                selected=cur == "alps",
                on_press=fn() {
                  ignore(album.set("alps"))
                  ignore(scroll_y.set(0.0))
                  dispatch(LogEvent("Photos: album=alps"))
                },
                testid="photos-album-alps",
              ),
              @components.chip(
                ctx,
                "Studio",
                selected=cur == "studio",
                on_press=fn() {
                  ignore(album.set("studio"))
                  ignore(scroll_y.set(0.0))
                  dispatch(LogEvent("Photos: album=studio"))
                },
                testid="photos-album-studio",
              ),
              @view.dyn_label(fn() {
                match album.get() {
                  "alps" => "Alps · 36 tiles"
                  "studio" => "Studio · 36 tiles"
                  _ => "Recent · 36 tiles"
                }
              })
              |> @view.with_class("text-[12] text-muted ml-1"),
            ])
          },
          key="photos-album-bar",
        )

        let grid = @components.reactive_dyn(
          fn() {
            let hues = photos_album_hues(album.get())
            let n_hues = hues.length()
            @components.lazy_grid(
              fn() { items },
              render=fn(n, _idx) {
                let hue = hues[n.to_int() % n_hues]
                let label = "\{n.to_int() + 1}"
                @view.vstack(
                  class="w-full h-full rounded-[8] border border-line overflow-hidden",
                  [
                    ui_image(
                      photos_tile_src(hue, label),
                      class="w-full h-full object-fill",
                      id="photos-tile-\{n}",
                    ),
                  ],
                )
              },
              config=@components.LazyGridConfig::new(
                columns=3,
                col_spacing=8.0,
                row_spacing=8.0,
                // Match (360 - 2*8) / 3 so flex-1 cells stay ~square when grid is .w(360).
                cell_height=114.0,
                overscan=120.0,
              ),
              viewport_width=fn() { 360.0 },
              viewport_height=fn() { 300.0 },
              scroll_offset=Some(scroll_y),
              class="w-[360]",
              id="photos-album-grid",
            )
          },
          key="photos-grid-wrap",
        )

        gallery_demo_page(
          "Apps",
          "Photos",
          "Album chips + image LazyGrid (not Photos.app)",
          [
            gallery_card(
              "Albums + grid",
              "Chips select palette · LazyGrid + `@view.image` tiles",
              [@view.vstack(class="w-full gap-3", [album_bar, grid])],
              id="photos-albums-card",
              wide=true,
            ),
            gallery_card(
              "Honest gap",
              "What we are not faking",
              [
                @view.label(
                  "No Photos.app library chrome, viewer, iCloud, or real camera roll — SVG tiles + kit LazyGrid/chips only. Stress-5200 virtual list remains available under deep verify routes.",
                  class="text-[12] text-muted leading-snug max-w-[28rem]",
                ),
              ],
              id="photos-demo-page-gap-note",
              hug=true,
            ),
          ],
          id="photos-demo-page",
        )
      })
    },
    key="photos-demo",
  )
}
