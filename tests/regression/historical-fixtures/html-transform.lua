-- Exercise the real LuaXake postprocessor with small deterministic input
-- artifacts. This supplements, not replaces, the real compilation suites.
-- Match the real luaxake executable: initialize Kpathsea before require,
-- so texlua can resolve the TeX-distributed Lua modules via LUAINPUTS.
kpse.set_program_name "luatex"
local pl = require "penlight"
local path = pl.path
local file = require("pl.file")
logging = require("luaxake-logging")
logging.use_colors = false
logging.set_level("warning")
config = {img_format = "svg"}
GLOB_root_dir = path.abspath(".")
GLOB_files = {}
local transform = require("luaxake-transform-html")
local domobject = require("luaxake-domobject")

local function write(name, content)
  assert(file.write(name, content))
end

local function info(name)
  local relative_dir, filename = path.splitpath(name)
  if relative_dir == "" then relative_dir = "." end
  return {filename = filename, relative_path = name,
          relative_dir = relative_dir, absolute_path = path.abspath(name),
          absolute_dir = path.abspath(relative_dir),
          basename = path.splitext(filename)}
end

local function html(body, head)
  return '<html><head><meta name="ximera" content="activity"/><title>Probe</title>'
      .. (head or "") .. '</head><body><div class="preamble"></div>'
      .. body .. '</body></html>'
end

local function post(name)
  local meta = info(name)
  local cmd = transform.post_process_html({
    file = meta, output_file = meta.absolute_path,
    command_metadata = {extension = "html"},
  })
  assert(cmd.status_post_command == "OK", tostring(cmd.error or cmd.status_post_command))
  return domobject.html_parse(assert(file.read(name)))
end

-- H08: distinguish absent, empty and nonempty sidecars using the real
-- transform. The small input is regenerated independently for every case.
for _, variant in ipairs({"absent", "empty", "populated"}) do
  local stem = "css-" .. variant
  local name = stem .. ".html"
  local sidecar = stem .. ".xmcss"
  local css = "#localProbe {width:25%;}"
  write(name, html('<div id="localProbe">CSSBodyMarker</div>',
                   '<style type="text/css" data-xm-default-css="true">.course{color:red;}</style>'))
  if variant == "empty" then write(sidecar, "") end
  if variant == "populated" then write(sidecar, css) end
  local dom = post(name)
  local styles = dom:query_selector("div.preamble style")
  local expected = variant == "populated" and 1 or 0
  assert(#styles == expected, variant .. ": wrong activity CSS count")
  assert(#dom:query_selector("style[data-xm-default-css='true']") == 1,
         variant .. ": course CSS lost")
  assert(dom:query_selector("#localProbe")[1]:get_text() == "CSSBodyMarker",
         variant .. ": body lost")
  -- Penlight may return an existing path rather than boolean true.
  -- Compare existence by Lua truthiness, not by return-value identity.
  local exists = not not path.exists(sidecar)
  assert(exists == (variant == "populated"),
         variant .. ": incorrect sidecar lifecycle (exists=" .. tostring(exists) .. ")")
  if expected == 1 then
    assert(styles[1]:get_text() == css, "activity CSS changed")
    assert(file.read(sidecar) == css, "nonempty sidecar changed")
  end
  print("PASS: H08 " .. variant .. " activity CSS")
end

-- H15: association is an existence/size contract, not image decoding.
-- Use actual small SVG and PNG assets created by the wrapper.
local function associated(body, head)
  local name = "assets.html"
  write(name, html(body, head))
  local meta = info(name)
  local ret, message = transform.update_html_fileinfo(meta)
  return ret, message, meta.associated_files
end

local function asset_set(assets)
  local result = {}
  for _, name in ipairs(assets or {}) do
    local normalized = path.normpath(name)
    assert(not result[normalized], "duplicate asset " .. normalized)
    result[normalized] = true
  end
  return result
end

local function require_assets(assets, expected)
  local actual = asset_set(assets)
  for _, name in ipairs(expected) do
    assert(actual[name], "missing associated asset " .. name)
    actual[name] = nil
  end
  assert(next(actual) == nil, "unexpected associated asset " .. tostring(next(actual)))
end

local ret, message, assets = associated('<img src="image.svg"/>',
                                       '<meta name="og:image" content=""/>')
assert(not ret, tostring(message))
require_assets(assets, {"image.svg", "image.png"})
ret, message, assets = associated('<img src="image.png"/>')
assert(not ret, tostring(message))
require_assets(assets, {"image.svg", "image.png"})
ret, message, assets = associated('<img src="only.svg"/>')
assert(not ret, tostring(message))
require_assets(assets, {"only.svg"})
write("zero.svg", "")
ret, message = associated('<img src="missing.svg"/><img src="zero.svg"/>')
assert(ret and message:find("missing.svg does not exist", 1, true)
           and message:find("zero.svg has size zero", 1, true),
       tostring(message))
print("PASS: H15 associated assets, missing/empty references and optional alternate formats")

-- H14: the format option controls the legacy generated-name rewrite.
-- The modern TeX4ht SVG path is exercised by check-graphics-assets;
-- the old externalizer itself is no longer a required compiler path.
local name = "export.html"
local source = html('<img src="export1x.svg"/><img src="only.svg"/>')
for _, format in ipairs({"svg", "png"}) do
  config.img_format = format
  write(name, source)
  local dom = post(name)
  local images = dom:query_selector("img")
  local expected = "tikz/export-figure1." .. format
  assert(#images == 2, "H14: lost image")
  assert(images[1]:get_attribute("src") == expected, "H14: wrong exported format " .. format)
  assert(images[2]:get_attribute("src") == "only.svg", "H14: unrelated SVG altered")
  assert(path.isfile(expected) and path.getsize(expected) > 0, "H14: selected asset missing or empty")
  local meta = info(name)
  local err, msg = transform.update_html_fileinfo(meta)
  assert(not err, tostring(msg))
  require_assets(meta.associated_files, {"tikz/export-figure1.svg", "tikz/export-figure1.png", "only.svg"})
  print("PASS: H14 " .. format .. " format rewrite and actual associated assets")
end

-- A present alternate must not hide a missing selected asset.
assert(os.remove("tikz/export-figure1.png"))
write(name, source)
local meta = info(name)
local cmd = transform.post_process_html({
  file = meta, output_file = meta.absolute_path,
  command_metadata = {extension = "html"},
})
assert(cmd.status_post_command ~= "OK" and cmd.error
       and cmd.error:find("tikz/export-figure1.png does not exist", 1, true),
       "H14: missing selected PNG was not diagnosed: " .. tostring(cmd.error))
print("PASS: H14 missing selected PNG reported despite present SVG")
