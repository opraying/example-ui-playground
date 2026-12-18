///|
/// Stocks gallery — static quote cards + kit line/area sparklines.
/// Holt kit charts, not a live market feed.

///|
fn chart_series_norm(ys : Array[Double]) -> (Array[Double], Array[Double]) {
  let n = ys.length()
  if n == 0 {
    return ([], [])
  }
  let (lo, hi) = @chart.extent(ys)
  let span = if hi > lo { hi - lo } else { 1.0 }
  let denom = if n > 1 { (n - 1).to_double() } else { 1.0 }
  let nx : Array[Double] = []
  let ny : Array[Double] = []
  for i, y in ys {
    nx.push(i.to_double() / denom)
    ny.push(0.1 + 0.8 * ((y - lo) / span))
  }
  (nx, ny)
}

///|
fn stocks_series(
  symbol : String,
) -> (Array[Double], @components.SeriesTone, String, String) {
  // (ys, tone, price label, detail)
  match symbol {
    "AAPL" =>
      (
        [178.0, 179.2, 177.5, 180.1, 181.4, 180.8, 182.0, 183.2],
        SeriesSuccess,
        "183.20",
        "+2.9% · sample",
      )
    "MSFT" =>
      (
        [410.0, 412.5, 409.0, 415.2, 418.0, 416.5, 419.1, 421.0],
        SeriesSuccess,
        "421.00",
        "+2.7% · sample",
      )
    "NVDA" =>
      (
        [920.0, 905.0, 912.0, 898.0, 910.0, 902.0, 895.0, 888.0],
        SeriesDanger,
        "888.00",
        "−3.5% · sample",
      )
    _ =>
      (
        [42.0, 44.5, 43.0, 46.2, 45.0, 47.8, 46.5, 48.2],
        SeriesAccent,
        "48.20",
        "+14.8% · sample",
      )
  }
}

///|
pub fn stocks_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = model
  @components.reactive_scoped(
    fn() {
      let selected = @components.owned_signal("HOLT")

      let quotes = @components.reactive_dyn(
        fn() {
          let cur = selected.get()
          @view.hstack(class="w-full flex-wrap gap-2", [
            @components.metric_card(
              "HOLT",
              fn() { "48.20" },
              detail="+14.8% · sample",
              tone=SeriesAccent,
              palette=Some(pal),
              selected=cur == "HOLT",
              on_press=Some(fn() {
                ignore(selected.set("HOLT"))
                dispatch(LogEvent("Stocks: HOLT"))
              }),
              id="stocks-quote-holt",
            ),
            @components.metric_card(
              "AAPL",
              fn() { "183.20" },
              detail="+2.9% · sample",
              tone=SeriesSuccess,
              palette=Some(pal),
              selected=cur == "AAPL",
              on_press=Some(fn() {
                ignore(selected.set("AAPL"))
                dispatch(LogEvent("Stocks: AAPL"))
              }),
              id="stocks-quote-aapl",
            ),
            @components.metric_card(
              "MSFT",
              fn() { "421.00" },
              detail="+2.7% · sample",
              tone=SeriesSuccess,
              palette=Some(pal),
              selected=cur == "MSFT",
              on_press=Some(fn() {
                ignore(selected.set("MSFT"))
                dispatch(LogEvent("Stocks: MSFT"))
              }),
              id="stocks-quote-msft",
            ),
            @components.metric_card(
              "NVDA",
              fn() { "888.00" },
              detail="−3.5% · sample",
              tone=SeriesDanger,
              palette=Some(pal),
              selected=cur == "NVDA",
              on_press=Some(fn() {
                ignore(selected.set("NVDA"))
                dispatch(LogEvent("Stocks: NVDA"))
              }),
              id="stocks-quote-nvda",
            ),
          ])
        },
        key="stocks-quotes",
      )

      let spark = @components.reactive_dyn(
        fn() {
          let sym = selected.get()
          let (ys, tone, price, detail) = stocks_series(sym)
          let (nx, ny) = chart_series_norm(ys)
          let dp = @chart.default_palette()
          let series_color = match tone {
            SeriesSuccess => dp[1]
            SeriesDanger => dp[5]
            _ => dp[0]
          }
          @view.vstack(class="w-full gap-2", [
            @view.hstack(class="w-full items-baseline justify-between gap-2", [
              @view.label(sym, class="text-sm font-semibold text-label"),
              @view.vstack(class="items-end gap-0.5", [
                @view.label(
                  price,
                  class="text-lg font-bold font-mono text-label",
                ),
                @view.label(detail, class="text-[12] text-muted"),
              ]),
            ]),
            @view.hstack(class="w-full flex-wrap items-start gap-3", [
              @view.vstack(class="gap-1 self-start", [
                @view.label("Line", class="text-[11] font-semibold text-muted"),
                @chart.declarative_canvas(
                  @chart.build_line_batch(
                    { x: 4.0, y: 4.0, w: 272.0, h: 102.0, },
                    nx,
                    ny,
                    curve=@chart.CurveKind::Monotone,
                    stroke_color=series_color,
                  ),
                  280.0,
                  110.0,
                  id="stocks-line-\{sym}",
                ),
              ]),
              @view.vstack(class="gap-1 self-start", [
                @view.label("Area", class="text-[11] font-semibold text-muted"),
                @chart.declarative_canvas(
                  @chart.build_area_batch(
                    { x: 4.0, y: 4.0, w: 272.0, h: 102.0, },
                    nx,
                    None,
                    ny,
                    curve=@chart.CurveKind::Monotone,
                    fill_color=series_color,
                  ),
                  280.0,
                  110.0,
                  id="stocks-area-\{sym}",
                ),
              ]),
            ]),
          ])
        },
        key="stocks-spark",
      )

      gallery_demo_page(
        "Apps",
        "Stocks",
        "Quote cards + kit sparklines (not a live feed)",
        [
          gallery_card(
            "Watchlist quotes",
            "metric_card · press to select series",
            [quotes],
            id="stocks-quotes-card",
            wide=true,
          ),
          gallery_card(
            "Sparkline",
            "line_chart + area_chart from static sample points",
            [spark],
            id="stocks-spark-card",
            wide=true,
          ),
          gallery_card(
            "Honest gap",
            "What we are not faking",
            [
              @view.paragraph(
                "No live market feed, candles, order book, depth, or tape — static sample series + kit charts only.",
                class="text-[12] text-muted leading-snug max-w-[28rem]",
              ),
            ],
            id="stocks-gap-note",
            hug=true,
          ),
        ],
        id="stocks-demo-page",
      )
    },
    key="stocks-demo",
  )
}
