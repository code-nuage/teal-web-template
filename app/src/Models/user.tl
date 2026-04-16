local bcrypt <const> = require("bcrypt")
local ruvalid <const> = require("ruvalid")

local type mysql = require("luasql.mysql")

local conn = require("connection")

local enum Role "USER" "WRITTER" "ADMINISTRATOR" end

local record User
   id:        integer
   firstname: string
   lastname:  string
   email:     string
   password:  string
   role:      Role
end

local record model_user
   enum StatusCode
      "OK"
      "VALIDATION"
      "NOT_FOUND"
      "DB_ERROR"
      "AUTH_FAILED"
   end

   insert:  function(
      firstname: string,
      lastname:  string,
      email:     string,
      password:  string
   ):                                (model_user.StatusCode, User | string)
   get:     function(id: integer):   (model_user.StatusCode, User | string)
   get_all: function(page: integer): (model_user.StatusCode, {User} | string)
   delete:  function(id: integer):   (model_user.StatusCode, string)
end



--+     +--
-- UTILS --
--+     +--
function model_user.check(user: User): (boolean, string)
   local pattern = {
      firstname = "required|is_string",
      lastname = "required|is_string",
      email = "required|is_email",
      password = "required|is_string|min:8"
   }

   local ok, err = ruvalid(user, pattern)

   if not ok then
      return false, err
   end

   return true
end

function model_user.code_to_http(code: model_user.StatusCode): integer
   if code == "OK" then          return 200 end
   if code == "VALIDATION" then  return 422 end
   if code == "NOT_FOUND" then   return 404 end
   if code == "DB_ERROR" then    return 500 end
   if code == "AUTH_FAILED" then return 401 end
end



--+    +--
-- CRUD --
--+    +--
function model_user.insert(
   firstname: string,
   lastname:  string,
   email:     string,
   password:  string
): (model_user.StatusCode, User | string)
   local user: User = {
      firstname = firstname,
      lastname = lastname,
      email = email,
      password = password
   }

   local ok, err = model_user.check(user)
   if not ok then
      return "VALIDATION", err
   end

   local digest = bcrypt.digest(password, 9)

   local statement = string.format(
[[INSERT INTO users (firstname, lastname, email, password, role)
VALUES ('%s','%s','%s','%s','USER');]],
      conn:escape(firstname),
      conn:escape(lastname),
      conn:escape(email),
      conn:escape(digest)
   )

   local res: mysql.Cursor | integer
   res, err = conn:execute(statement)
   if not res then
      return "DB_ERROR", "Insert query failed"
   end

   local last_id = conn:getlastautoid()

   return "OK", {
      id        = tonumber(last_id) as integer,
      firstname = firstname,
      lastname  = lastname,
      email     = email,
      role      = "USER"
   }
end

function model_user.get_by_email(email: string): (model_user.StatusCode, User | string)
   if type(email) ~= "string" then
      return "VALIDATION", "Email must be a string"
   end

   local statement = string.format(
[[SELECT id, firstname, lastname, email, password, role
FROM users
WHERE email = '%s'
LIMIT 1;]],
      conn:escape(email)
   )

   local res = conn:execute(statement)

   print(type(res))
   print(res)

   if res then
      return "DB_ERROR", "Select query failed"
   end

   local c: mysql.Cursor = res as mysql.Cursor

   local row = c:fetch({}, "a")

   c:close()

   if not row then
      return "NOT_FOUND", string.format("User with email %s not found", email)
   end

   local user: User = {
      id        = tonumber(row.id) as integer,
      firstname = row.firstname as string,
      lastname  = row.lastname as string,
      email     = row.email as string,
      role      = row.role as Role
   }

   return "OK", user
end

function model_user.delete(id: integer): (model_user.StatusCode, string)
   if type(id) ~= "number" then
      return "VALIDATION", "ID must be a number"
   end

   local statement = string.format(
[[DELETE FROM users
WHERE id = '%s';]],
      conn:escape(tostring(id))
   )

   local affected = conn:execute(statement)
   if not affected then
      return "DB_ERROR", "Delete failed"
   end

   if affected == 0 then
      return "NOT_FOUND", "No user deleted"
   end

   return "OK", "User deleted"
end



--+       +--
-- Exposed --
--+       +--
function model_user.register(
   firstname: string,
   lastname:  string,
   email:     string,
   password:  string
): (model_user.StatusCode, string | User)
   local status_code, user = model_user.insert(
      firstname,
      lastname,
      email,
      password
   )

   if status_code ~= "OK" then
      return status_code, user as string -- user is an error message here
   end

   return "OK", user as User
end

function model_user.login(email: string, password: string): (model_user.StatusCode, string | User)
   local status_code, user = model_user.get_by_email(email)

   if status_code ~= "OK" then
      return status_code, user as string -- user is an error message here
   end

   if not bcrypt.verify(password, (user as User).password) then
      return "AUTH_FAILED", "Wrong password"
   end

   return "OK", user as User
end

return model_user
