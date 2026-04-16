local record mysql
   record Connection
      close:         function(self): (boolean, string)
      commit:        function(self): (boolean, string)
      execute:       function(self,
         statement: string):         (mysql.Cursor | integer, string)
      rollback:      function(self): boolean
      setautocommit: function(self,
         b: boolean):                boolean

      escape:        function(self,
         str: string):               string
      getlastautoid: function(self): integer
      ping:          function(self): boolean
   end
   record Cursor
      enum Modestring "n" "a" "na" end
      close:         function(self): (boolean, string)
      fetch:         function(self,
         tbl?: table,
         modestring: Modestring):    {string:any}
      getcolnames:   function(self): {string}
      getcoltypes:   function(self): {string}

      numrows:       function(self): integer
      seek:          function(self, 
         row_number: integer):       integer
      nextresult:    function(self): (boolean, integer, string)
      hasnextresult: function(self): boolean
   end
   mysql: function(): mysql
   close: function(self): (boolean, string)
   connect: function(self,
      sourcename?: string,
      username?: string,
      password?: string,
      hostname?: string,
      port?: integer): Connection
end

return mysql
