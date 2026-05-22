; ── Page content → HTML ────────────────────────────────────────────────────
((content) @content
  (#set! "language" "html")
  (#set! "combined"))

; ── <% ... %> server code blocks → C# ──────────────────────────────────────
; Skip:
;   <%@ ... %> page/control/import directives — attribute syntax, not C#
;   <%$ ... %> expression builders            — resource lookup, not C#
((directive
  (code) @content)
  (#not-match? @content "^\\s*[@$]")
  (#set! "language" "csharp")
  (#set! "combined"))

; ── <%= ... %> output expressions → C# ─────────────────────────────────────
; Skip ASP server-side comments (`<%-- ... --%>`), which the grammar parses
; as output_directives whose code begins with `-`.
((output_directive
  (code) @content)
  (#not-match? @content "^-")
  (#set! "language" "csharp"))

; ── <%# ... %> data-binding expressions → C# ──────────────────────────────
; In ASP.NET WebForms `<%# %>` is a data-binding expression
; (e.g. `<%# Eval("Name") %>`), NOT a comment as the ERB/EJS-flavoured
; upstream grammar assumes. The grammar still names the node
; `comment_directive` and aliases its inner `code` as `comment`, but we
; re-inject the text as C#.
((comment_directive
  (comment) @content)
  (#set! "language" "csharp"))
