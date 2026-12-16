///|
/// Core & Overview scenes: `launcher`, `hero`, `cards`, `kit`, `motions`, `music`.

///|
pub(all) struct LauncherAppItem {
  output : String
  id : String
  title : String
  accent : UInt32
}

///|
pub(all) struct LauncherState {
  apps : Array[LauncherAppItem]
  selected : Int32
  launched_output : String
}

///|
pub(all) struct HeroState {
  count : Int32
  hz : Int32
  nodes : Int32
  draws : Int32
}

///|
pub(all) struct CardsState {
  open_idx : Int32
}

///|
pub(all) struct KitMessage {
  id : String
  role : String
  text : String
  status : String
}

///|
pub(all) struct KitThread {
  id : String
  title : String
  meta : String
  messages : Array[KitMessage]
}

///|
pub(all) struct KitSceneState {
  tab : Int32
  dark_mode : Bool
  switch_on : Bool
  field_name : String
  picked_menu : String
  active_thread : String
  draft : String
  next_id : Int32
  threads : Array[KitThread]
}

///|
pub(all) struct MotionsState {
  page : Int32
  selected_tile : Int32
  frame_tick : Int32
}

///|
pub(all) struct MusicTrack {
  title : String
  artist : String
  accent : UInt32
}

///|
pub(all) struct MusicState {
  tracks : Array[MusicTrack]
  track_idx : Int32
  playing : Bool
  position_frames : Int32
}

///|
pub(all) enum CoreSceneMsg {
  LauncherMove(Int32)
  LauncherLaunch
  HeroPress
  HeroReset
  CardToggle(Int32)
  KitSetTab(Int32)
  KitToggleDark
  KitToggleSwitch
  KitSetName(String)
  KitPickMenu(String)
  KitSelectThread(String)
  KitSetDraft(String)
  KitSendChat
  MotionsPage(Int32)
  MotionsTile(Int32)
  MotionsStep
  MusicTogglePlay
  MusicSelectTrack(Int32)
  MusicStepTrack(Int32)
  MusicTick
}

///|
pub fn initial_launcher_state() -> LauncherState {
  {
    apps: [
      {
        output: "chrome-main",
        id: "dev.pocket-stack.chrome",
        title: "Host · Chrome",
        accent: 0x2563ebU,
      },
      {
        output: "cursor-main",
        id: "dev.pocket-stack.cursor",
        title: "Host · Cursor",
        accent: 0x059669U,
      },
      {
        output: "zoomlab-main",
        id: "dev.pocket-stack.zoomlab",
        title: "Media · Zoom Lab",
        accent: 0x7c3aedU,
      },
    ],
    selected: 0,
    launched_output: "",
  }
}

///|
pub fn initial_hero_state() -> HeroState {
  { count: 0, hz: 60, nodes: 42, draws: 9, }
}

///|
pub fn initial_cards_state() -> CardsState {
  { open_idx: -1, }
}

///|
pub fn initial_kit_state() -> KitSceneState {
  {
    tab: 0,
    dark_mode: false,
    switch_on: true,
    field_name: "Ada",
    picked_menu: "None",
    active_thread: "welcome",
    draft: "",
    next_id: 1,
    threads: [
      {
        id: "welcome",
        title: "Welcome",
        meta: "States",
        messages: [
          {
            id: "s",
            role: "system",
            text: "A local thread. Nothing is sent.",
            status: "ok",
          },
          {
            id: "a",
            role: "assistant",
            text: "Pure MoonBit kit paints this bubble. Send a line to append another.",
            status: "ok",
          },
          { id: "u", role: "user", text: "Show me a failure.", status: "ok", },
          {
            id: "f",
            role: "assistant",
            text: "Could not reach a model.",
            status: "failed",
          },
          {
            id: "w",
            role: "assistant",
            text: "Streaming preview...",
            status: "streaming",
          },
        ],
      },
      {
        id: "markdown",
        title: "Markdown",
        meta: "Blocks",
        messages: [
          {
            id: "m",
            role: "assistant",
            text: "# Notes\n\nA **bold** word, a `token`, and a list.\n\n- First\n- Second",
            status: "ok",
          },
        ],
      },
    ],
  }
}

