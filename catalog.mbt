///|
/// Pocket Workbench scene catalog, category taxonomy, filtering, and route descriptors.

///|
#derive(Eq)
pub(all) enum SceneCategory {
  Overview
  Foundation
  Productivity
  System
  Messaging
  Creative
}

///|
#derive(Eq)
pub(all) enum SceneFit {
  Frame
  Fill
}

///|
#derive(Eq)
pub(all) enum WorkbenchRoute {
  Catalog
  Scene(String)
}

///|
pub(all) struct SceneEntry {
  id : String
  title : String
  category : SceneCategory
  summary : String
  fit : SceneFit
  width : Int32
  height : Int32
  source : String
}

///|
pub fn all_categories() -> Array[SceneCategory] {
  [Overview, Foundation, Productivity, System, Messaging, Creative]
}

///|
pub fn category_name(cat : SceneCategory) -> String {
  match cat {
    Overview => "Overview"
    Foundation => "Foundation"
    Productivity => "Productivity"
    System => "System"
    Messaging => "Messaging"
    Creative => "Creative/Showcase"
  }
}

///|
let cached_catalog_entries : Array[SceneEntry] = [
  {
    id: "launcher",
    title: "Launcher",
    category: Overview,
    summary: "Cover Flow over the host app table",
    fit: Fill,
    width: 480,
    height: 272,
    source: "scenes/launcher",
  },
  {
    id: "hero",
    title: "Hero",
    category: Overview,
    summary: "Telemetry hero, animated underline, and counter",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/hero",
  },
  {
    id: "stats",
    title: "Mission Control",
    category: Overview,
    summary: "Stat tiles, telemetry bars, and system status",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/stats",
  },
  {
    id: "cards",
    title: "Feature Cards",
    category: Foundation,
    summary: "Focusable feature cards with spring detail panel",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/cards",
  },
  {
    id: "kit",
    title: "Kit",
    category: Foundation,
    summary: "Controls gallery and multi-thread chat kit",
    fit: Fill,
    width: 960,
    height: 640,
    source: "scenes/kit",
  },
  {
    id: "motions",
    title: "Motion Lab",
    category: Foundation,
    summary: "Four yui540 motion studies across 24 tiles",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/motions",
  },
  {
    id: "note",
    title: "Note",
    category: Productivity,
    summary: "Markdown sticky with editor, find/replace, and undo",
    fit: Fill,
    width: 420,
    height: 560,
    source: "scenes/note",
  },
  {
    id: "tasks",
    title: "Tasks",
    category: Productivity,
    summary: "Theme families, skins, and interactive todo list",
    fit: Fill,
    width: 480,
    height: 272,
    source: "scenes/tasks",
  },
  {
    id: "notifications",
    title: "Notifications",
    category: System,
    summary: "Notification shade with dismiss and restore",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/notifications",
  },
  {
    id: "settings",
    title: "Settings",
    category: System,
    summary: "Grouped toggles, brightness steps, and theme swatches",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/settings",
  },
  {
    id: "im",
    title: "Talk",
    category: Messaging,
    summary: "Conversations, drafts, typing indicator, reactions, retry",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/im",
  },
  {
    id: "cafe",
    title: "Café",
    category: Messaging,
    summary: "Café order simulation, tables, and receipt flow",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/cafe",
  },
  {
    id: "music",
    title: "Now Playing",
    category: Creative,
    summary: "Track list, transport, and live equalizer bars",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/music",
  },
  {
    id: "library",
    title: "Game Library",
    category: Creative,
    summary: "Console cover grid, spinner load, and title detail",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/library",
  },
  {
    id: "gallery",
    title: "Gallery",
    category: Creative,
    summary: "Paged 3x2 shader tile grid across 4 palettes",
    fit: Frame,
    width: 480,
    height: 272,
    source: "scenes/gallery",
  },
  {
    id: "ipod-nano",
    title: "iPod nano",
    category: Creative,
    summary: "176x132 click-wheel player with Cover Flow & Now Playing",
    fit: Frame,
    width: 176,
    height: 132,
    source: "scenes/ipod-nano",
  },
]

///|
pub fn catalog_entries() -> Array[SceneEntry] {
  cached_catalog_entries.copy()
}

///|
pub fn catalog_entry(id : String) -> SceneEntry? {
  for entry in cached_catalog_entries {
    if entry.id == id {
      return Some(entry)
    }
  }
  None
}

///|
pub fn count_in_category(cat : SceneCategory?) -> Int32 {
  match cat {
    None => cached_catalog_entries.length()
    Some(target) => {
      let mut n = 0
      for e in cached_catalog_entries {
        if e.category == target {
          n = n + 1
        }
      }
      n
    }
  }
}

///|
pub fn filter_entries(
  filter : SceneCategory?,
  query : String,
) -> Array[SceneEntry] {
  let q = query.trim().to_owned().to_lower()
  let out : Array[SceneEntry] = []
  for e in cached_catalog_entries {
    if q != "" {
      let hay = "\{e.id} \{e.title} \{category_name(e.category)} \{e.summary}".to_lower()
      if hay.contains(q) {
        out.push(e)
      }
    } else {
      match filter {
        None => out.push(e)
        Some(target) => if e.category == target { out.push(e) }
      }
    }
  }
  out
}

///|
pub fn catalog_by_category() -> Array[(SceneCategory, Array[SceneEntry])] {
  let groups : Array[(SceneCategory, Array[SceneEntry])] = []
  for cat in all_categories() {
    let items = filter_entries(Some(cat), "")
    if items.length() > 0 {
      groups.push((cat, items))
    }
  }
  groups
}

///|
pub fn neighbor_scene(id : String, delta : Int32) -> SceneEntry? {
  let all = catalog_entries()
  let len = all.length()
  if len == 0 {
    return None
  }
  let mut idx = -1
  for i in 0..<len {
    if all[i].id == id {
      idx = i
      break
    }
  }
  if idx < 0 {
    return None
  }
  let raw = (idx + delta) % len
  let wrapped = if raw < 0 { raw + len } else { raw }
  Some(all[wrapped])
}

///|
pub fn make_workbench_router() -> @router.Router[WorkbenchRoute] {
  @router.Router::new(
    @router.RouteEntry::new(
      "catalog",
      Catalog,
      chrome=@router.PageChrome::new("Pocket Workbench", subtitle="16 Scenes"),
    ),
  )
}
