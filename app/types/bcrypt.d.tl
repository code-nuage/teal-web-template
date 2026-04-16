local record bcrypt
   digest: function(str: string, log_rounds: integer): string
   verify: function(str: string, digest: string):      boolean
end

return bcrypt