///|
pub fn initial_motions_state() -> MotionsState {
  { page: 0, selected_tile: 0, frame_tick: 0, }
}

///|
pub fn initial_music_state() -> MusicState {
  {
    tracks: [
      { title: "MIDNIGHT REPLAY", artist: "SYNC PULSE", accent: 0x2563ebU, },
      { title: "GLASS HORIZON", artist: "AMBER TIDE", accent: 0xd97706U, },
      { title: "STATIC BLOOM", artist: "NEON DRIFTERS", accent: 0x0891b2U, },
    ],
    track_idx: 0,
    playing: true,
    position_frames: 48,
  }
}

///|
pub fn update_launcher(msg : CoreSceneMsg, st : LauncherState) -> LauncherState {
  match msg {
    LauncherMove(delta) => {
      let n = st.apps.length()
      let raw = st.selected + delta
      let next = if raw < 0 { 0 } else if raw >= n { n - 1 } else { raw }
      { ..st, selected: next, }
    }
    LauncherLaunch => {
      let app = st.apps[st.selected]
      { ..st, launched_output: app.output, }
    }
    _ => st
  }
}

///|
pub fn update_hero(msg : CoreSceneMsg, st : HeroState) -> HeroState {
  match msg {
    HeroPress => { ..st, count: st.count + 1, }
    HeroReset => { ..st, count: 0, }
    _ => st
  }
}

///|
pub fn update_cards(msg : CoreSceneMsg, st : CardsState) -> CardsState {
  match msg {
    CardToggle(i) => { open_idx: if st.open_idx == i { -1 } else { i }, }
    _ => st
  }
}

///|
pub fn update_kit_scene(
  msg : CoreSceneMsg,
  st : KitSceneState,
) -> KitSceneState {
  match msg {
    KitSetTab(t) => { ..st, tab: t, }
    KitToggleDark => { ..st, dark_mode: !st.dark_mode, }
    KitToggleSwitch => { ..st, switch_on: !st.switch_on, }
    KitSetName(s) => { ..st, field_name: s, }
    KitPickMenu(v) => { ..st, picked_menu: v, }
    KitSelectThread(id) => { ..st, active_thread: id, }
    KitSetDraft(d) => { ..st, draft: d, }
    KitSendChat => {
      let trimmed = st.draft.trim().to_owned()
      if trimmed == "" {
        return st
      }
      let next_threads : Array[KitThread] = []
      for t in st.threads {
        if t.id == st.active_thread {
          let next_msgs = t.messages.copy()
          next_msgs.push({
            id: "u\{st.next_id}",
            role: "user",
            text: trimmed,
            status: "ok",
          })
          next_msgs.push({
            id: "a\{st.next_id}",
            role: "assistant",
            text: "You wrote: \{trimmed} (kept locally)",
            status: "ok",
          })
          next_threads.push({ ..t, messages: next_msgs, })
        } else {
          next_threads.push(t)
        }
      }
      { ..st, threads: next_threads, draft: "", next_id: st.next_id + 1, }
    }
    _ => st
  }
}

///|
pub fn update_motions(msg : CoreSceneMsg, st : MotionsState) -> MotionsState {
  match msg {
    MotionsPage(delta) => {
      let raw = (st.page + delta) % 4
      let next = if raw < 0 { raw + 4 } else { raw }
      { ..st, page: next, selected_tile: 0, }
    }
    MotionsTile(t) => { ..st, selected_tile: t, }
    MotionsStep => { ..st, frame_tick: st.frame_tick + 1, }
    _ => st
  }
}

