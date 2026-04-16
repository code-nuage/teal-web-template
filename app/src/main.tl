local router <const> = require("evasive.router")
local dotenv = require("dotenv")

dotenv.init()

local connection = require("connection")

local options: router.options = {
   host = dotenv.get("SERVER_HOST") as string,
   port = dotenv.get("SERVER_PORT") as integer,
   verbosity = true
}

local app = router:new(options)
require("routes")(app)
app:start()

connection:close()
