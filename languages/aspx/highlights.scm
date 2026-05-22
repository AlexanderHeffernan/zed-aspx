; ── Default server-tag delimiters ──────────────────────────────────────────
; These apply unless a later, more specific rule re-captures the whole node
; (e.g. for ASP comments, page directives, or expression builders below).
[
  "<%"
  "<%="
  "<%-"
  "<%#"
  "%>"
  "-%>"
] @punctuation.special

; ── Literal-escape sequences ───────────────────────────────────────────────
[
  "<%%"
  "%%>"
] @string.escape

; ── ASP.NET server-side comments: <%-- ... --%> ────────────────────────────
; The grammar tokenises these as an output_directive whose code begins with
; "-" (because `<%--` is `<%-` + `-`, and `--%>` is `-` + `-%>`). Re-capture
; the node and its delimiters as @comment so they render as one comment, not
; as a comment body with red template punctuation at either end.
((output_directive
  "<%-" @comment
  (code) @_body
  "-%>" @comment) @comment
  (#match? @_body "^-"))

((output_directive
  (code) @_body) @comment
  (#match? @_body "^-"))

; ── ASPX page/control/import directives: <%@ Page ... %> ───────────────────
; Generic directive whose body is attribute syntax (key="value"), not C#.
; Colour the whole node as preprocessor.
((directive
  (code) @_body) @preproc
  (#match? @_body "^\\s*@"))

; ── ASPX expression builders: <%$ ConnectionStrings:Foo %> ─────────────────
; Generic directive whose body is a resource/configuration lookup, not C#.
; Colour as attribute so it stands apart from real code blocks.
((directive
  (code) @_body) @attribute
  (#match? @_body "^\\s*\\$"))
