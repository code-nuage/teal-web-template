local type request =  require("evasive.request")
local type response = require("evasive.response")
local type callback = require("evasive.callback")

local mime <const> = require("evasive.mime")

local record controller_home
   index: callback
end

function controller_home.index(_: request, res: response)
   res
   :set_body("Hello World!")
   :set_header("Content-Type", mime.get("text"))
end

return controller_home
