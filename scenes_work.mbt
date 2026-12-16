///|
/// Productivity & System scenes: `library`, `stats`, `note`, `tasks`, `notifications`, `settings`.

///|
#derive(Eq)
pub(all) enum LibraryScreen {
  Grid
  Loading
  Detail
}

///|
pub(all) struct GameTitle {
  title : String
  genre : String
  playtime : String
  trophies : String
  blurb : String
  accent : UInt32
  is_about : Bool
}

///|
pub(all) struct LibraryState {
  games : Array[GameTitle]
  screen : LibraryScreen
  selected_idx : Int32
  load_pct : Int32
}

///|
pub(all) struct StatsState {
  tab : Int32
  frame_n : Int32
}

///|
pub(all) struct NoteState {
  doc : String
  editing : Bool
  dark : Bool
  needle : String
  replacement : String
  history : Array[String]
  redo_stack : Array[String]
  status : String
}

///|
pub(all) struct TodoItem {
  id : Int32
  title : String
  done : Bool
}

///|
pub(all) struct TasksState {
  family : @theme.ThemeFamily
  dark : Bool
  todos : Array[TodoItem]
  selected : Int32
  draft_idx : Int32
  next_id : Int32
}

///|
pub(all) struct NoticeItem {
  id : String
  title : String
  message : String
  time : String
  tone : @components.Tone
}

///|
pub(all) struct NotificationsState {
  items : Array[NoticeItem]
}

///|
pub(all) struct SettingsState {
  sfx : Bool
  vibration : Bool
  brightness : Int32
  theme_name : String
}

///|
pub(all) enum WorkSceneMsg {
  LibraryOpen(Int32)
  LibraryAdvanceLoad
  LibraryBack
  StatsSetTab(Int32)
  StatsStepCount
  NoteToggleEdit
  NoteToggleTheme
  NoteSetDoc(String)
  NoteSetNeedle(String)
  NoteSetReplacement(String)
  NoteReplaceAll
  NoteUndo
  NoteRedo
  TasksCycleFamily
  TasksToggleMode
  TasksToggleTodo(Int32)
  TasksAddDraft
  TasksClearDone
  NotifDismiss(String)
  NotifRestoreAll
  SettingsToggleSfx
  SettingsToggleVibration
  SettingsCycleBrightness
  SettingsPickTheme(String)
}

///|
pub fn initial_library_state() -> LibraryState {
  {
    games: [
      {
        title: "NEON DRIFT",
        genre: "ARCADE RACING",
        playtime: "14H 22M",
        trophies: "18 / 40",
        blurb: "Drift a synthwave coastline at 200 km/h across three circuits.",
        accent: 0x2563ebU,
        is_about: false,
      },
      {
        title: "IRON VANGUARD",
        genre: "MECH ACTION",
        playtime: "31H 05M",
        trophies: "27 / 40",
        blurb: "Pilot a scrapyard mech at the Vanguard fleet; every boss rewrites the arena.",
        accent: 0xe11d48U,
        is_about: false,
      },
      {
        title: "TIDE POOL",
        genre: "PUZZLE",
        playtime: "6H 40M",
        trophies: "9 / 40",
        blurb: "Rearrange the reef before the tide comes in. 120 pools, zero timers.",
        accent: 0x0284c7U,
        is_about: false,
      },
      {
        title: "GHOST WATCH",
        genre: "MYSTERY",
        playtime: "9H 12M",
        trophies: "12 / 40",
        blurb: "Something in the lighthouse keeps the log. Find out before the batteries do.",
        accent: 0x0891b2U,
        is_about: false,
      },
      {
        title: "ABOUT",
        genre: "HOLT ENGINE",
        playtime: "",
        trophies: "",
        blurb: "Pure MoonBit native+js UI engine — macOS, iOS, or web.",
        accent: 0x334155U,
        is_about: true,
      },
    ],
    screen: Grid,
    selected_idx: 0,
    load_pct: 0,
  }
}

///|
pub fn initial_stats_state() -> StatsState {
  { tab: 0, frame_n: 75, }
}