///|
pub fn update_music(msg : CoreSceneMsg, st : MusicState) -> MusicState {
  match msg {
    MusicTogglePlay => { ..st, playing: !st.playing, }
    MusicSelectTrack(i) =>
      { ..st, track_idx: i, position_frames: 0, playing: true, }
    MusicStepTrack(delta) => {
      let n = st.tracks.length()
      let raw = (st.track_idx + delta) % n
      let next = if raw < 0 { raw + n } else { raw }
      { ..st, track_idx: next, position_frames: 0, }
    }
    MusicTick => {
      if !st.playing {
        return st
      }
      let next_pos = st.position_frames + 15
      if next_pos >= 300 {
        let next_idx = (st.track_idx + 1) % st.tracks.length()
        { ..st, track_idx: next_idx, position_frames: 0, }
      } else {
        { ..st, position_frames: next_pos, }
      }
    }
    _ => st
  }
}

///|
let core_scene_msg_key : @view.SlotKey[CoreSceneMsg] = @view.SlotKey::new()

///|
pub fn view_launcher(
  st : LauncherState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let active = st.apps[st.selected]
    let cards : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
    for i in 0..<st.apps.length() {
      let app_item = st.apps[i]
      let is_sel = i == st.selected
      let card_bg = "bg-[\{@components.hex6(if is_sel { app_item.accent } else { 0x111827U })}]"
      cards.push(
        @view.box(
          testid="launcher-card-\{app_item.output}",
          class="w-44 h-48 rounded-xl p-3 flex-col justify-between \{card_bg}",
          on_press=if is_sel {
            LauncherLaunch
          } else {
            LauncherMove(i - st.selected)
          },
          [
            @components.badge(
              ctx,
              label=if is_sel { "CENTERED" } else { "RAIL" },
              tone=if is_sel { "info" } else { "neutral" },
            ),
            @view.label(app_item.title, class="text-sm font-bold text-white"),
            @view.label(app_item.id, class="text-xs text-slate-200"),
          ],
        ),
      )
    }
    @view.vstack(
      testid="scene-launcher",
      class="w-full h-full p-4 justify-between bg-slate-950",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            "POCKET LAUNCHER · COVER FLOW",
            class="text-xs font-bold text-sky-400",
          ),
          @components.badge(
            ctx,
            label="\{st.selected + 1} / \{st.apps.length()}",
            tone="neutral",
          ),
        ]),
        @view.hstack(class="w-full items-center justify-center gap-4", cards),
        @view.vstack(class="w-full items-center gap-2", [
          @view.label(
            active.title,
            class="text-base font-bold text-white",
            testid="launcher-active-title",
          ),
          @view.label(
            if st.launched_output != "" {
              "Launched: \{st.launched_output}"
            } else {
              "L/R · CIRCLE launch · tap side cards"
            },
            class="text-xs text-slate-400",
            testid="launcher-status",
          ),
          @view.hstack(class="gap-2", [
            @components.button(
              ctx,
              "Prev",
              size="sm",
              variant="secondary",
              on_press_msg=LauncherMove(-1),
              msg_key=core_scene_msg_key,
              testid="launcher-prev",
            ),
            @components.button(
              ctx,
              "Launch",
              size="sm",
              variant="primary",
              on_press_msg=LauncherLaunch,
              msg_key=core_scene_msg_key,
              testid="launcher-launch",
            ),
            @components.button(
              ctx,
              "Next",
              size="sm",
              variant="secondary",
              on_press_msg=LauncherMove(1),
              msg_key=core_scene_msg_key,
              testid="launcher-next",
            ),
          ]),
        ]),
      ],
    )
  })
}

