///|
/// WebView demo — inline HTML surface via `@view.custom_view("webview")` (`ui:custom:webview`).
/// WebView slice.

///|
pub fn webview_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  let _ = pal
  let _ = dispatch
  // Declarative @view.custom_view("webview") allocates ui:custom:webview; ui-host
  // UiWebView attaches native WKWebView and loads sandboxed HTML (no URL chrome).
  let html = "<!doctype html><html><head><meta charset='utf-8'></head><body style='margin:0;font-family:-apple-system,system-ui,sans-serif;padding:16px;background:#eef2ff;color:#1e293b'><h3 style='margin:0 0 8px;font-size:16px;font-weight:600;color:#0f172a'>Holt WebView</h3><p style='margin:0;font-size:13px;line-height:1.45;color:#334155'>Inline sandboxed HTML · no remote URL in this specimen.</p><p style='margin:10px 0 0;font-size:12px;color:#4338ca'>Native WKWebView surface</p></body></html>"
  let surface = @view.custom_view(
      "webview",
      props=[("html", Str(html))],
      testid="webview-demo-inline",
    )
    |> @view.with_class(
      "w-full max-w-[36rem] h-[180] rounded-lg border border-line overflow-hidden self-start bg-field",
    )
  gallery_demo_page(
    "Elements",
    "WebView",
    "Inline HTML and navigation",
    [
      gallery_card(
        "Inline HTML",
        "Native @view.custom_view(\"webview\") via ui-host UiWebView · zero network I/O",
        [surface],
        id="webview-card-inline",
        wide=true,
      ),
      gallery_card(
        "Honest gap",
        "What we are not faking",
        [
          @view.paragraph(
            "No URL chrome, history stack, or download UI. ui-host UiWebView binds WKWebView on mount; headless and on-screen --screenshot captures composite WKWebView snapshots into the surface rect. Video stays a separate gap slot.",
            class="text-[12] text-muted leading-snug max-w-[28rem]",
          ),
        ],
        id="webview-card-gap",
        hug=true,
      ),
    ],
    id="webview-demo-page",
  )
}
