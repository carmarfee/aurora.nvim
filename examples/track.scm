;; For :EditQuery go. Only match the two uses of "track" in rain.go.
((function_declaration
   name: (identifier) @function)
 (#eq? @function "track"))

((call_expression
   function: (identifier) @function.call)
 (#eq? @function.call "track"))