///|
pub fn view_hero(
  st : HeroState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let underline_w = 180.0 + st.count.to_double() * 6.0
    @view.vstack(
      testid="scene-hero",
      class="w-full h-full p-5 justify-between bg-slate-100",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.vstack([
            @view.label(
              "Holt Pure MoonBit",
              class="text-base font-bold text-slate-950",
            ),
            @view.label(
              "native+js · 0 extern js",
              class="text-xs text-slate-500",
            ),
          ]),
          @view.hstack(class="gap-4", [
            @components.stat_card(ctx, "FPS", "\{st.hz}", accent=0x059669U),
            @components.stat_card(ctx, "NODES", "\{st.nodes}", accent=0x2563ebU),
            @components.stat_card(ctx, "DRAWS", "\{st.draws}", accent=0xd97706U),
          ]),
        ]),
        @view.vstack(class="gap-2", [
          @view.label(
            "ONE CORE · ONE MOONBIT APP",
            class="text-xs font-bold text-blue-600",
          ),
          @view.label(
            "MoonBit at \{st.hz} FPS.",
            class="text-2xl font-bold text-slate-950",
          ),
          @view.vstack(
            class="h-1 rounded-full bg-blue-600",
            width=underline_w,
            [],
          ),
          @view.label(
            "Flexbox, springs and baked type — running natively on macOS, iOS, and web.",
            class="text-xs text-slate-600",
          ),
        ]),
        @view.hstack(class="items-center gap-3", [
          @components.button(
            ctx,
            "Press Circle",
            variant="primary",
            on_press_msg=HeroPress,
            msg_key=core_scene_msg_key,
            testid="hero-press-btn",
          ),
          @components.button(
            ctx,
            "Reset",
            variant="ghost",
            size="sm",
            on_press_msg=HeroReset,
            msg_key=core_scene_msg_key,
            testid="hero-reset-btn",
          ),
          @view.label(
            "Count: \{st.count}",
            class="text-sm font-semibold text-slate-700",
            testid="hero-count",
          ),
          if st.count > 3 {
            @components.badge(
              ctx,
              label="Reactive on real hardware",
              tone="success",
            )
          } else {
            @components.badge(ctx, label="Tap 4+ times", tone="neutral")
          },
        ]),
      ],
    )
  })
}

///|
pub fn view_cards(
  st : CardsState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let titles = ["Layout", "Motion", "Input"]
    let captions = [
      "Flexbox via Taffy", "Springs and tweens", "D-pad and focus",
    ]
    let details = [
      "Rows, columns, gaps and insets — solved natively in MoonBit.", "Fixed-dt springs and tweens tick natively at 60 FPS.",
      "Native focus variants respond deterministically across targets.",
    ]
    let accents = [0x2563ebU, 0x059669U, 0xd97706U]
    let row_nodes : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
    for i in 0..<3 {
      let idx = i
      let is_open = st.open_idx == idx
      row_nodes.push(
        @view.box(
          testid="cards-card-\{idx}",
          class="flex-1 rounded-xl p-3 gap-1 bg-white",
          on_press=CardToggle(idx),
          [
            @view.box(
              class="w-full h-1 rounded-sm bg-[\{@components.hex6(accents[idx])}]",
              [],
            ),
            @view.label(titles[idx], class="text-sm font-bold text-slate-950"),
            @view.label(captions[idx], class="text-xs text-slate-600"),
            @components.badge(
              ctx,
              label=if is_open { "Open" } else { "Inspect" },
              tone=if is_open { "info" } else { "neutral" },
            ),
          ],
        ),
      )
    }
    let detail_node = if st.open_idx >= 0 && st.open_idx < 3 {
      @components.card(
        ctx,
        title=titles[st.open_idx],
        subtitle="Detail Pane",
        id="cards-detail",
        content_key=core_scene_msg_key,
        children=[
          @view.label(details[st.open_idx], class="text-xs text-slate-300"),
        ],
      )
    } else {
      @view.label(
        "Select a card to inspect its detail panel.",
        class="text-xs text-slate-500",
        testid="cards-empty-detail",
      )
    }
    @view.vstack(
      testid="scene-cards",
      class="w-full h-full p-4 justify-between bg-slate-100 gap-3",
      [
        @view.hstack(class="w-full items-end justify-between", [
          @view.vstack([
            @view.label("HOLT SHOWCASE", class="text-xs text-blue-600"),
            @view.label(
              "Feature Cards",
              class="text-xl font-bold text-slate-950",
            ),
          ]),
          @view.label("3 MODULES", class="text-xs text-slate-500"),
        ]),
        @view.hstack(class="w-full gap-3", row_nodes),
        detail_node,
      ],
    )
  })
}

