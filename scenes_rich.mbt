///|
/// Rich interactive scenes: `im` (Pocket Talk), `cafe` (Pocket Café), `gallery`, `ipod-nano`.

///|
pub(all) struct ImMessage {
  id : String
  from : String
  text : String
  out : Bool
  state : String
  reaction : String
}

///|
pub(all) struct ImConvo {
  id : String
  name : String
  initial : String
  online : Bool
  members : Array[String]
  accent : UInt32
  unread : Int32
  typing : String?
  draft : String
  has_more : Bool
  msgs : Array[ImMessage]
}

///|
pub(all) struct ImState {
  convos : Array[ImConvo]
  active_id : String?
  seq : Int32
}

///|
pub(all) struct CafeMenuItem {
  id : String
  name : String
  cents : Int32
}

///|
#derive(Eq)
pub(all) enum CafePhase {
  Menu
  Placing
  Confirmed
}

///|
pub(all) struct CafeState {
  menu : Array[CafeMenuItem]
  qty : Array[Int32]
  phase : CafePhase
  table_no : Int32
  orders_placed : Int32
  receipt_no : Int32
  eta_min : Int32
}

///|
pub(all) struct GalleryState {
  page : Int32
  selected_tile : Int32
  inspecting : String?
  shader_idx : Int32
}

///|
#derive(Eq)
pub(all) enum NanoScreen {
  Main
  Music
  Songs
  CoverFlow
  NowPlaying
  Placeholder
}

///|
pub(all) struct NanoTrack {
  id : String
  title : String
  artist : String
  album : String
  duration_ms : Int32
}

///|
pub(all) struct IpodNanoState {
  screen : NanoScreen
  history : Array[NanoScreen]
  sel_main : Int32
  sel_music : Int32
  sel_songs : Int32
  sel_cover : Int32
  placeholder_title : String
  tracks : Array[NanoTrack]
  track_index : Int32
  playing : Bool
  position_ms : Int32
  duration_ms : Int32
}

///|
pub(all) enum RichSceneMsg {
  ImOpenConvo(String)
  ImBackToList
  ImSetDraft(String)
  ImSend(Bool)
  ImRetry(String)
  ImToggleTyping
  ImLoadOlder
  ImReact(String, String)
  CafeAddDrink(Int32)
  CafeDecDrink(Int32)
  CafeSelectTable(Int32)
  CafePlaceOrder
  CafeConfirmOrder
  CafeResetOrder
  GallerySetPage(Int32)
  GallerySelectTile(Int32)
  GalleryInspect(String?)
  GallerySelectAndInspect(Int32, String)
  GalleryCycleShader
  NanoWheel(Int32)
  NanoSelect
  NanoBack
  NanoPrev
  NanoNext
  NanoTogglePlay
  NanoTick(Int32)
  NanoOpenCoverFlow
}

///|
pub fn initial_im_state() -> ImState {
  {
    convos: [
      {
        id: "maya",
        name: "MAYA CHEN",
        initial: "M",
        online: true,
        members: [],
        accent: 0xdb2777U,
        unread: 0,
        typing: None,
        draft: "",
        has_more: true,
        msgs: [
          {
            id: "maya-1",
            from: "me",
            text: "did you end up trying that grid layout idea?",
            out: true,
            state: "read",
            reaction: "",
          },
          {
            id: "maya-2",
            from: "MAYA CHEN",
            text: "i did!! and i have OPINIONS",
            out: false,
            state: "read",
            reaction: "👍",
          },
          {
            id: "maya-3",
            from: "MAYA CHEN",
            text: "ping me when you have real feedback",
            out: false,
            state: "read",
            reaction: "",
          },
        ],
      },
      {
        id: "lunar",
        name: "LUNAR SQUAD",
        initial: "L",
        online: true,
        members: ["RIN", "KAI", "JUNO"],
        accent: 0x7c3aedU,
        unread: 3,
        typing: Some("KAI"),
        draft: "",
        has_more: true,
        msgs: [
          {
            id: "lunar-1",
            from: "KAI",
            text: "controllers at mine, snacks on whoever lost",
            out: false,
            state: "delivered",
            reaction: "",
          },
          {
            id: "lunar-2",
            from: "RIN",
            text: "seconded",
            out: false,
            state: "delivered",
            reaction: "",
          },
        ],
      },
      {
        id: "nova",
        name: "NOVA",
        initial: "N",
        online: true,
        members: [],
        accent: 0x2563ebU,
        unread: 1,
        typing: None,
        draft: "",
        has_more: false,
        msgs: [
          {
            id: "nova-1",
            from: "NOVA",
            text: "nightly build 412 finished. 0 failures.",
            out: false,
            state: "delivered",
            reaction: "",
          },
        ],
      },
      {
        id: "dad",
        name: "DAD",
        initial: "D",
        online: false,
        members: [],
        accent: 0xd97706U,
        unread: 0,
        typing: None,
        draft: "",
        has_more: false,
        msgs: [
          {
            id: "dad-1",
            from: "DAD",
            text: "the tomato plants are waist high now.",
            out: false,
            state: "read",
            reaction: "",
          },
        ],
      },
    ],
    active_id: None,
    seq: 1,
  }
}