///|
pub fn initial_note_state() -> NoteState {
  let sample = "# Pocket Note\n\nA markdown sticky for your desktop — pure native+js MoonBit.\n\n## What works\n\n- **Bold**, *emphasis*, `inline code`\n- Bullet and numbered lists\n- Quotes, rules, fenced code\n\n```mbt\n@view.mount(app)\n```\n\n1. Toggle Edit/Preview\n2. Find & Replace across the document\n3. Undo and Redo history"
  {
    doc: sample,
    editing: false,
    dark: true,
    needle: "MoonBit",
    replacement: "Holt",
    history: [],
    redo_stack: [],
    status: "Ready",
  }
}

///|
pub fn initial_tasks_state() -> TasksState {
  {
    family: Apple,
    dark: false,
    todos: [
      { id: 1, title: "Write the list", done: false, },
      { id: 2, title: "Settle the default skin", done: true, },
      { id: 3, title: "Add another skin", done: false, },
    ],
    selected: 0,
    draft_idx: 0,
    next_id: 4,
  }
}

///|
pub fn default_notices() -> Array[NoticeItem] {
  [
    {
      id: "update",
      title: "UPDATE AVAILABLE",
      message: "Firmware 6.61 is ready to install.",
      time: "2m ago",
      tone: Info,
    },
    {
      id: "friend",
      title: "FRIEND REQUEST",
      message: "RIDGE_FOX wants to join your session.",
      time: "14m ago",
      tone: Success,
    },
    {
      id: "battery",
      title: "LOW BATTERY",
      message: "12% remaining — plug in soon.",
      time: "35m ago",
      tone: Warning,
    },
    {
      id: "trophy",
      title: "TROPHY UNLOCKED",
      message: "\"First Contact\" — Iron Vanguard.",
      time: "1h ago",
      tone: Info,
    },
  ]
}

///|
pub fn initial_notifications_state() -> NotificationsState {
  { items: default_notices(), }
}

///|
pub fn initial_settings_state() -> SettingsState {
  { sfx: true, vibration: false, brightness: 3, theme_name: "indigo", }
}

///|
pub fn note_count_matches(doc : String, needle : String) -> Int32 {
  if needle == "" {
    return 0
  }
  let parts : Array[String] = doc
    .split(needle)
    .map(fn(s) { s.to_owned() })
    .collect()
  parts.length() - 1
}

///|
pub fn tasks_remaining(todos : Array[TodoItem]) -> Int32 {
  let mut count = 0
  for t in todos {
    if !t.done {
      count = count + 1
    }
  }
  count
}

///|
pub fn update_library(msg : WorkSceneMsg, st : LibraryState) -> LibraryState {
  match msg {
    LibraryOpen(idx) => {
      let g = st.games[idx]
      if g.is_about {
        { ..st, selected_idx: idx, screen: Detail, load_pct: 100, }
      } else {
        { ..st, selected_idx: idx, screen: Loading, load_pct: 35, }
      }
    }
    LibraryAdvanceLoad =>
      if st.screen == Loading {
        let next = st.load_pct + 35
        if next >= 100 {
          { ..st, screen: Detail, load_pct: 100, }
        } else {
          { ..st, load_pct: next, }
        }
      } else {
        st
      }
    LibraryBack => { ..st, screen: Grid, load_pct: 0, }
    _ => st
  }
}

///|
pub fn update_stats(msg : WorkSceneMsg, st : StatsState) -> StatsState {
  match msg {
    StatsSetTab(t) => { ..st, tab: t, }
    StatsStepCount =>
      { ..st, frame_n: if st.frame_n >= 75 { 15 } else { st.frame_n + 15 }, }
    _ => st
  }
}

