; extends

; Keep the apostrophe and name together above the modifier and attribute
; captures, but below rust-analyzer's semantic tokens.
((lifetime) @lifetime
  (#set! priority 105))

; Only declarations identify arbitrary variants unambiguously without the LSP.
((enum_variant
  name: (identifier) @constant.enum)
  (#set! priority 105))

; Tint only the name in e.g. `lib::Drive<Gear>`. The trait field covers
; implementations, impl Trait, dyn Trait and callable traits.
([
  (trait_item name: (type_identifier) @type.trait)
  (_ trait: [
    (type_identifier) @type.trait
    (scoped_type_identifier name: (type_identifier) @type.trait)
    (generic_type type: [
      (type_identifier) @type.trait
      (scoped_type_identifier name: (type_identifier) @type.trait)
    ])
  ])
  (trait_bounds (type_identifier) @type.trait)
  (bounded_type (type_identifier) @type.trait)
  (removed_trait_bound (type_identifier) @type.trait)
  (higher_ranked_trait_bound type: (type_identifier) @type.trait)
  (qualified_type alias: [
    (type_identifier) @type.trait
    (scoped_type_identifier name: (type_identifier) @type.trait)
    (generic_type type: [
      (type_identifier) @type.trait
      (scoped_type_identifier name: (type_identifier) @type.trait)
    ])
  ])
]
  (#set! priority 105))

; Qualified and generic bounds can also follow +, ? and for<'a>.
([
  (scoped_type_identifier name: (type_identifier) @type.trait)
  (generic_type type: [
    (type_identifier) @type.trait
    (scoped_type_identifier name: (type_identifier) @type.trait)
  ])
] @_bound
  (#has-parent? @_bound trait_bounds bounded_type removed_trait_bound higher_ranked_trait_bound)
  (#set! priority 105))

; Match derive(...) directly or inside cfg_attr, skipping path prefixes.
((_
  (identifier) @_name
  . (token_tree
    (identifier) @type.trait . [(block_comment) (line_comment)]* . ["," ")"]))
  (#eq? @_name "derive")
  (#has-ancestor? @_name attribute)
  (#set! priority 105))

; The closure query captures all of `g: &Gear` as a parameter. Reset that
; span so the nested identifier alone gets parameter italics.
(closure_parameters
  (parameter) @variable.parameter.typed)