///|
pub fn initial_cafe_state() -> CafeState {
  {
    menu: [
      { id: "espresso", name: "ESPRESSO", cents: 300, },
      { id: "latte", name: "OAT LATTE", cents: 450, },
      { id: "matcha", name: "MATCHA", cents: 500, },
      { id: "mocha", name: "MOCHA", cents: 475, },
    ],
    qty: [0, 0, 0, 0],
    phase: Menu,
    table_no: 1,
    orders_placed: 0,
    receipt_no: 0,
    eta_min: 0,
  }
}

///|
pub fn initial_gallery_state() -> GalleryState {
  { page: 0, selected_tile: 0, inspecting: None, shader_idx: 0, }
}

///|
pub fn initial_ipod_nano_state() -> IpodNanoState {
  let tracks : Array[NanoTrack] = [
    {
      id: "neon-boardwalk",
      title: "Neon Boardwalk",
      artist: "Pocket Sessions",
      album: "Pocket Sessions",
      duration_ms: 24000,
    },
    {
      id: "silver-static",
      title: "Silver Static",
      artist: "Pocket Sessions",
      album: "Pocket Sessions",
      duration_ms: 24000,
    },
    {
      id: "night-bus-loop",
      title: "Night Bus Loop",
      artist: "Pocket Sessions",
      album: "Pocket Sessions",
      duration_ms: 24000,
    },
  ]
  {
    screen: Main,
    history: [],
    sel_main: 0,
    sel_music: 0,
    sel_songs: 0,
    sel_cover: 0,
    placeholder_title: "",
    tracks,
    track_index: 0,
    playing: false,
    position_ms: 0,
    duration_ms: tracks[0].duration_ms,
  }
}

///|
pub fn cafe_total_cents(st : CafeState) -> Int32 {
  let mut total = 0
  for i in 0..<st.menu.length() {
    total = total + st.menu[i].cents * st.qty[i]
  }
  total
}

///|
pub fn cafe_fmt_cents(cents : Int32) -> String {
  let dollars = cents / 100
  let rem = cents % 100
  let rem_str = if rem < 10 { "0\{rem}" } else { "\{rem}" }
  "$\{dollars}.\{rem_str}"
}

///|
pub fn format_nano_time(ms : Int32) -> String {
  let secs = if ms < 0 { 0 } else { ms / 1000 }
  let mins = secs / 60
  let rem = secs % 60
  let rem_str = if rem < 10 { "0\{rem}" } else { "\{rem}" }
  "\{mins}:\{rem_str}"
}

///|
fn map_active_convo(st : ImState, f : (ImConvo) -> ImConvo) -> ImState {
  match st.active_id {
    None => st
    Some(aid) => {
      let next_convos : Array[ImConvo] = []
      for c in st.convos {
        next_convos.push(if c.id == aid { f(c) } else { c })
      }
      { ..st, convos: next_convos, }
    }
  }
}