///|
pub fn update_note(msg : WorkSceneMsg, st : NoteState) -> NoteState {
  match msg {
    NoteToggleEdit => { ..st, editing: !st.editing, }
    NoteToggleTheme => { ..st, dark: !st.dark, }
    NoteSetDoc(next_doc) => {
      if next_doc == st.doc {
        return st
      }
      let hist = st.history.copy()
      hist.push(st.doc)
      { ..st, doc: next_doc, history: hist, redo_stack: [], status: "Edited", }
    }
    NoteSetNeedle(n) => { ..st, needle: n, }
    NoteSetReplacement(r) => { ..st, replacement: r, }
    NoteReplaceAll => {
      if st.needle == "" {
        return { ..st, status: "Empty search needle", }
      }
      let parts : Array[String] = st.doc
        .split(st.needle)
        .map(fn(s) { s.to_owned() })
        .collect()
      let hits = parts.length() - 1
      if hits == 0 {
        return { ..st, status: "0 matches", }
      }
      let hist = st.history.copy()
      hist.push(st.doc)
      let updated = parts.join(st.replacement)
      {
        ..st,
        doc: updated,
        history: hist,
        redo_stack: [],
        status: "Replaced \{hits} match(es)",
      }
    }
    NoteUndo => {
      if st.history.length() == 0 {
        return st
      }
      let hist = st.history.copy()
      let prev = hist.pop().unwrap()
      let redo = st.redo_stack.copy()
      redo.push(st.doc)
      {
        ..st,
        doc: prev,
        history: hist,
        redo_stack: redo,
        status: "Undid edit",
      }
    }
    NoteRedo => {
      if st.redo_stack.length() == 0 {
        return st
      }
      let redo = st.redo_stack.copy()
      let next = redo.pop().unwrap()
      let hist = st.history.copy()
      hist.push(st.doc)
      {
        ..st,
        doc: next,
        history: hist,
        redo_stack: redo,
        status: "Redid edit",
      }
    }
    _ => st
  }
}

///|
pub fn update_tasks(msg : WorkSceneMsg, st : TasksState) -> TasksState {
  let drafts = ["Buy milk", "Reply mail", "Walk", "Ledger"]
  match msg {
    TasksCycleFamily => {
      let next : @theme.ThemeFamily = match st.family {
        Apple => Neutral
        Neutral => Synth
        Synth => Terminal
        Terminal => Apple
      }
      { ..st, family: next, }
    }
    TasksToggleMode => { ..st, dark: !st.dark, }
    TasksToggleTodo(idx) => {
      let next : Array[TodoItem] = []
      for i in 0..<st.todos.length() {
        let item = st.todos[i]
        if i == idx {
          next.push({ ..item, done: !item.done, })
        } else {
          next.push(item)
        }
      }
      { ..st, todos: next, selected: idx, }
    }
    TasksAddDraft => {
      let title = drafts[st.draft_idx % drafts.length()]
      let next = st.todos.copy()
      next.push({ id: st.next_id, title, done: false, })
      {
        ..st,
        todos: next,
        draft_idx: st.draft_idx + 1,
        next_id: st.next_id + 1,
        selected: next.length() - 1,
      }
    }
    TasksClearDone => {
      let next : Array[TodoItem] = []
      for t in st.todos {
        if !t.done {
          next.push(t)
        }
      }
      { ..st, todos: next, selected: 0, }
    }
    _ => st
  }
}

///|
pub fn update_notifications(
  msg : WorkSceneMsg,
  st : NotificationsState,
) -> NotificationsState {
  match msg {
    NotifDismiss(id) => {
      let next : Array[NoticeItem] = []
      for item in st.items {
        if item.id != id {
          next.push(item)
        }
      }
      { items: next, }
    }
    NotifRestoreAll => { items: default_notices(), }
    _ => st
  }
}

///|
pub fn update_settings(msg : WorkSceneMsg, st : SettingsState) -> SettingsState {
  match msg {
    SettingsToggleSfx => { ..st, sfx: !st.sfx, }
    SettingsToggleVibration => { ..st, vibration: !st.vibration, }
    SettingsCycleBrightness =>
      {
        ..st,
        brightness: if st.brightness >= 5 {
          1
        } else {
          st.brightness + 1
        },
      }
    SettingsPickTheme(name) => { ..st, theme_name: name, }
    _ => st
  }
}

///|
let work_scene_msg_key : @view.SlotKey[WorkSceneMsg] = @view.SlotKey::new()

