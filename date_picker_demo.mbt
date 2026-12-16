///|
/// DatePicker demo — field, calendar, and time companion in one composed card.

///|
pub fn date_picker_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  fn embed(id : String) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
    match find_entry(id) {
      Some(e) => specimen_view(e, model, pal, dispatch, embed=true)
      None => @view.label(id + " missing", class="text-[12] text-muted")
    }
  }
  gallery_demo_page(
    "Elements",
    "DatePicker",
    "Date picker and calendar",
    [
      gallery_card(
        "Date and time",
        "Field, calendar grid, and a compact 24h time companion",
        [
          @view.vstack(class="gap-5 items-start self-start", [
            embed("date-picker"),
            @view.vstack(class="gap-1.5 self-start", [
              @view.label(
                "Time",
                class="text-[11] font-semibold text-muted tracking-wide uppercase",
              ),
              embed("time-field"),
            ]),
          ]),
        ],
        id="date-picker-card",
        hug=true,
      ),
    ],
    id="date-picker-demo-page",
  )
}