///|
pub fn update_im(msg : RichSceneMsg, st : ImState) -> ImState {
  match msg {
    ImOpenConvo(id) => {
      let next_convos : Array[ImConvo] = []
      for c in st.convos {
        if c.id == id {
          let read_msgs = c.msgs.map(fn(m) {
            if !m.out {
              { ..m, state: "read", }
            } else {
              m
            }
          })
          next_convos.push({ ..c, unread: 0, msgs: read_msgs, })
        } else {
          next_convos.push(c)
        }
      }
      { ..st, convos: next_convos, active_id: Some(id), }
    }
    ImBackToList => { ..st, active_id: None, }
    ImSetDraft(text) => map_active_convo(st, fn(c) { { ..c, draft: text, } })
    ImSend(should_fail) => {
      let next = map_active_convo(st, fn(c) {
        let body = c.draft.trim().to_owned()
        if body == "" {
          return c
        }
        let next_msgs = c.msgs.copy()
        next_msgs.push({
          id: "me-\{st.seq}",
          from: "me",
          text: body,
          out: true,
          state: if should_fail {
            "failed"
          } else if c.online {
            "read"
          } else {
            "delivered"
          },
          reaction: "",
        })
        if !should_fail && c.online {
          let replier = if c.members.length() > 0 {
            c.members[0]
          } else {
            c.name
          }
          next_msgs.push({
            id: "srv-\{st.seq}",
            from: replier,
            text: "Got it: \{body}",
            out: false,
            state: "read",
            reaction: "",
          })
        }
        { ..c, draft: "", msgs: next_msgs, }
      })
      { ..next, seq: st.seq + 1, }
    }
    ImRetry(msg_id) =>
      map_active_convo(st, fn(c) {
        let next_msgs = c.msgs.map(fn(m) {
          if m.id == msg_id && m.state == "failed" {
            { ..m, state: "sent", }
          } else {
            m
          }
        })
        { ..c, msgs: next_msgs, }
      })
    ImToggleTyping =>
      map_active_convo(st, fn(c) {
        let next_typing = match c.typing {
          Some(_) => None
          None =>
            Some(if c.members.length() > 0 { c.members[0] } else { c.name })
        }
        { ..c, typing: next_typing, }
      })
    ImLoadOlder => {
      let next = map_active_convo(st, fn(c) {
        if !c.has_more {
          return c
        }
        let prepended : Array[ImMessage] = [
          {
            id: "\{c.id}-hist-\{st.seq}",
            from: c.name,
            text: "Earlier archive message loaded.",
            out: false,
            state: "read",
            reaction: "",
          },
        ]
        for m in c.msgs {
          prepended.push(m)
        }
        { ..c, has_more: false, msgs: prepended, }
      })
      { ..next, seq: st.seq + 1, }
    }
    ImReact(msg_id, emoji) =>
      map_active_convo(st, fn(c) {
        let next_msgs = c.msgs.map(fn(m) {
          if m.id == msg_id {
            { ..m, reaction: if m.reaction == emoji { "" } else { emoji }, }
          } else {
            m
          }
        })
        { ..c, msgs: next_msgs, }
      })
    _ => st
  }
}

///|
pub fn update_cafe(msg : RichSceneMsg, st : CafeState) -> CafeState {
  match msg {
    CafeAddDrink(idx) => {
      if st.phase != Menu {
        return st
      }
      let next_qty = st.qty.copy()
      next_qty[idx] = next_qty[idx] + 1
      { ..st, qty: next_qty, }
    }
    CafeDecDrink(idx) => {
      if st.phase != Menu {
        return st
      }
      let next_qty = st.qty.copy()
      if next_qty[idx] > 0 {
        next_qty[idx] = next_qty[idx] - 1
      }
      { ..st, qty: next_qty, }
    }
    CafeSelectTable(t) => { ..st, table_no: t, }
    CafePlaceOrder => {
      if st.phase != Menu || cafe_total_cents(st) == 0 {
        return st
      }
      { ..st, phase: Placing, }
    }
    CafeConfirmOrder => {
      if st.phase != Placing {
        return st
      }
      let mut drinks = 0
      for q in st.qty {
        drinks = drinks + q
      }
      {
        ..st,
        phase: Confirmed,
        receipt_no: 1042 + st.orders_placed,
        eta_min: 4 + drinks,
        orders_placed: st.orders_placed + 1,
      }
    }
    CafeResetOrder =>
      { ..st, phase: Menu, qty: [0, 0, 0, 0], receipt_no: 0, eta_min: 0, }
    _ => st
  }
}

///|
pub fn update_gallery(msg : RichSceneMsg, st : GalleryState) -> GalleryState {
  match msg {
    GallerySetPage(p) => { ..st, page: p, selected_tile: 0, inspecting: None, }
    GallerySelectTile(t) => { ..st, selected_tile: t, }
    GalleryInspect(lbl) => { ..st, inspecting: lbl, }
    GallerySelectAndInspect(t, lbl) =>
      { ..st, selected_tile: t, inspecting: Some(lbl), }
    GalleryCycleShader => { ..st, shader_idx: (st.shader_idx + 1) % 4, }
    _ => st
  }
}

