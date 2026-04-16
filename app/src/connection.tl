local mysql <const> = require("luasql.mysql")

local dotenv = require("dotenv")
local log = require("evasive.log")

local environment = mysql.mysql()

local connection = environment:connect(
   dotenv.get("MARIADB_DATABASE") as string,
   dotenv.get("MARIADB_USER") as string,
   dotenv.get("MARIADB_PASSWORD") as string,
   dotenv.get("MARIADB_HOST") as string,
   dotenv.get("MARIADB_PORT") as integer
)

if not connection then
   log(3, "Can't open connection to database")
else
   log(1, "--+ %{cyan}Connected to DB%{reset} +--")
end

return connection
