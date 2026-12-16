; extends

; Keep the apostrophe and name together above the modifier and attribute
; captures, but below rust-analyzer's semantic tokens.
((lifetime) @lifetime
  (#set! priority 105))
