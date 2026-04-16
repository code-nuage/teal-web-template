local type router = require("evasive.router")

return function(app: router)
   app
   --+ Hello World +--
   :add_route("GET", "/", require("Controllers.helloworld").index)
   --+ Users +--
end
