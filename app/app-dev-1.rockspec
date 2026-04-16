package = "app"
version = "dev-1"
source = {
   url = "git+https://github.com/code-nuage/teal-web-template"
}
description = {
   homepage = "https://github.com/code-nuage/teal-web-template",
   license = "MIT"
}
dependencies = {
   "lua = 5.1",
   "cyan",
   "evasive = 0.1-8",
   "luasql-mysql",
   "luafilesystem",
   "bcrypt >= 2.3-1",
   "ruvalid >= 1.0-0",
   "lua-cjson"
}
build = {
   type = "builtin",
   modules = {}
}