///|
pub fn update_ipod_nano(
  msg : RichSceneMsg,
  st : IpodNanoState,
) -> IpodNanoState {
  match msg {
    NanoWheel(dir) =>
      match st.screen {
        Main => {
          let raw = (st.sel_main + dir) % 6
          { ..st, sel_main: if raw < 0 { raw + 6 } else { raw }, }
        }
        Music => {
          let raw = (st.sel_music + dir) % 6
          { ..st, sel_music: if raw < 0 { raw + 6 } else { raw }, }
        }
        Songs => {
          let n = st.tracks.length()
          let raw = (st.sel_songs + dir) % n
          { ..st, sel_songs: if raw < 0 { raw + n } else { raw }, }
        }
        CoverFlow => {
          let n = st.tracks.length()
          let raw = (st.sel_cover + dir) % n
          { ..st, sel_cover: if raw < 0 { raw + n } else { raw }, }
        }
        _ => st
      }
    NanoOpenCoverFlow => {
      let hist = st.history.copy()
      hist.push(st.screen)
      { ..st, screen: CoverFlow, history: hist, }
    }
    NanoSelect =>
      match st.screen {
        Main => {
          let hist = st.history.copy()
          hist.push(Main)
          match st.sel_main {
            0 => { ..st, screen: Music, history: hist, }
            1 => { ..st, screen: CoverFlow, history: hist, }
            2 =>
              {
                ..st,
                screen: Placeholder,
                history: hist,
                placeholder_title: "No Photos",
              }
            3 =>
              {
                ..st,
                screen: Placeholder,
                history: hist,
                placeholder_title: "Holt Extras",
              }
            4 =>
              {
                ..st,
                screen: Placeholder,
                history: hist,
                placeholder_title: "About This iPod",
              }
            _ => {
              let next_idx = (st.track_index + 1) % st.tracks.length()
              {
                ..st,
                screen: NowPlaying,
                history: hist,
                track_index: next_idx,
                playing: true,
                position_ms: 0,
                duration_ms: st.tracks[next_idx].duration_ms,
              }
            }
          }
        }
        Music => {
          let hist = st.history.copy()
          hist.push(Music)
          if st.sel_music == 0 {
            { ..st, screen: NowPlaying, history: hist, }
          } else if st.sel_music == 5 {
            let next_idx = (st.track_index + 1) % st.tracks.length()
            {
              ..st,
              screen: NowPlaying,
              history: hist,
              track_index: next_idx,
              playing: true,
              position_ms: 0,
              duration_ms: st.tracks[next_idx].duration_ms,
            }
          } else {
            { ..st, screen: Songs, history: hist, }
          }
        }
        Songs => {
          let hist = st.history.copy()
          hist.push(Songs)
          let idx = st.sel_songs
          {
            ..st,
            screen: NowPlaying,
            history: hist,
            track_index: idx,
            playing: true,
            position_ms: 0,
            duration_ms: st.tracks[idx].duration_ms,
          }
        }
        CoverFlow => {
          let hist = st.history.copy()
          hist.push(CoverFlow)
          let idx = st.sel_cover
          {
            ..st,
            screen: NowPlaying,
            history: hist,
            track_index: idx,
            playing: true,
            position_ms: 0,
            duration_ms: st.tracks[idx].duration_ms,
          }
        }
        _ => st
      }
    NanoBack => {
      if st.history.length() == 0 {
        return st
      }
      let hist = st.history.copy()
      let prev = hist.pop().unwrap()
      { ..st, screen: prev, history: hist, }
    }
    NanoPrev => {
      let n = st.tracks.length()
      let raw = (st.track_index - 1) % n
      let idx = if raw < 0 { raw + n } else { raw }
      {
        ..st,
        track_index: idx,
        position_ms: 0,
        duration_ms: st.tracks[idx].duration_ms,
      }
    }
    NanoNext => {
      let idx = (st.track_index + 1) % st.tracks.length()
      {
        ..st,
        track_index: idx,
        position_ms: 0,
        duration_ms: st.tracks[idx].duration_ms,
      }
    }
    NanoTogglePlay => { ..st, playing: !st.playing, }
    NanoTick(delta_ms) => {
      if !st.playing || delta_ms <= 0 {
        return st
      }
      let next_pos = st.position_ms + delta_ms
      if next_pos < st.duration_ms {
        { ..st, position_ms: next_pos, }
      } else {
        let idx = (st.track_index + 1) % st.tracks.length()
        {
          ..st,
          track_index: idx,
          position_ms: 0,
          duration_ms: st.tracks[idx].duration_ms,
        }
      }
    }
    _ => st
  }
}

///|
let rich_scene_msg_key : @view.SlotKey[RichSceneMsg] = @view.SlotKey::new()