///|
pub fn view_library(
  st : LibraryState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let cur = st.games[st.selected_idx]
    let body = match st.screen {
      Grid => {
        let tiles : Array[@view.ViewNode[WorkSceneMsg, @view.NoEnv]] = []
        for i in 0..<st.games.length() {
          let idx = i
          let g = st.games[i]
          tiles.push(
            @view.box(
              testid="library-tile-\{idx}",
              class="w-20 items-center gap-1 p-2 rounded-xl bg-white",
              on_press=LibraryOpen(idx),
              [
                @view.box(
                  class="w-12 h-12 rounded-xl bg-[\{@components.hex6(g.accent)}]",
                  [],
                ),
                @view.label(g.title, class="text-xs font-bold text-slate-900"),
              ],
            ),
          )
        }
        @view.hstack(
          class="flex-1 items-center justify-center gap-3 flex-wrap",
          tiles,
        )
      }
      Loading =>
        @view.vstack(class="flex-1 items-center justify-center gap-3", [
          @components.spinner(ctx, label="LOADING \{cur.title}..."),
          @components.progress_bar(
            fn() { st.load_pct.to_double() },
            max=100.0,
            label="\{st.load_pct}%",
          ),
          @components.button(
            ctx,
            "Finish Load",
            size="sm",
            on_press_msg=LibraryAdvanceLoad,
            msg_key=work_scene_msg_key,
            testid="library-advance-btn",
          ),
        ])
      Detail =>
        @components.card(
          ctx,
          title=cur.title,
          subtitle=cur.genre,
          id="library-detail",
          content_key=work_scene_msg_key,
          children=[
            if !cur.is_about {
              @components.key_value_table(ctx, rows=[
                ("PLAYTIME", cur.playtime),
                ("TROPHIES", cur.trophies),
              ])
            } else {
              @components.badge(ctx, label="Pure MoonBit", tone="success")
            },
            @view.label(cur.blurb, class="text-xs text-slate-300"),
            @components.button(
              ctx,
              "Back to Library",
              size="sm",
              variant="secondary",
              on_press_msg=LibraryBack,
              msg_key=work_scene_msg_key,
              testid="library-back-btn",
            ),
          ],
        )
    }
    @view.vstack(
      testid="scene-library",
      class="w-full h-full p-4 justify-between bg-slate-100",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Game Library", class="text-xl font-bold text-slate-950"),
          @view.label(
            "\{st.games.length()} TITLES",
            class="text-xs text-slate-500",
          ),
        ]),
        body,
      ],
    )
  })
}

///|
pub fn view_stats(
  st : StatsState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    let players = 12480 * st.frame_n / 75
    let sessions = 3642 * st.frame_n / 75
    let draws = 268 * st.frame_n / 75
    let panel = if st.tab == 0 {
      @view.vstack(class="gap-2", [
        @components.bar_chart(
          [Some(42.0), Some(71.0), Some(63.0), Some(28.0)],
          height=48.0,
          slots=4,
        ),
        @components.key_value_table(ctx, rows=[
          ("CPU", "42%"),
          ("GPU", "71%"),
          ("RAM", "63%"),
          ("I/O", "28%"),
        ]),
      ])
    } else {
      @components.key_value_table(ctx, rows=[
        ("GE PIPELINE", "ONLINE"),
        ("AUDIO MIXER", "ONLINE"),
        ("MEMORY ARENA", "87% USED"),
        ("WIFI LINK", "ONLINE"),
      ])
    }
    @view.vstack(
      testid="scene-stats",
      class="w-full h-full p-4 justify-between bg-slate-100 gap-2",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.vstack([
            @view.label(
              "LIVE TELEMETRY",
              class="text-xs font-bold text-emerald-600",
            ),
            @view.label(
              "Mission Control",
              class="text-xl font-bold text-slate-950",
            ),
          ]),
          @view.hstack(class="gap-2", [
            @components.chip(
              ctx,
              "OVERVIEW",
              selected=st.tab == 0,
              on_press=fn() { dispatch(StatsSetTab(0)) },
              testid="stats-tab-overview",
            ),
            @components.chip(
              ctx,
              "SYSTEMS",
              selected=st.tab == 1,
              on_press=fn() { dispatch(StatsSetTab(1)) },
              testid="stats-tab-systems",
            ),
            @components.button(
              ctx,
              "Replay",
              size="sm",
              variant="secondary",
              on_press_msg=StatsStepCount,
              msg_key=work_scene_msg_key,
              testid="stats-step-btn",
            ),
          ]),
        ]),
        @view.hstack(class="gap-2", [
          @components.metric_card(
            "PLAYERS",
            fn() { "\{players}" },
            detail="+318",
            tone=SeriesAccent,
          ),
          @components.metric_card(
            "SESSIONS",
            fn() { "\{sessions}" },
            detail="+9%",
            tone=SeriesSuccess,
          ),
          @components.metric_card(
            "DRAWS",
            fn() { "\{draws}" },
            detail="-12",
            tone=SeriesWarning,
          ),
        ]),
        panel,
      ],
    )
  })
}