///|
pub fn view_kit_scene(
  st : KitSceneState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    let scheme : @theme.ResolvedScheme = if st.dark_mode { Dark } else { Light }
    let pal = @theme.resolve_palette(Apple, scheme)
    let body = if st.tab == 0 {
      let tones = [
        "indigo", "blue", "teal", "green", "orange", "pink", "purple", "red",
      ]
      let avatar_nodes : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
      for t in tones {
        avatar_nodes.push(@components.avatar(ctx, initials=t))
      }
      @view.vstack(class="flex-1 p-4 gap-3", [
        @view.hstack(class="gap-2 flex-wrap", [
          @components.button(ctx, "Primary", variant="primary"),
          @components.button(ctx, "Secondary", variant="secondary"),
          @components.button(ctx, "Ghost", variant="ghost"),
          @components.button(ctx, "Danger", variant="danger"),
          @components.button(ctx, "Disabled", disabled=true),
          @components.button(ctx, "Small", size="sm", variant="secondary"),
        ]),
        @components.divider(),
        @view.hstack(class="gap-2 items-center", [
          @components.badge(ctx, label="Neutral", tone="neutral"),
          @components.badge(ctx, label="Accent", tone="info"),
          @components.badge(ctx, label="Danger", tone="danger"),
          @view.label(
            "Esc",
            class="px-2 py-0.5 rounded bg-slate-800 text-xs text-slate-200",
          ),
        ]),
        @view.hstack(class="gap-2 flex-wrap", avatar_nodes),
        @view.hstack(class="gap-2 items-center", [
          @components.chip(
            ctx,
            if st.switch_on {
              "Switch: ON"
            } else {
              "Switch: OFF"
            },
            selected=st.switch_on,
            on_press=fn() { dispatch(KitToggleSwitch) },
            testid="kit-switch",
          ),
          @view.text_field(
            value=st.field_name,
            placeholder="Name",
            class="w-48 h-8 px-2 rounded bg-slate-800 text-white text-xs",
            on_edit=fn(v) { KitSetName(v) },
            testid="kit-name-input",
          ),
          @components.button(
            ctx,
            "Menu: One",
            size="sm",
            variant="secondary",
            on_press_msg=KitPickMenu("One"),
            msg_key=core_scene_msg_key,
            testid="kit-menu-one",
          ),
          @components.button(
            ctx,
            "Menu: Two",
            size="sm",
            variant="secondary",
            on_press_msg=KitPickMenu("Two"),
            msg_key=core_scene_msg_key,
          ),
          @view.label(
            "Picked: \{st.picked_menu}",
            class="text-xs text-slate-400",
            testid="kit-picked",
          ),
        ]),
      ])
    } else {
      let thread_rows : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
      let mut cur_thread = st.threads[0]
      for t in st.threads {
        if t.id == st.active_thread {
          cur_thread = t
        }
        let tid = t.id
        let is_sel = t.id == st.active_thread
        let row_bg = "bg-[\{@components.hex6(if is_sel { pal.accent } else { pal.panel })}]"
        thread_rows.push(
          @view.row_button(
            testid="kit-thread-\{tid}",
            class="w-full px-3 py-2 rounded-lg flex-row justify-between \{row_bg}",
            on_press=KitSelectThread(tid),
            [
              @view.label(t.title, class="text-xs font-bold text-white"),
              @view.label(t.meta, class="text-xs text-slate-400"),
            ],
          ),
        )
      }
      let msg_nodes : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
      for m in cur_thread.messages {
        let tone : String = if m.status == "failed" {
          "danger"
        } else if m.status == "streaming" {
          "info"
        } else if m.role == "user" {
          "success"
        } else {
          "neutral"
        }
        msg_nodes.push(
          @components.callout(
            ctx,
            title="\{m.role} (\{m.status})",
            body=m.text,
            tone~,
          ),
        )
      }
      @view.hstack(class="flex-1 w-full", [
        @view.vstack(
          class="w-52 p-2 gap-2 bg-[\{@components.hex6(pal.panel)}]",
          thread_rows,
        ),
        @view.vstack(class="flex-1 p-3 gap-2", [
          @view.label(cur_thread.title, class="text-sm font-bold text-white"),
          @view.vstack(class="flex-1 gap-2", msg_nodes),
          @view.hstack(class="gap-2", [
            @view.text_field(
              value=st.draft,
              placeholder="Message \{cur_thread.title}",
              class="flex-1 h-8 px-2 rounded bg-slate-800 text-white text-xs",
              on_edit=fn(v) { KitSetDraft(v) },
              testid="kit-chat-draft",
            ),
            @components.button(
              ctx,
              "Send",
              size="sm",
              on_press_msg=KitSendChat,
              msg_key=core_scene_msg_key,
              testid="kit-chat-send",
            ),
          ]),
        ]),
      ])
    }
    @view.vstack(
      testid="scene-kit",
      class="w-full h-full flex-col bg-[\{@components.hex6(pal.canvas)}]",
      [
        @view.hstack(
          class="h-11 w-full px-3 items-center justify-between bg-[\{@components.hex6(pal.surface)}]",
          [
            @view.hstack(class="gap-2", [
              @components.chip(
                ctx,
                "Controls",
                selected=st.tab == 0,
                on_press=fn() { dispatch(KitSetTab(0)) },
                testid="kit-tab-controls",
              ),
              @components.chip(
                ctx,
                "Chat",
                selected=st.tab == 1,
                on_press=fn() { dispatch(KitSetTab(1)) },
                testid="kit-tab-chat",
              ),
            ]),
            @components.button(
              ctx,
              if st.dark_mode {
                "Light"
              } else {
                "Dark"
              },
              variant="ghost",
              size="sm",
              on_press_msg=KitToggleDark,
              msg_key=core_scene_msg_key,
            ),
          ],
        ),
        @components.divider(),
        body,
      ],
    )
  })
}

