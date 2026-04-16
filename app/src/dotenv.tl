local record dotenv
   variables: {string:any}
   init: function(path?: string)
end

dotenv.variables = {}

function dotenv.init(path?: string)
   local file, err = io.open(path or ".env")

   if not file then
      error(err)
   end

   for line in file:lines() do
      line = line:match("^%s*(.-)%s*$")

      if not (line == "") and not line:match("^#") then
         local key, value = line:match("^([%w_]+)%s*=%s*(.+)$")

         if key and value then
            local first = value:sub(1, 1)
            local last = value:sub(-1)

            if (first == '"' and last == '"') or
               (first == "'" and last == "'") then
               value = value:sub(2, -2)
            end

            local env_value: string | number = value

            if tonumber(value) then env_value = tonumber(value) end

            dotenv.variables[key] = env_value
         end
      end
   end

   file:close()
end

function dotenv.get(key: string): any
   return dotenv.variables[key] or nil
end

return dotenv
