///|
/// AI Chat gallery — thread bubbles + composer from kit surfaces.
/// Holt shell, not a full chat product layout.

///|
fn chat_parse_role(raw : String) -> (Bool, String) {
  // "0:…" = you, "1:…" = assistant (markdown ok on assistant).
  if raw.has_prefix("0:") {
    (true, raw[2:].to_owned())
  } else if raw.has_prefix("1:") {
    (false, raw[2:].to_owned())
  } else {
    (false, raw)
  }
}

///|
fn chat_bubble(
  is_you : Bool,
  body : String,
  idx : Int32,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  if is_you {
    @view.hstack(class="w-full justify-end", [
      @view.vstack(
        class="max-w-[360] px-3 py-2 rounded-(--radius-card) bg-accent gap-0.5",
        [
          @view.label("You", class="text-[10px] font-bold text-on-accent"),
          @view.paragraph(body, class="text-[12] text-on-accent leading-snug"),
        ],
      ),
    ])
  } else {
    @view.hstack(class="w-full justify-start gap-2 items-start", [
      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        @components.avatar(
          ctx,
          initials="H",
          size_px=28.0,
          testid="chat-avatar-\{idx}",
        )
      }),
      @view.vstack(
        class="max-w-[400] px-3 py-2 rounded-(--radius-card) bg-elevated border border-line gap-1",
        [
          @view.label(
            "Holt Assistant",
            class="text-[10px] font-bold text-muted",
          ),
          @editor.markdown_document(
            body,
            id="chat-md-\{idx}",
            class="text-[12]",
          ),
        ],
      ),
    ])
  }
}

///|
pub fn chat_demo_page(
  model : PlaygroundModel,
  pal : @theme.SemanticPalette,
  dispatch : (PlaygroundMsg) -> Unit,
) -> @view.ViewNode[PlaygroundMsg, @view.NoEnv] {
  let _ = pal
  @components.reactive_scoped(
    fn() {
      let msgs = @components.owned_signal([
        "0:Sketch a chat shell with real kit pieces.", "1:Thread uses **bubbles** + `markdown_document`; composer appends via `draft_note`.",
        "0:Keep it honest — kit shell only.", "1:No sidebar, no token stream — Send appends a user + assistant pair.",
      ])
      let draft = @components.owned_signal(model.draft_note)

      fn send_draft() -> Unit {
        let t = draft.peek().trim().to_owned()
        if t == "" {
          return
        }
        let next = msgs.peek().copy()
        next.push("0:" + t)
        next.push("1:**Ack** — logged `\{t}` (kit shell only).")
        ignore(msgs.set(next))
        ignore(draft.set(""))
        dispatch(SetDraftNote(""))
        dispatch(LogEvent("Chat: send"))
      }

      let thread = @components.reactive_dyn(
        fn() {
          let list = msgs.get()
          let kids : Array[@view.ViewNode[PlaygroundMsg, @view.NoEnv]] = []
          let mut i = 0
          for raw in list {
            let (is_you, body) = chat_parse_role(raw)
            kids.push(chat_bubble(is_you, body, i))
            i = i + 1
          }
          @view.scroll(
            testid="chat-thread-scroll",
            height=260.0,
            class="w-full rounded-lg border border-line bg-canvas",
            [@view.vstack(class="w-full p-3 gap-2", kids)],
          )
        },
        key="chat-thread",
      )

      @components.with_kit_ctx(content_key=playground_msg_key, fn(ctx) {
        let composer = @view.hstack(class="w-full gap-2 items-end", [
          ui_builder(
            @view.NativeKind::TextField.tag(),
            "chat-composer-input",
            "flex-1 min-h-[40] px-2.5 py-2 rounded-(--radius-control) bg-field border-(length:--border-w-control) border-input text-label text-[13] focus:border-accent",
          )
          .attr("role", "textbox")
          .attr("placeholder", "Message Holt assistant…")
          .prop_str("placeholder", "Message Holt assistant…")
          .prop_str("value", draft.peek())
          .dyn_attr("ui_prop:value", fn() { draft.get() })
          .on_ex("input", fn(ev) {
            let v = ev.value()
            ignore(draft.set(v))
            dispatch(SetDraftNote(v))
            None
          })
          .on_ex("submit", fn(_) {
            send_draft()
            None
          })
          .to_node(),
          @components.button(
            ctx,
            "Send",
            size="sm",
            variant="primary",
            on_press=fn(_) { send_draft() },
            testid="chat-composer-send",
          ),
        ])

        gallery_demo_page(
          "Apps",
          "AI Chat",
          "Thread + composer shell (kit shell only)",
          [
            gallery_card(
              "Thread + composer",
              "Bubbles · markdown assistant · draft_note Send",
              [@view.vstack(class="w-full gap-3", [thread, composer])],
              id="chat-shell-card",
              wide=true,
            ),
            gallery_card(
              "Honest gap",
              "What we are not faking",
              [
                @view.paragraph(
                  "No conversation sidebar, streaming tokens, or tool cards — kit bubbles + markdown + input only. Deep `chat-docs` arena stays for verify routers.",
                  class="text-[12] text-muted leading-snug max-w-[28rem]",
                ),
              ],
              id="chat-demo-page-gap-note",
              hug=true,
            ),
          ],
          id="chat-demo-page",
        )
      })
    },
    key="chat-demo",
  )
}