///|
pub fn view_im(
  st : ImState,
  dispatch : (RichSceneMsg) -> Unit,
) -> @view.ViewNode[RichSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=rich_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    match st.active_id {
      None => {
        let mut total_unread = 0
        let rows : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
        for c in st.convos {
          total_unread = total_unread + c.unread
          let cid = c.id
          let last_txt = if c.msgs.length() > 0 {
            c.msgs[c.msgs.length() - 1].text
          } else {
            ""
          }
          rows.push(
            @view.row_button(
              testid="im-convo-\{cid}",
              class="w-full px-2 py-2 rounded-lg flex-row items-center gap-2 bg-slate-900",
              on_press=ImOpenConvo(cid),
              [
                @components.avatar(ctx, initials=c.initial, bg=c.accent),
                @view.vstack(class="flex-1", [
                  @view.label(c.name, class="text-xs font-bold text-white"),
                  @view.label(last_txt, class="text-xs text-slate-400"),
                ]),
                if c.unread > 0 {
                  @components.badge(ctx, label="\{c.unread}", tone="success")
                } else {
                  @view.label(
                    if c.online {
                      "online"
                    } else {
                      "offline"
                    },
                    class="text-xs text-slate-500",
                  )
                },
              ],
            ),
          )
        }
        @view.vstack(
          testid="scene-im",
          class="w-full h-full p-3 justify-between bg-slate-950 gap-2",
          [
            @view.hstack(class="w-full items-center justify-between", [
              @view.label("POCKET TALK", class="text-base font-bold text-white"),
              @components.badge(
                ctx,
                label=if total_unread > 0 {
                  "\{total_unread} UNREAD"
                } else {
                  "ALL CAUGHT UP"
                },
                tone=if total_unread > 0 { "success" } else { "neutral" },
              ),
            ]),
            @view.vstack(class="flex-1 gap-1", rows),
          ],
        )
      }
      Some(aid) => {
        let mut active = st.convos[0]
        for c in st.convos {
          if c.id == aid {
            active = c
          }
        }
        let msg_nodes : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
        for m in active.msgs {
          let mid = m.id
          let align_cls = if m.out {
            "w-full flex-row justify-end"
          } else {
            "w-full flex-row justify-start"
          }
          let bubble_bg : UInt32 = if m.out { 0x1d3a24U } else { 0x152230U }
          let react_lbl = if m.reaction == "" { "+❤" } else { m.reaction }
          msg_nodes.push(
            @view.hstack(class=align_cls, [
              @view.vstack(
                class="px-2 py-1 rounded-lg gap-1 bg-[\{@components.hex6(bubble_bg)}]",
                [
                  @view.label(
                    "\{m.from}: \{m.text}",
                    class="text-xs text-slate-100",
                  ),
                  @view.hstack(class="gap-2 items-center", [
                    @view.label(m.state, class="text-xs text-slate-400"),
                    @components.button(
                      ctx,
                      react_lbl,
                      size="sm",
                      variant="ghost",
                      on_press_msg=ImReact(mid, "❤"),
                      msg_key=rich_scene_msg_key,
                      testid="im-react-\{mid}",
                    ),
                    if m.state == "failed" {
                      @components.button(
                        ctx,
                        "Retry",
                        size="sm",
                        variant="danger",
                        on_press_msg=ImRetry(mid),
                        msg_key=rich_scene_msg_key,
                        testid="im-retry-\{mid}",
                      )
                    } else {
                      @view.ViewNode::empty()
                    },
                  ]),
                ],
              ),
            ]),
          )
        }
        @view.vstack(
          testid="scene-im",
          class="w-full h-full p-3 justify-between bg-slate-950 gap-2",
          [
            @view.hstack(class="w-full items-center justify-between", [
              @components.button(
                ctx,
                "Back",
                size="sm",
                variant="secondary",
                on_press_msg=ImBackToList,
                msg_key=rich_scene_msg_key,
                testid="im-back-btn",
              ),
              @view.label(
                active.name,
                class="text-sm font-bold text-white",
                testid="im-thread-title",
              ),
              @view.hstack(class="gap-1", [
                @components.button(
                  ctx,
                  "Older",
                  size="sm",
                  variant="ghost",
                  disabled=!active.has_more,
                  on_press_msg=ImLoadOlder,
                  msg_key=rich_scene_msg_key,
                  testid="im-older-btn",
                ),
                @components.button(
                  ctx,
                  "Typing",
                  size="sm",
                  variant="ghost",
                  on_press_msg=ImToggleTyping,
                  msg_key=rich_scene_msg_key,
                  testid="im-typing-btn",
                ),
              ]),
            ]),
            match active.typing {
              Some(who) =>
                @view.label(
                  "\{who} is typing...",
                  class="text-xs text-emerald-400",
                  testid="im-typing-banner",
                )
              None => @view.ViewNode::empty()
            },
            @view.scroll(class="flex-1 gap-1", msg_nodes),
            @view.hstack(class="gap-2 items-center", [
              @view.text_field(
                value=active.draft,
                placeholder="Write a message...",
                class="flex-1 h-8 px-2 rounded bg-slate-800 text-white text-xs",
                on_edit=fn(v) { ImSetDraft(v) },
                testid="im-draft-input",
              ),
              @components.button(
                ctx,
                "Send",
                size="sm",
                variant="primary",
                on_press_msg=ImSend(false),
                msg_key=rich_scene_msg_key,
                testid="im-send-btn",
              ),
              @components.button(
                ctx,
                "Fail",
                size="sm",
                variant="danger",
                on_press_msg=ImSend(true),
                msg_key=rich_scene_msg_key,
                testid="im-fail-btn",
              ),
            ]),
          ],
        )
      }
    }
  })
}

