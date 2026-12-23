; extends
; SPEC.md 4.2: GraphQL highlighting inside ECMAScript template strings, for a `/* gql */` marker.
; A `#graphql` prefix rule is deliberately not here: the shipped ecma injections already match that
; prefix, so a second one would give the same string two identical graphql regions and parse it
; twice. The modeline above merges this file into the shipped ecma injections instead of replacing
; them (:help treesitter-query-modeline-extends), and it has to be a modeline line of its own:
; Neovim reads these from the leading `;` block, so a mention inside prose is not one. The file
; lives under after/ because after/ is last on 'runtimepath' (:help treesitter-query), so the
; shipped queries/ecma/injections.scm from nvim-treesitter stays the base query and this file only
; ever adds to it.

; const q = /* gql */ `query { ... }`
; The `.` anchor makes the marker an immediate sibling: a comment attached to the string with
; another node in between, or one that belongs to a different statement, does not qualify.
((comment) @_marker
  .
  (template_string) @injection.content
  (#eq? @_marker "/* gql */")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children)
  (#set! injection.language "graphql"))
