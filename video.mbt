///|
/// Video gallery page — `@view.custom_view("video")` backed by `ui-host` `UiVideo` (`AVPlayerLayer` on macOS).
/// Gallery slot: Video. No invented player chrome.

///|
pub fn video_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  let _ = pal
  let _ = dispatch
  // @view.custom_view("video") allocates ui:custom:video; ui-host UiVideo attaches
  // the native AVPlayerLayer (no remote URL in this specimen — idle surface).
  let surface = @view.custom_view(
      "video",
      props=[
        ("muted", Bool(true)),
        ("controls", Bool(true)),
        ("autoplay", Bool(false)),
        ("loop", Bool(false)),
      ],
      testid="video-demo-surface",
    )
    |> @view.with_class(
      "w-full max-w-[36rem] h-[180] rounded-lg border border-line overflow-hidden self-start bg-canvas",
    )
  gallery_demo_page(
    "Elements",
    "Video",
    "Native video surface",
    [
      gallery_card(
        "Video surface",
        "Native @view.custom_view(\"video\") via ui-host UiVideo · muted, controls on, no remote src",
        [surface],
        id="video-card-surface",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No playlist, scrubber skin, PiP, or fullscreen chrome beyond host controls. ui-host UiVideo binds AVPlayerLayer; headless screenshots may not composite the player layer (same class of capture limit as WebView).",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="video-card-gap",
        hug=true,
      ),
    ],
    id="video-demo-page",
  )
}
