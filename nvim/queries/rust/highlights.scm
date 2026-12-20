; extends

; Keep the apostrophe and name together above the modifier and attribute
; captures, but below rust-analyzer's semantic tokens.
((lifetime) @lifetime
  (#set! priority 105))

; Only declarations identify arbitrary variants unambiguously without the LSP.
((enum_variant
  name: (identifier) @constant.enum)
  (#set! priority 105))

; The closure query captures all of `g: &Gear` as a parameter. Reset that
; span so the nested identifier alone gets parameter italics.
(closure_parameters
  (parameter) @variable.parameter.typed)
