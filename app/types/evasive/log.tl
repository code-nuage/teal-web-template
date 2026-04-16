local record log
   metamethod __call: function(_: log, level: integer, text: string, err?: string)
end

return log