///|
pub fn view_cafe(
  st : CafeState,
  dispatch : (RichSceneMsg) -> Unit,
) -> @view.ViewNode[RichSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=rich_scene_msg_key, fn(ctx) {
    let total = cafe_total_cents(st)
    let menu_rows : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
    for i in 0..<st.menu.length() {
      let idx = i
      let item = st.menu[i]
      let q = st.qty[i]
      menu_rows.push(
        @view.hstack(
          testid="cafe-item-\{item.id}",
          class="w-full px-2 py-1 rounded bg-slate-900 items-center justify-between",
          [
            @view.label(
              "\{item.name} (\{cafe_fmt_cents(item.cents)})",
              class="text-xs font-bold text-slate-100",
            ),
            @view.hstack(class="gap-1 items-center", [
              @components.button(
                ctx,
                "-",
                size="sm",
                variant="secondary",
                on_press_msg=CafeDecDrink(idx),
                msg_key=rich_scene_msg_key,
                testid="cafe-dec-\{item.id}",
              ),
              @view.label(
                "x\{q}",
                class="text-xs font-bold text-amber-400",
                testid="cafe-qty-\{item.id}",
              ),
              @components.button(
                ctx,
                "+",
                size="sm",
                variant="secondary",
                on_press_msg=CafeAddDrink(idx),
                msg_key=rich_scene_msg_key,
                testid="cafe-add-\{item.id}",
              ),
            ]),
          ],
        ),
      )
    }
    let table_chips : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
    for t in 1..<=4 {
      let tn = t
      table_chips.push(
        @components.chip(
          ctx,
          "T\{tn}",
          selected=st.table_no == tn,
          on_press=fn() { dispatch(CafeSelectTable(tn)) },
          testid="cafe-table-\{tn}",
        ),
      )
    }
    let status_bar = match st.phase {
      Menu =>
        @view.hstack(class="w-full items-center justify-between", [
          @components.button(
            ctx,
            "Place Order (\{cafe_fmt_cents(total)})",
            size="sm",
            variant="primary",
            disabled=total == 0,
            on_press_msg=CafePlaceOrder,
            msg_key=rich_scene_msg_key,
            testid="cafe-place-btn",
          ),
          @view.label(
            "Table \{st.table_no} · Orders: \{st.orders_placed}",
            class="text-xs text-slate-400",
          ),
        ])
      Placing =>
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            "PLACING ORDER...",
            class="text-xs font-bold text-amber-400",
            testid="cafe-placing-lbl",
          ),
          @components.button(
            ctx,
            "Confirm",
            size="sm",
            variant="primary",
            on_press_msg=CafeConfirmOrder,
            msg_key=rich_scene_msg_key,
            testid="cafe-confirm-btn",
          ),
        ])
      Confirmed =>
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            "ORDER #\{st.receipt_no} · TABLE \{st.table_no} · READY IN \{st.eta_min} MIN",
            class="text-xs font-bold text-emerald-400",
            testid="cafe-receipt-lbl",
          ),
          @components.button(
            ctx,
            "New Order",
            size="sm",
            variant="secondary",
            on_press_msg=CafeResetOrder,
            msg_key=rich_scene_msg_key,
            testid="cafe-reset-btn",
          ),
        ])
    }
    @view.vstack(
      testid="scene-cafe",
      class="w-full h-full p-3 justify-between bg-slate-950 gap-2",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            "POCKET CAFÉ",
            class="text-base font-bold text-slate-100",
          ),
          @view.hstack(class="gap-1", table_chips),
        ]),
        @view.vstack(class="flex-1 gap-1", menu_rows),
        status_bar,
      ],
    )
  })
}

