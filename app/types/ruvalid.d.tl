local record ruvalid
   metamethod __call: function(_: ruvalid, data: {string:any}, pattern: {string:string}): (boolean, string)
end

return ruvalid