///|
pub fn view_motions(
  st : MotionsState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let page_titles = [
      "MOTIONS/53", "MOTIONS/56", "MOTIONS/30", "MOTIONS/64 · 3D",
    ]
    let page_sources = [
      "yui540.com/motions/53", "yui540.com/motions/56", "yui540.com/motions/30",
      "yui540.com/motions/64",
    ]
    let page_tiles : Array[Array[String]] = [
      ["MENU", "D-PAD", "SHARE", "HOVER", "RELOAD", "KEYPAD"],
      ["LAUNCH", "LAYOUT", "SHUTTER", "CARDS", "HEAVE", "FOCUS"],
      ["REVEAL", "GRID", "EXPAND", "MODAL", "COMMENTS", "SLIDE-IN"],
      ["DOOR", "SPIN", "POP-OUT", "STRETCH", "FLIP", "ROOM"],
    ]
    let tiles = page_tiles[st.page]
    let tile_nodes : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
    for i in 0..<tiles.length() {
      let idx = i
      let is_sel = st.selected_tile == idx
      let tile_bg = "bg-[\{@components.hex6(if is_sel { 0x2563ebU } else { 0x262626U })}]"
      tile_nodes.push(
        @view.box(
          testid="motions-tile-\{idx}",
          class="w-36 h-20 rounded-xl p-2 justify-between \{tile_bg}",
          on_press=MotionsTile(idx),
          [
            @components.badge(
              ctx,
              label="t=\{st.frame_tick}",
              tone=if is_sel { "info" } else { "neutral" },
            ),
            @view.label(tiles[idx], class="text-xs font-bold text-white"),
          ],
        ),
      )
    }
    @view.vstack(
      testid="scene-motions",
      class="w-full h-full p-3 justify-between bg-neutral-900",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            page_titles[st.page],
            class="text-xs font-bold text-neutral-300",
            testid="motions-page-title",
          ),
          @view.hstack(class="gap-2 items-center", [
            @components.button(
              ctx,
              "Prev Page",
              size="sm",
              variant="secondary",
              on_press_msg=MotionsPage(-1),
              msg_key=core_scene_msg_key,
              testid="motions-prev",
            ),
            @components.button(
              ctx,
              "Tick",
              size="sm",
              variant="secondary",
              on_press_msg=MotionsStep,
              msg_key=core_scene_msg_key,
              testid="motions-step",
            ),
            @components.button(
              ctx,
              "Next Page",
              size="sm",
              variant="secondary",
              on_press_msg=MotionsPage(1),
              msg_key=core_scene_msg_key,
              testid="motions-next",
            ),
          ]),
        ]),
        @view.hstack(class="flex-wrap gap-2 justify-center", tile_nodes),
        @view.hstack(class="w-full justify-between", [
          @view.label(page_sources[st.page], class="text-xs text-neutral-500"),
          @view.label("(yui540)", class="text-xs font-bold text-neutral-400"),
        ]),
      ],
    )
  })
}