///|
pub fn view_gallery(
  st : GalleryState,
  dispatch : (RichSceneMsg) -> Unit,
) -> @view.ViewNode[RichSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=rich_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let page_titles = ["SYNTHWAVE", "GOLDEN HOUR", "EVERGREEN", "NEBULA"]
    let shader_names = ["metaballs", "nebula", "voronoi", "kaleidoscope"]
    let page_colors = [0x1e3a8aU, 0x7c2d12U, 0x064e3bU, 0x4c1d95U]
    let tile_labels : Array[Array[String]] = [
      ["OUTRUN", "NEON", "MIRAGE", "PULSE", "CHROME", "MIDNIGHT"],
      ["EMBER", "DUSK", "AMBER", "SANDS", "COPPER", "FLARE"],
      ["FERN", "MOSS", "PINE", "JADE", "TIDE", "GROVE"],
      ["QUASAR", "COMET", "ORBIT", "VIOLET", "NOVA", "DRIFT"],
    ]
    let labels = tile_labels[st.page]
    let tile_nodes : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
    for i in 0..<labels.length() {
      let idx = i
      let lbl = labels[i]
      let is_sel = st.selected_tile == idx
      let tile_bg = "bg-[\{@components.hex6(if is_sel { 0x2563ebU } else { 0x0f172aU })}]"
      tile_nodes.push(
        @view.box(
          testid="gallery-tile-\{idx}",
          class="w-32 h-16 rounded-lg p-2 justify-between \{tile_bg}",
          on_press=GallerySelectAndInspect(idx, lbl),
          [
            @view.label(lbl, class="text-xs font-bold text-white"),
            @view.label(
              shader_names[st.shader_idx],
              class="text-xs text-slate-300",
            ),
          ],
        ),
      )
    }
    @view.vstack(
      testid="scene-gallery",
      class="w-full h-full p-3 justify-between gap-2 bg-[\{@components.hex6(page_colors[st.page])}]",
      [
        @view.hstack(class="w-full items-center justify-between", [
          @view.label(
            page_titles[st.page],
            class="text-base font-bold text-white",
            testid="gallery-page-title",
          ),
          @view.hstack(class="gap-1", [
            @components.button(
              ctx,
              "Prev",
              size="sm",
              variant="secondary",
              on_press_msg=GallerySetPage((st.page + 3) % 4),
              msg_key=rich_scene_msg_key,
              testid="gallery-prev",
            ),
            @components.button(
              ctx,
              "Shader: \{shader_names[st.shader_idx]}",
              size="sm",
              variant="ghost",
              on_press_msg=GalleryCycleShader,
              msg_key=rich_scene_msg_key,
              testid="gallery-shader-btn",
            ),
            @components.button(
              ctx,
              "Next",
              size="sm",
              variant="secondary",
              on_press_msg=GallerySetPage((st.page + 1) % 4),
              msg_key=rich_scene_msg_key,
              testid="gallery-next",
            ),
          ]),
        ]),
        @view.hstack(class="flex-wrap gap-2 justify-center", tile_nodes),
        @view.label(
          match st.inspecting {
            Some(name) =>
              "VIEWING \{name} · shader=\{shader_names[st.shader_idx]}"
            None => "0\{st.page + 1} / 04 · Select tile to inspect"
          },
          class="text-xs text-slate-200",
          testid="gallery-status",
        ),
      ],
    )
  })
}