///|
pub fn view_note(
  st : NoteState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let hits = note_count_matches(st.doc, st.needle)
    let bg_col = if st.dark { 0x0f172aU } else { 0xfafaf5U }
    let content = if st.editing {
      @view.vstack(class="flex-1 gap-2", [
        @view.text_field(
          value=st.doc,
          placeholder="Markdown source",
          class="w-full h-10 px-2 rounded bg-slate-800 text-white text-xs",
          on_edit=fn(v) { NoteSetDoc(v) },
          testid="note-editor-input",
        ),
        @view.hstack(class="gap-2 items-center", [
          @view.text_field(
            value=st.needle,
            placeholder="Find",
            class="w-32 h-8 px-2 rounded bg-slate-800 text-white text-xs",
            on_edit=fn(v) { NoteSetNeedle(v) },
            testid="note-find-input",
          ),
          @view.text_field(
            value=st.replacement,
            placeholder="Replace",
            class="w-32 h-8 px-2 rounded bg-slate-800 text-white text-xs",
            on_edit=fn(v) { NoteSetReplacement(v) },
            testid="note-replace-input",
          ),
          @components.button(
            ctx,
            "Replace All (\{hits})",
            size="sm",
            on_press_msg=NoteReplaceAll,
            msg_key=work_scene_msg_key,
            testid="note-replace-btn",
          ),
        ]),
        @components.code_view(
          st.doc,
          language="markdown",
          viewport_height=160.0,
        ),
      ])
    } else {
      @view.scroll(class="flex-1", [
        @components.markdown_document(st.doc, id="note-markdown"),
      ])
    }
    @view.vstack(
      testid="scene-note",
      class="w-full h-full p-3 gap-2 bg-[\{@components.hex6(bg_col)}]",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Pocket Note", class="text-sm font-bold text-slate-300"),
          @view.hstack(class="gap-1", [
            @components.button(
              ctx,
              if st.editing {
                "Preview"
              } else {
                "Edit"
              },
              size="sm",
              variant="secondary",
              on_press_msg=NoteToggleEdit,
              msg_key=work_scene_msg_key,
              testid="note-mode-btn",
            ),
            @components.button(
              ctx,
              if st.dark {
                "Light"
              } else {
                "Dark"
              },
              size="sm",
              variant="ghost",
              on_press_msg=NoteToggleTheme,
              msg_key=work_scene_msg_key,
              testid="note-theme-btn",
            ),
            @components.button(
              ctx,
              "Undo",
              size="sm",
              variant="ghost",
              disabled=st.history.length() == 0,
              on_press_msg=NoteUndo,
              msg_key=work_scene_msg_key,
              testid="note-undo-btn",
            ),
            @components.button(
              ctx,
              "Redo",
              size="sm",
              variant="ghost",
              disabled=st.redo_stack.length() == 0,
              on_press_msg=NoteRedo,
              msg_key=work_scene_msg_key,
              testid="note-redo-btn",
            ),
          ]),
        ]),
        content,
        @view.label(
          "\{st.status} · \{hits} matches for '\{st.needle}'",
          class="text-xs text-slate-400",
          testid="note-status",
        ),
      ],
    )
  })
}

