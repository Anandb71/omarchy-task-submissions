Custom launcher menus in Omarchy are JSONC files. After a reload, some labels
and shell actions no longer match what was written: a comma disappears from
strings such as `x, ]y`, `a, }b`, `mv f{.bak,}`, or
`mkdir -p ~/work/{src,docs,}`. The menu still loads, so the change is easy
to miss until a command or heading is wrong.

Fix `/app/MenuModel.js` so those menus parse as written.

Keep the rest of the menu parser working:
- Full-line `//` comments are ignored, including comments that contain
  commas or quotes. `//` inside a string is part of the value.
- Real trailing commas in objects and arrays are accepted.
- Nested menu ids such as `tools.mkdir` still parse, with parent `tools`.
- `keepMenuRows` keeps the previous rows when a file is not valid JSON.
  A file that contains only comments is an empty menu.
