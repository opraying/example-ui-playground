///|
/// Image demo — resize modes, corners, SVG/assets, kit icon/avatar.
/// Native-first: real `@view.image` + object-fit classes; no fake placeholders.

///|
fn image_demo_portrait_src() -> String {
  "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='120' height='180'%3E%3Cdefs%3E%3ClinearGradient id='g' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0%25' stop-color='%236366f1'/%3E%3Cstop offset='100%25' stop-color='%23ec4899'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='120' height='180' fill='url(%23g)'/%3E%3Ccircle cx='60' cy='70' r='28' fill='%23fff' fill-opacity='0.9'/%3E%3Crect x='30' y='110' width='60' height='40' rx='8' fill='%23fff' fill-opacity='0.85'/%3E%3C/svg%3E"
}

///|
fn image_demo_square_src() -> String {
  "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='88' height='88'%3E%3Crect width='88' height='88' fill='%230ea5e9'/%3E%3Ctext x='44' y='52' text-anchor='middle' fill='white' font-size='18' font-family='sans-serif'%3Earc%3C/text%3E%3C/svg%3E"
}

///|
fn image_demo_star_src() -> String {
  "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='48' height='48' viewBox='0 0 24 24'%3E%3Cpath fill='%23f59e0b' d='M12 2l2.9 6.9L22 10l-5 4.9L18.2 22 12 18.2 5.8 22 7 14.9 2 10l7.1-1.1z'/%3E%3C/svg%3E"
}

///|
fn image_fit_tile(
  mode : String,
  src : String,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  @view.vstack(class="flex-1 gap-2 min-w-[120]", [
    @view.vstack(
      class="w-full h-[150] rounded-lg border border-line bg-elevated overflow-hidden items-center justify-center",
      [
        ui_image(
          src,
          class="w-full h-full object-\{mode}",
          id="image-fit-\{mode}",
        ),
      ],
    ),
    @view.label(mode, class="text-[12] font-mono text-muted text-center"),
  ])
}

///|
pub fn image_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  let _ = dispatch
  let src = image_demo_portrait_src()
  let square = image_demo_square_src()
  let resize = gallery_card(
    "Resize modes",
    "A portrait photo in wide frames",
    [
      @view.vstack(class="w-full gap-3", [
        @view.hstack(class="w-full gap-3", [
          image_fit_tile("cover", src),
          image_fit_tile("contain", src),
        ]),
        @view.hstack(class="w-full gap-3", [
          image_fit_tile("fill", src),
          image_fit_tile("none", src),
        ]),
      ]),
    ],
    id="image-card-resize",
    wide=true,
  )
  let corners = gallery_card(
    "Corners and borders",
    "Radii per corner, borders on the image",
    [
      @view.hstack(class="w-full flex-wrap items-end justify-around gap-4", [
        @view.vstack(class="items-center gap-2", [
          ui_image(
            square,
            class="w-[88] h-[88] rounded-full border border-line",
            id="image-corner-circle",
          ),
          @view.label("full", class="text-[12] font-mono text-muted"),
        ]),
        @view.vstack(class="items-center gap-2", [
          ui_image(
            square,
            class="w-[88] h-[88] rounded-[18] border-2 border-accent",
            id="image-corner-accent",
          ),
          @view.label("18 · accent", class="text-[12] font-mono text-muted"),
        ]),
        @view.vstack(class="items-center gap-2", [
          ui_image(
            square,
            class="w-[88] h-[88] rounded-tl-[40] rounded-br-[40] border border-line",
            id="image-corner-diag",
          ),
          @view.label("tl/br", class="text-[12] font-mono text-muted"),
        ]),
      ]),
    ],
    id="image-card-corners",
    hug=true,
  )
  let svg = gallery_card(
    "SVG images",
    "Inline SVG data URIs, sharp at every size",
    [
      @view.hstack(class="w-full flex-wrap items-center gap-4", [
        ui_image(image_demo_star_src(), class="w-8 h-8", id="image-svg-sm"),
        ui_image(image_demo_star_src(), class="w-12 h-12", id="image-svg-md"),
        ui_image(image_demo_star_src(), class="w-16 h-16", id="image-svg-lg"),
        @view.label("star.svg stand-in", class="text-[12] text-muted"),
      ]),
    ],
    id="image-card-svg",
    hug=true,
  )
  let kit = gallery_card(
    "Icons and avatars",
    "Existing kit specimens",
    [
      @view.vstack(class="gap-3 items-start", [
        match find_entry("icon") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None => @view.label("icon missing", class="text-[12] text-muted")
        },
        match find_entry("avatar") {
          Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
          None => @view.label("avatar missing", class="text-[12] text-muted")
        },
      ]),
    ],
    id="image-card-kit",
    hug=true,
  )
  let note = gallery_card(
    "Placeholder and fade",
    "Native load path only — no simulated fade/blur",
    [
      @view.label(
        "Placeholder/Blur/prefetch cards need Image.getSize · onProgress · blurRadius. Wired when those host APIs ship; no fake stand-in.",
        class="text-[12] text-muted",
      ),
    ],
    id="image-card-gap-note",
    hug=true,
  )
  gallery_demo_page(
    "Elements",
    "Image",
    "Resize modes, placeholders, icons",
    [resize, corners, svg, kit, note],
    id="image-demo-page",
  )
}