///|
pub fn view_tasks(
  st : TasksState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let scheme : @theme.ResolvedScheme = if st.dark { Dark } else { Light }
    let pal = @theme.resolve_palette(st.family, scheme)
    let fam_name = match st.family {
      Apple => "apple"
      Neutral => "neutral"
      Synth => "synth"
      Terminal => "terminal"
    }
    let label_fg = "text-[\{@components.hex6(pal.label)}]"
    let rows : Array[@view.ViewNode[WorkSceneMsg, @view.NoEnv]] = []
    for i in 0..<st.todos.length() {
      let idx = i
      let item = st.todos[i]
      let mark = if item.done { "[x]" } else { "[ ]" }
      let row_bg = "bg-[\{@components.hex6(if i == st.selected { pal.raised } else { pal.panel })}]"
      rows.push(
        @view.row_button(
          testid="tasks-item-\{idx}",
          class="w-full px-3 py-2 rounded-lg flex-row items-center justify-between \{row_bg}",
          on_press=TasksToggleTodo(idx),
          [
            @view.label(
              "\{mark} \{item.title}",
              class="text-xs font-semibold \{label_fg}",
            ),
            @components.badge(
              ctx,
              label=if item.done { "Done" } else { "Open" },
              tone=if item.done { "success" } else { "neutral" },
            ),
          ],
        ),
      )
    }
    @view.vstack(
      testid="scene-tasks",
      class="w-full h-full p-3 gap-2 bg-[\{@components.hex6(pal.canvas)}]",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Tasks", class="text-lg font-bold \{label_fg}"),
          @components.badge(
            ctx,
            label="\{tasks_remaining(st.todos)} left",
            tone="info",
          ),
        ]),
        @view.hstack(class="gap-2 items-center", [
          @components.button(
            ctx,
            "Family: \{fam_name}",
            size="sm",
            variant="secondary",
            on_press_msg=TasksCycleFamily,
            msg_key=work_scene_msg_key,
            testid="tasks-family-btn",
          ),
          @components.button(
            ctx,
            if st.dark {
              "Mode: Dark"
            } else {
              "Mode: Light"
            },
            size="sm",
            variant="secondary",
            on_press_msg=TasksToggleMode,
            msg_key=work_scene_msg_key,
            testid="tasks-mode-btn",
          ),
          @components.button(
            ctx,
            "Add",
            size="sm",
            variant="primary",
            on_press_msg=TasksAddDraft,
            msg_key=work_scene_msg_key,
            testid="tasks-add-btn",
          ),
          @components.button(
            ctx,
            "Clear Done",
            size="sm",
            variant="ghost",
            on_press_msg=TasksClearDone,
            msg_key=work_scene_msg_key,
            testid="tasks-clear-btn",
          ),
        ]),
        @view.vstack(class="flex-1 gap-1", rows),
      ],
    )
  })
}

///|
pub fn view_notifications(
  st : NotificationsState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let rows : Array[@view.ViewNode[WorkSceneMsg, @view.NoEnv]] = []
    for item in st.items {
      let id = item.id
      rows.push(
        @view.hstack(
          testid="notif-row-\{id}",
          class="w-full px-3 py-2 rounded-lg bg-white items-center justify-between",
          [
            @view.vstack(class="flex-1", [
              @view.label(item.title, class="text-xs font-bold text-slate-950"),
              @view.label(item.message, class="text-xs text-slate-600"),
            ]),
            @view.hstack(class="gap-2 items-center", [
              @view.label(item.time, class="text-xs text-slate-500"),
              @components.button(
                ctx,
                "Dismiss",
                size="sm",
                variant="ghost",
                on_press_msg=NotifDismiss(id),
                msg_key=work_scene_msg_key,
                testid="notif-dismiss-\{id}",
              ),
            ]),
          ],
        ),
      )
    }
    let list_body = if rows.length() == 0 {
      @view.vstack(
        testid="notif-empty",
        class="flex-1 items-center justify-center rounded-xl bg-white p-4 gap-2",
        [
          @view.label("ALL CLEAR", class="text-sm font-bold text-slate-500"),
          @components.button(
            ctx,
            "Restore Notices",
            size="sm",
            variant="secondary",
            on_press_msg=NotifRestoreAll,
            msg_key=work_scene_msg_key,
            testid="notif-restore-btn",
          ),
        ],
      )
    } else {
      @view.vstack(class="flex-1 gap-1", rows)
    }
    @view.vstack(
      testid="scene-notifications",
      class="w-full h-full p-3 justify-between bg-slate-100 gap-2",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Notifications", class="text-xl font-bold text-slate-950"),
          @view.label(
            "\{st.items.length()} UNREAD",
            class="text-xs font-semibold text-slate-500",
            testid="notif-unread",
          ),
        ]),
        list_body,
      ],
    )
  })
}