///|
pub fn view_music(
  st : MusicState,
  dispatch : (CoreSceneMsg) -> Unit,
) -> @view.ViewNode[CoreSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=core_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let track = st.tracks[st.track_idx]
    let pct = st.position_frames * 100 / 300
    let eq_vals : Array[Double?] = if st.playing {
      let base = (st.position_frames % 60).to_double()
      [
        Some(12.0 + base * 0.3),
        Some(28.0 - base * 0.2),
        Some(18.0 + base * 0.25),
        Some(24.0 - base * 0.15),
      ]
    } else {
      [Some(6.0), Some(6.0), Some(6.0), Some(6.0)]
    }
    let track_rows : Array[@view.ViewNode[CoreSceneMsg, @view.NoEnv]] = []
    for i in 0..<st.tracks.length() {
      let idx = i
      let t = st.tracks[i]
      let is_cur = i == st.track_idx
      let row_bg = "bg-[\{@components.hex6(if is_cur { 0xdbeafeU } else { 0xffffffU })}]"
      track_rows.push(
        @view.row_button(
          testid="music-track-\{idx}",
          class="w-full px-2 py-1 rounded-lg flex-row items-center justify-between \{row_bg}",
          on_press=MusicSelectTrack(idx),
          [
            @view.label(t.title, class="text-xs font-semibold text-slate-900"),
            @view.label(t.artist, class="text-xs text-slate-500"),
          ],
        ),
      )
    }
    @view.vstack(
      testid="scene-music",
      class="w-full h-full p-3 justify-between bg-slate-100 gap-2",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Now Playing", class="text-lg font-bold text-slate-950"),
          @view.label(
            "TRACK \{st.track_idx + 1} / \{st.tracks.length()}",
            class="text-xs text-slate-500",
            testid="music-counter",
          ),
        ]),
        @view.hstack(class="w-full items-center gap-3", [
          @view.box(
            testid="music-play-btn",
            class="w-14 h-14 rounded-xl items-center justify-center bg-[\{@components.hex6(track.accent)}]",
            on_press=MusicTogglePlay,
            [
              @view.label(
                if st.playing {
                  "II"
                } else {
                  ">"
                },
                class="text-base font-bold text-white",
              ),
            ],
          ),
          @view.vstack(class="flex-1 gap-1", [
            @view.label(
              track.title,
              class="text-sm font-bold text-slate-950",
              testid="music-track-title",
            ),
            @view.label(track.artist, class="text-xs text-slate-600"),
            @components.progress_bar(
              fn() { pct.to_double() },
              max=100.0,
              label="\{pct}%",
            ),
          ]),
          @components.bar_chart(eq_vals, height=40.0, slots=4),
        ]),
        @view.hstack(class="gap-2", [
          @components.button(
            ctx,
            "Prev",
            size="sm",
            variant="secondary",
            on_press_msg=MusicStepTrack(-1),
            msg_key=core_scene_msg_key,
            testid="music-prev",
          ),
          @components.button(
            ctx,
            "Step",
            size="sm",
            variant="secondary",
            on_press_msg=MusicTick,
            msg_key=core_scene_msg_key,
            testid="music-tick",
          ),
          @components.button(
            ctx,
            "Next",
            size="sm",
            variant="secondary",
            on_press_msg=MusicStepTrack(1),
            msg_key=core_scene_msg_key,
            testid="music-next",
          ),
        ]),
        @view.vstack(class="w-full gap-1", track_rows),
      ],
    )
  })
}
