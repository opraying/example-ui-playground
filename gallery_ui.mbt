///|
/// Holt gallery DemoPage / Card chrome — hierarchy, rhythm, and density owned
/// by this playground (Default / Shadcn / 8-bit skins share the same structure).

///|
/// A demo section: title + subtitle sit above a bordered surface. Head stays
/// outside the fill so the card reads as content, not a titled box.
///
/// `full_width` spans the demo row. `hug` sizes the card to its content so a
/// single compact control does not sit in a stretched empty flex-1 well.
pub fn[Msg] gallery_card(
  title : String,
  subtitle : String,
  body : Array[@view.ViewNode[Msg, @view.NoEnv]],
  id~ : String = "",
  full_width~ : Bool = false,
  hug~ : Bool = false,
  wide~ : Bool = false,
) -> @view.ViewNode[Msg, @view.NoEnv] {
  // Hug/wide must not put w-full on head/surface: that expands the shell to
  // max-w instead of sizing to the specimen. Fill width only for flex-1 /
  // full_width cards.
  let sized = hug || wide
  // Head and surface size independently (items-start). Do not cap the head at
  // 14rem — that clipped section captions into the card. Captions may wrap up
  // to the shell max; the specimen well stays content-sized.
  let head_class = if hug {
    "w-auto max-w-[28rem] gap-1 px-0.5 shrink-0"
  } else if wide {
    "w-auto max-w-[42rem] gap-1 px-0.5 shrink-0"
  } else {
    "w-full min-w-0 gap-1 px-0.5"
  }
  let inset_class = if sized {
    "w-auto max-w-full p-4 gap-3"
  } else {
    "w-full min-w-0 p-4 gap-3"
  }
  let surface_class = if sized {
    "w-auto max-w-full rounded-(--radius-card) bg-surface border border-line shadow-(--shadow-control) overflow-hidden shrink-0"
  } else {
    "w-full min-w-0 rounded-(--radius-card) bg-surface border border-line shadow-(--shadow-control) overflow-hidden"
  }
  let head = @view.vstack(class=head_class, [
    @view.label(title, class="text-sm font-semibold tracking-tight text-label"),
    @view.label(subtitle, class="text-[12] text-muted leading-snug"),
  ])
  let inset = @view.vstack(class=inset_class, body)
  let surface = @view.vstack(class=surface_class, [inset])
  // wide: composed panels (e.g. Liquid Glass) that need more than hug's 28rem
  // but should not stretch to the full demo row.
  // gap-4 keeps section captions clear of the specimen well (no clip/collision).
  let shell = if full_width {
    "w-full min-w-0 gap-4"
  } else if wide {
    "w-auto min-w-[280] max-w-[42rem] gap-4 self-start shrink-0 items-start"
  } else if hug {
    "w-auto min-w-[160] max-w-[28rem] gap-4 self-start shrink-0 items-start"
  } else {
    "min-w-[280] flex-1 gap-4"
  }
  @view.vstack(testid=id, class=shell, [head, surface])
}

///|
/// Full-width body under the page head — no extra title/subtitle (cards bring their own).
pub fn[Msg] gallery_body_block(
  body : Array[@view.ViewNode[Msg, @view.NoEnv]],
  id~ : String = "",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  @view.vstack(testid=id, class="w-full min-w-0 gap-3", body)
}

///|
/// Demo page chrome: quiet breadcrumb, strong title, muted detail, then a
/// wrapping card row with consistent gutters and vertical rhythm.
pub fn[Msg] gallery_demo_page(
  group : String,
  title : String,
  detail : String,
  cards : Array[@view.ViewNode[Msg, @view.NoEnv]],
  id~ : String = "demo-page",
) -> @view.ViewNode[Msg, @view.NoEnv] {
  @view.scroll(testid=id, class="w-full h-full px-8 pt-7 pb-14", [
    @view.vstack(class="w-full gap-7", [
      @view.vstack(class="w-full gap-1.5", [
        @view.label(
          "\{group}  /  \{title}",
          class="text-[11] font-medium text-muted tracking-wide uppercase",
          testid="demo-breadcrumb",
        ),
        @view.label(
          title,
          class="text-2xl font-semibold tracking-tight text-label",
          testid="demo-title",
        ),
        @view.label(
          detail,
          class="text-[13] text-muted leading-snug max-w-[42rem]",
          testid="demo-detail",
        ),
      ]),
      @view.hstack(
        testid="demo-cards",
        class="w-full flex-wrap items-start gap-6",
        cards,
      ),
    ]),
  ])
}

///|
pub fn[Msg] gallery_gap_page(
  group : String,
  title : String,
  detail : String,
) -> @view.ViewNode[Msg, @view.NoEnv] {
  gallery_demo_page(
    group,
    title,
    detail,
    [
      gallery_card(
        "Not ported yet",
        "Native infrastructure for this slot is not wired — no simulated stand-in.",
        [@view.label("Slot: \{title}", class="text-[11] font-mono text-muted")],
        id="gap-card",
        hug=true,
      ),
    ],
    id="demo-page-gap",
  )
}