///|
pub fn view_settings(
  st : SettingsState,
  dispatch : (WorkSceneMsg) -> Unit,
) -> @view.ViewNode[WorkSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=work_scene_msg_key, fn(ctx) {
    let theme_bg : UInt32 = match st.theme_name {
      "emerald" => 0xecfdf5U
      "amber" => 0xfffbebU
      "rose" => 0xfff1f2U
      _ => 0xeef2ffU
    }
    let swatches = ["indigo", "emerald", "amber", "rose"]
    let swatch_nodes : Array[@view.ViewNode[WorkSceneMsg, @view.NoEnv]] = []
    for sw in swatches {
      let name = sw
      swatch_nodes.push(
        @components.chip(
          ctx,
          name,
          selected=st.theme_name == name,
          on_press=fn() { dispatch(SettingsPickTheme(name)) },
          testid="settings-theme-\{name}",
        ),
      )
    }
    @view.vstack(
      testid="scene-settings",
      class="w-full h-full p-4 justify-between gap-2 bg-[\{@components.hex6(theme_bg)}]",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label("Settings", class="text-xl font-bold text-slate-950"),
          @view.label(
            "Theme: \{st.theme_name}",
            class="text-xs text-slate-600",
            testid="settings-theme-label",
          ),
        ]),
        @view.vstack(class="gap-2", [
          @view.hstack(
            class="w-full px-3 py-2 rounded-lg bg-white items-center justify-between",
            [
              @view.label(
                "SOUND EFFECTS",
                class="text-xs font-semibold text-slate-900",
              ),
              @components.button(
                ctx,
                if st.sfx {
                  "ON"
                } else {
                  "OFF"
                },
                size="sm",
                variant=if st.sfx { "primary" } else { "secondary" },
                on_press_msg=SettingsToggleSfx,
                msg_key=work_scene_msg_key,
                testid="settings-sfx-btn",
              ),
            ],
          ),
          @view.hstack(
            class="w-full px-3 py-2 rounded-lg bg-white items-center justify-between",
            [
              @view.label(
                "VIBRATION",
                class="text-xs font-semibold text-slate-900",
              ),
              @components.button(
                ctx,
                if st.vibration {
                  "ON"
                } else {
                  "OFF"
                },
                size="sm",
                variant=if st.vibration { "primary" } else { "secondary" },
                on_press_msg=SettingsToggleVibration,
                msg_key=work_scene_msg_key,
                testid="settings-vib-btn",
              ),
            ],
          ),
          @view.hstack(
            class="w-full px-3 py-2 rounded-lg bg-white items-center justify-between",
            [
              @view.label(
                "BRIGHTNESS",
                class="text-xs font-semibold text-slate-900",
              ),
              @components.button(
                ctx,
                "\{st.brightness}/5",
                size="sm",
                variant="secondary",
                on_press_msg=SettingsCycleBrightness,
                msg_key=work_scene_msg_key,
                testid="settings-bright-btn",
              ),
            ],
          ),
          @view.hstack(class="gap-2 items-center", swatch_nodes),
        ]),
      ],
    )
  })
}