///|
pub fn view_ipod_nano(
  st : IpodNanoState,
  dispatch : (RichSceneMsg) -> Unit,
) -> @view.ViewNode[RichSceneMsg, @view.NoEnv] {
  @components.with_kit_ctx(content_key=rich_scene_msg_key, fn(ctx) {
    ignore(dispatch)
    let track = st.tracks[st.track_index]
    let main_menu = [
      "Music", "Cover Flow", "Photos", "Extras", "Settings", "Shuffle Songs",
    ]
    let music_menu = [
      "Now Playing", "Artists", "Albums", "Songs", "Playlists", "Shuffle Songs",
    ]
    let screen_title = match st.screen {
      Main => "iPod"
      Music => "Music"
      Songs => "Songs"
      CoverFlow => "Cover Flow"
      NowPlaying => "Now Playing"
      Placeholder => st.placeholder_title
    }
    let body = match st.screen {
      Main | Music | Songs => {
        let labels : Array[String] = match st.screen {
          Main => main_menu
          Music => music_menu
          _ => st.tracks.map(fn(t) { t.title })
        }
        let sel = match st.screen {
          Main => st.sel_main
          Music => st.sel_music
          _ => st.sel_songs
        }
        let rows : Array[@view.ViewNode[RichSceneMsg, @view.NoEnv]] = []
        for i in 0..<labels.length() {
          let is_sel = i == sel
          let fg_hex = @components.hex6(
            if is_sel {
              0xffffffU
            } else {
              0x151515U
            },
          )
          let row_bg = @components.hex6(
            if is_sel {
              0x1475c4U
            } else {
              0xf4f4f4U
            },
          )
          rows.push(
            @view.hstack(
              class="w-full px-2 py-0.5 justify-between bg-[\{row_bg}]",
              [
                @view.label(
                  labels[i],
                  class="text-xs font-semibold text-[\{fg_hex}]",
                ),
                @view.label(">", class="text-xs text-[\{fg_hex}]"),
              ],
            ),
          )
        }
        @view.vstack(class="flex-1", rows)
      }
      CoverFlow => {
        let cur = st.tracks[st.sel_cover]
        @view.vstack(class="flex-1 items-center justify-center gap-1", [
          @view.box(
            class="w-16 h-12 rounded bg-blue-600 items-center justify-center",
            [
              @view.label(
                "\{st.sel_cover + 1}/\{st.tracks.length()}",
                class="text-xs font-bold text-white",
              ),
            ],
          ),
          @view.label(
            cur.title,
            class="text-xs font-bold text-slate-900",
            testid="nano-cover-title",
          ),
          @view.label(cur.artist, class="text-xs text-slate-600"),
        ])
      }
      NowPlaying => {
        let pct = if st.duration_ms > 0 {
          st.position_ms * 100 / st.duration_ms
        } else {
          0
        }
        @view.vstack(class="flex-1 p-2 justify-between", [
          @view.label(
            "\{st.track_index + 1} of \{st.tracks.length()}",
            class="text-xs text-slate-500",
          ),
          @view.label(
            track.title,
            class="text-xs font-bold text-slate-950",
            testid="nano-np-title",
          ),
          @view.label(track.artist, class="text-xs text-slate-700"),
          @components.progress_bar(fn() { pct.to_double() }, max=100.0),
          @view.hstack(class="w-full justify-between", [
            @view.label(
              format_nano_time(st.position_ms),
              class="text-xs text-slate-600",
              testid="nano-time",
            ),
            @view.label(
              "-\{format_nano_time(st.duration_ms - st.position_ms)}",
              class="text-xs text-slate-600",
            ),
          ]),
        ])
      }
      Placeholder =>
        @view.vstack(class="flex-1 items-center justify-center", [
          @view.label(
            st.placeholder_title,
            class="text-xs font-bold text-slate-900",
          ),
          @view.label("Press MENU to go back", class="text-xs text-slate-500"),
        ])
    }
    @view.vstack(
      testid="scene-ipod-nano",
      class="w-full h-full justify-between bg-slate-200",
      [
        @view.hstack(
          class="h-6 px-2 items-center justify-between bg-slate-300",
          [
            @view.label(
              if st.playing {
                ">"
              } else {
                "II"
              },
              class="text-xs font-bold text-slate-900",
            ),
            @view.label(
              screen_title,
              class="text-xs font-bold text-slate-900",
              testid="nano-header",
            ),
            @view.label("100%", class="text-xs text-emerald-700"),
          ],
        ),
        body,
        @view.hstack(class="px-1 py-1 gap-1 justify-center bg-slate-800", [
          @components.button(
            ctx,
            "MENU",
            size="sm",
            variant="ghost",
            on_press_msg=NanoBack,
            msg_key=rich_scene_msg_key,
            testid="nano-menu-btn",
          ),
          @components.button(
            ctx,
            "▲",
            size="sm",
            variant="secondary",
            on_press_msg=NanoWheel(-1),
            msg_key=rich_scene_msg_key,
            testid="nano-up-btn",
          ),
          @components.button(
            ctx,
            "●",
            size="sm",
            variant="primary",
            on_press_msg=NanoSelect,
            msg_key=rich_scene_msg_key,
            testid="nano-ok-btn",
          ),
          @components.button(
            ctx,
            "▼",
            size="sm",
            variant="secondary",
            on_press_msg=NanoWheel(1),
            msg_key=rich_scene_msg_key,
            testid="nano-down-btn",
          ),
          @components.button(
            ctx,
            "⏯",
            size="sm",
            variant="ghost",
            on_press_msg=NanoTogglePlay,
            msg_key=rich_scene_msg_key,
            testid="nano-play-btn",
          ),
        ]),
      ],
    )
  })
}
